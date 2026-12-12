/**
 * @format
 * Runs against the local stack: `just stack-up && just db-it`.
 * Exercises the case-study write path's SQL: sticky-override read, the
 * SBOM evidence join, the top-field UPDATE, generated-section reconcile
 * (insert / re-order / prune / preserve), the user-edit guard on the
 * architecture upsert, and rollback.
 */
import { randomUUID } from 'node:crypto';

import { afterAll, beforeAll, describe, expect, it } from '@jest/globals';
import type { PoolClient } from 'pg';

import { testPool } from '../../client/test-pool';
import { createTestUser, type TestUser } from '../../client/test-fixtures';
import { PgCaseStudyRepository } from './PgCaseStudyRepository';

describe('PgCaseStudyRepository (integration)', () => {
    const pool = testPool();
    let user: TestUser;
    let projectId: string;
    let componentId: string;
    let client: PoolClient;
    let repo: PgCaseStudyRepository;
    let run1: string;
    let run2: string;

    const insertRun = async (): Promise<string> => {
        const { rows } = await pool.query<{ id: string }>(
            `INSERT INTO pipeline_runs (user_id, pipeline_type) VALUES ($1, 'case-study') RETURNING id`,
            [user.id],
        );
        return rows[0].id;
    };

    const insertProject = async (): Promise<string> => {
        const { rows } = await pool.query<{ id: string }>(
            `INSERT INTO projects (user_id, slug, name, user_overrides)
             VALUES ($1, $2, 'it-project', '{"pitch": true}'::jsonb) RETURNING id`,
            [user.id, `it-${randomUUID()}`],
        );
        return rows[0].id;
    };

    beforeAll(async () => {
        user = await createTestUser(pool);
        run1 = await insertRun();
        run2 = await insertRun();
        projectId = await insertProject();
        const component = await pool.query<{ id: string }>(
            `INSERT INTO project_components (user_id, project_id, name, kind)
             VALUES ($1, $2, 'api', 'backend') RETURNING id`,
            [user.id, projectId],
        );
        componentId = component.rows[0].id;
        client = await pool.connect();
        repo = new PgCaseStudyRepository(client);
    });

    afterAll(async () => {
        client?.release();
        // pipeline_runs.user_id does not cascade: drop the projects (which
        // reference the runs) and then the runs before the user.
        await pool.query(`DELETE FROM projects WHERE user_id = $1`, [user.id]);
        await pool.query(`DELETE FROM pipeline_runs WHERE user_id = $1`, [user.id]);
        await user.cleanup();
        await pool.end();
    });

    const section = (hashes: readonly string[], preserveUserConfirmed = false) => ({
        table: 'project_highlights' as const,
        userId: user.id,
        projectId,
        pipelineRunId: run1,
        preserveUserConfirmed,
        rows: hashes.map((hash) => ({
            contentHash: hash,
            sourceSignals: { files: [hash] },
            columns: { title: `title-${hash}`, description: `desc-${hash}` },
        })),
    });

    const highlightRows = async (): Promise<Array<{ content_hash: string | null; order_index: number }>> => {
        const { rows } = await pool.query<{ content_hash: string | null; order_index: number }>(
            `SELECT content_hash, order_index FROM project_highlights WHERE project_id = $1 ORDER BY order_index, content_hash`,
            [projectId],
        );
        return rows;
    };

    it('reads the sticky user_overrides of a project', async () => {
        expect(await repo.loadUserOverrides(projectId)).toEqual({ pitch: true });
        expect(await repo.loadUserOverrides(randomUUID())).toEqual({});
    });

    it('resolves a component id by name, null when absent or unnamed', async () => {
        expect(await repo.findComponentIdByName(projectId, 'api')).toBe(componentId);
        expect(await repo.findComponentIdByName(projectId, 'missing')).toBeNull();
        expect(await repo.findComponentIdByName(projectId, undefined)).toBeNull();
    });

    it('loads code-layer stack evidence scoped to the project repos', async () => {
        const repoName = `it-owner/it-${randomUUID()}`;
        const repository = await pool.query<{ id: string }>(
            `INSERT INTO repositories (user_id, provider, full_name, github_repo_id)
             VALUES ($1, 'github', $2, $3) RETURNING id`,
            [user.id, repoName, Math.floor(Date.now() / 1000)],
        );
        await pool.query(
            `INSERT INTO project_repositories (user_id, project_component_id, repository_id) VALUES ($1, $2, $3)`,
            [user.id, componentId, repository.rows[0].id],
        );
        const tech = await pool.query<{ id: string; canonical_name: string }>(
            `SELECT id, canonical_name FROM technology_ontology ORDER BY canonical_name LIMIT 1`,
        );
        const insertEvidence = (layer: string, filePath: string) => pool.query(
            `INSERT INTO technology_evidence (user_id, repo_full_name, commit_sha, raw_name, source_layer,
                                              file_path, extracted_at_ontology_version, technology_id,
                                              version, purl, line_start)
             VALUES ($1, $2, 'sha', 'raw', $3, $5, 1, $4, '1.2.3', 'pkg:npm/x@1.2.3', 7)`,
            [user.id, repoName, layer, tech.rows[0].id, filePath],
        );
        await insertEvidence('syft', 'package.json');
        await insertEvidence('readme', 'README.md'); // not a code layer: excluded

        const rows = await repo.loadVerifiedStackEvidence(user.id, projectId);

        expect(rows).toEqual([{
            canonicalName: tech.rows[0].canonical_name,
            version: '1.2.3',
            purl: 'pkg:npm/x@1.2.3',
            filePath: 'package.json',
            lineStart: 7,
        }]);
    });

    it('updates the top fields, honouring the per-field write flags', async () => {
        await repo.updateProjectTopFields({
            projectId,
            updateTagline: true, tagline: 'New tagline',
            updatePitch: false, pitch: 'ignored pitch',
            updateName: true, displayName: 'Product Name',
            updateStatement: true, productStatement: 'What it does',
            pipelineRunId: run1, model: 'model-x', inputHash: 'hash-1',
            computedArchetype: 'platform', computedStage: null,
        });

        const { rows } = await pool.query(
            `SELECT tagline, pitch, name, product_description, case_study_status,
                    case_study_model, computed_archetype, archetype_computed_at IS NOT NULL AS archetype_stamped
               FROM projects WHERE id = $1`,
            [projectId],
        );
        expect(rows[0]).toEqual({
            tagline: 'New tagline',
            pitch: null,
            name: 'Product Name',
            product_description: 'What it does',
            case_study_status: 'complete',
            case_study_model: 'model-x',
            computed_archetype: 'platform',
            archetype_stamped: true,
        });
    });

    it('reconciles a generated section: inserts, re-orders kept rows, prunes stale ones', async () => {
        await pool.query(
            `INSERT INTO project_highlights (user_id, project_id, title, order_index) VALUES ($1, $2, 'user-authored', 99)`,
            [user.id, projectId],
        );

        expect(await repo.reconcileGeneratedSection(section(['a', 'b']))).toEqual({ inserted: 2, pruned: 0 });
        expect(await repo.reconcileGeneratedSection(section(['a', 'b']))).toEqual({ inserted: 0, pruned: 0 });
        expect(await repo.reconcileGeneratedSection(section(['c', 'a']))).toEqual({ inserted: 1, pruned: 1 });

        expect(await highlightRows()).toEqual([
            { content_hash: 'c', order_index: 0 },
            { content_hash: 'a', order_index: 1 },
            { content_hash: null, order_index: 99 },
        ]);
    });

    it('clears machine rows on an empty section but keeps user-confirmed ones when asked', async () => {
        await repo.reconcileGeneratedSection({
            ...section([]),
            table: 'project_decisions',
            rows: [{ contentHash: 'd1', sourceSignals: {}, columns: { title: 'kept', is_user_confirmed: true } },
                   { contentHash: 'd2', sourceSignals: {}, columns: { title: 'dropped', is_user_confirmed: false } }],
        });

        const result = await repo.reconcileGeneratedSection({ ...section([], true), table: 'project_decisions' });

        expect(result).toEqual({ inserted: 0, pruned: 1 });
        const { rows } = await pool.query(`SELECT title FROM project_decisions WHERE project_id = $1`, [projectId]);
        expect(rows).toEqual([{ title: 'kept' }]);
    });

    it('rejects a table outside the generated-section allow-list', async () => {
        await expect(repo.reconcileGeneratedSection({
            ...section(['x']),
            table: 'users' as unknown as 'project_highlights',
        })).rejects.toThrow(/not a generated case-study section/);
    });

    it('upserts architecture but never overwrites a user-edited diagram', async () => {
        const write = (source: string) => repo.upsertArchitecture({
            userId: user.id, projectId, pipelineRunId: run1,
            diagramFormat: 'mermaid', diagramSource: source, nodes: [], edges: [],
        });
        await write('graph TD; a-->b');
        await pool.query(`UPDATE project_architecture SET is_user_edited = TRUE WHERE project_id = $1`, [projectId]);
        await write('graph TD; x-->y');

        const { rows } = await pool.query(`SELECT diagram_source FROM project_architecture WHERE project_id = $1`, [projectId]);
        expect(rows).toEqual([{ diagram_source: 'graph TD; a-->b' }]);
    });

    it('upserts depth markers and resume bullets on their conflict keys', async () => {
        const markers = {
            userId: user.id, projectId,
            hasTests: true, testCoverageSignal: 'light', hasCi: true, ciMaturity: 'basic',
            documentationDensity: 'readme_only', hasDeploymentEvidence: false,
            deploymentUrl: null, refactorCount: 3,
        };
        await repo.upsertDepthMarkers(markers);
        await repo.upsertDepthMarkers({ ...markers, refactorCount: 5 });
        const sets = [{ angle: 'backend', bullets: ['one'] }];
        expect(await repo.upsertResumeBullets(user.id, projectId, run1, sets)).toBe(1);
        expect(await repo.upsertResumeBullets(user.id, projectId, run2, [{ angle: 'backend', bullets: ['two'] }])).toBe(1);

        const depth = await pool.query(`SELECT refactor_count FROM project_depth_markers WHERE project_id = $1`, [projectId]);
        const bullets = await pool.query(`SELECT bullets, pipeline_run_id FROM project_resume_bullets WHERE project_id = $1`, [projectId]);
        expect(depth.rows).toEqual([{ refactor_count: 5 }]);
        expect(bullets.rows).toEqual([{ bullets: ['two'], pipeline_run_id: run2 }]);
    });

    it('rolls the whole transaction back when the body throws', async () => {
        await expect(repo.transaction(async (tx) => {
            await tx.upsertResumeBullets(user.id, projectId, run1, [{ angle: 'frontend', bullets: ['x'] }]);
            throw new Error('boom');
        })).rejects.toThrow('boom');

        const { rows } = await pool.query(
            `SELECT 1 FROM project_resume_bullets WHERE project_id = $1 AND angle = 'frontend'`,
            [projectId],
        );
        expect(rows).toHaveLength(0);
    });
});
