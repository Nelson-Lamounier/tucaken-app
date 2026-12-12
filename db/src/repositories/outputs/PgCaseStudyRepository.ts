/**
 * @format
 * Postgres implementation of `ICaseStudyRepository`: the SQL half of the
 * case-study fan-out (moved verbatim from ai-shared
 * `projects/case-study/case-study-persistence.ts`). Bound to one
 * `PoolClient` so `transaction` can wrap a whole case study.
 *
 * Idempotency lives here: per-section rows are keyed by
 * `(project_id, content_hash)` (migration 033), every row carries the
 * `pipeline_run_id` that wrote it, NULL-hash rows (user-authored) are never
 * pruned, and a user-edited architecture diagram is never overwritten.
 */
import type { PoolClient } from 'pg';

import type {
    ArchitectureWrite,
    CaseStudyOverrides,
    CaseStudySectionTable,
    DepthMarkersWrite,
    GeneratedSectionRow,
    GeneratedSectionWrite,
    ICaseStudyRepository,
    ProjectTopFieldsWrite,
    ResumeBulletSetWrite,
    SectionReconcileResult,
    VerifiedStackEvidenceRow,
} from '../../contracts/outputs/case-study';

/** technology_evidence lanes that represent real code-declared dependencies. */
const CODE_LAYERS = ['syft', 'treesitter', 'iac', 'dockerfile'];

/** Table names are interpolated into SQL: only these may reach it. */
const SECTION_TABLES: ReadonlySet<string> = new Set<CaseStudySectionTable>([
    'project_decisions',
    'project_highlights',
    'project_challenges',
    'project_stack_items',
]);

const assertSectionTable = (table: string): void => {
    if (!SECTION_TABLES.has(table)) {
        throw new Error(`${table} is not a generated case-study section table`);
    }
};

export class PgCaseStudyRepository implements ICaseStudyRepository {
    constructor(private readonly client: PoolClient) {}

    async transaction<T>(fn: (repo: ICaseStudyRepository) => Promise<T>): Promise<T> {
        await this.client.query('BEGIN');
        try {
            const result = await fn(this);
            await this.client.query('COMMIT');
            return result;
        } catch (err) {
            await this.client.query('ROLLBACK');
            throw err;
        }
    }

    async loadUserOverrides(projectId: string): Promise<CaseStudyOverrides> {
        const r = await this.client.query<{ user_overrides: CaseStudyOverrides | null }>(
            `SELECT user_overrides FROM projects WHERE id = $1`,
            [projectId],
        );
        return r.rows[0]?.user_overrides ?? {};
    }

    /**
     * The SBOM-grounded stack evidence for a project, scoped to the project's
     * repos. Carries file:line so each stamped stack item cites its exact
     * declaration. Empty when the repos have no extracted evidence.
     */
    async loadVerifiedStackEvidence(userId: string, projectId: string): Promise<VerifiedStackEvidenceRow[]> {
        const { rows } = await this.client.query<{ canonical_name: string; version: string | null; purl: string | null; file_path: string | null; line_start: number | null }>(
            `SELECT o.canonical_name, te.version, te.purl, te.file_path, te.line_start
               FROM technology_evidence te
               JOIN technology_ontology o ON o.id = te.technology_id
               JOIN repositories r ON r.full_name = te.repo_full_name AND r.user_id = te.user_id
               JOIN project_repositories pr ON pr.repository_id = r.id
               JOIN project_components pc ON pc.id = pr.project_component_id
              WHERE pc.project_id = $1 AND te.user_id = $2
                AND te.source_layer = ANY($3)`,
            [projectId, userId, CODE_LAYERS],
        );
        return rows.map((r) => ({
            canonicalName: r.canonical_name,
            version:       r.version,
            purl:          r.purl,
            filePath:      r.file_path,
            lineStart:     r.line_start,
        }));
    }

    async findComponentIdByName(projectId: string, componentName: string | undefined): Promise<string | null> {
        if (!componentName) return null;
        const r = await this.client.query<{ id: string }>(
            `SELECT id FROM project_components WHERE project_id = $1 AND name = $2 LIMIT 1`,
            [projectId, componentName],
        );
        return r.rows[0]?.id ?? null;
    }

    async updateProjectTopFields(w: ProjectTopFieldsWrite): Promise<void> {
        await this.client.query(
            `UPDATE projects
                SET tagline = CASE WHEN $2 THEN $3 ELSE tagline END,
                    pitch   = CASE WHEN $4 THEN $5 ELSE pitch   END,
                    name    = CASE WHEN $11 THEN $12 ELSE name END,
                    product_description = CASE WHEN $13 AND product_description IS NULL THEN $14 ELSE product_description END,
                    case_study_status            = 'complete',
                    case_study_generated_at      = NOW(),
                    case_study_pipeline_run_id   = $6,
                    case_study_model             = $7,
                    case_study_input_hash        = $8,
                    computed_archetype           = $9::text,
                    computed_stage               = $10::text,
                    archetype_computed_at        = CASE WHEN $9::text IS NOT NULL THEN NOW() ELSE archetype_computed_at END,
                    updated_at                   = NOW()
              WHERE id = $1`,
            [
                w.projectId,
                w.updateTagline, w.tagline,
                w.updatePitch,   w.pitch,
                w.pipelineRunId,
                w.model,
                w.inputHash,
                w.computedArchetype,
                w.computedStage,
                w.updateName, w.displayName,
                w.updateStatement, w.productStatement,
            ],
        );
    }

    /**
     * Reconcile a generated list section to EXACTLY the current payload:
     * insert each row whose (project_id, content_hash) is new, realign kept
     * rows' order_index, then prune this project's machine rows whose hash
     * is not in the payload. NULL-hash rows (user-authored) and, when
     * `preserveUserConfirmed`, confirmed rows always survive.
     */
    async reconcileGeneratedSection(w: GeneratedSectionWrite): Promise<SectionReconcileResult> {
        assertSectionTable(w.table);
        let inserted = 0;
        for (let i = 0; i < w.rows.length; i++) {
            inserted += await this.insertOrReorderRow(w, w.rows[i], i);
        }
        const pruned = await this.pruneStaleRows(w);
        return { inserted, pruned };
    }

    private async insertOrReorderRow(
        w: GeneratedSectionWrite,
        row: GeneratedSectionRow,
        index: number,
    ): Promise<number> {
        const cols = [
            'user_id', 'project_id',
            ...Object.keys(row.columns),
            'source_signals', 'content_hash', 'pipeline_run_id', 'order_index',
        ];
        const vals = [
            w.userId, w.projectId,
            ...Object.values(row.columns),
            JSON.stringify(row.sourceSignals), row.contentHash, w.pipelineRunId, index,
        ];
        const placeholders = vals.map((_, idx) => `$${idx + 1}`);
        const hashIdx = cols.indexOf('content_hash') + 1; // $-index

        // The unique index on (project_id, content_hash) is partial
        // (WHERE content_hash IS NOT NULL). Postgres refuses ON CONFLICT
        // against partial indexes by name without the matching predicate,
        // so we guard with WHERE NOT EXISTS — equivalent semantics, no
        // index gymnastics.
        const insertSql = `
            INSERT INTO ${w.table} (${cols.join(', ')})
            SELECT ${placeholders.join(', ')}
            WHERE NOT EXISTS (
              SELECT 1 FROM ${w.table}
              WHERE project_id = $2 AND content_hash = $${hashIdx}
            )
        `;
        const r = await this.client.query(insertSql, vals);
        const count = r.rowCount ?? 0;
        if (count === 0) {
            // Row already exists from a prior run (unchanged content). Align
            // its order_index with the current payload position — kept rows
            // otherwise retain stale indices and collide with newly-inserted
            // ones (observed live: two challenges sharing order_index 2).
            await this.client.query(
                `UPDATE ${w.table}
                    SET order_index = $3
                  WHERE project_id = $1 AND content_hash = $2 AND order_index <> $3`,
                [w.projectId, row.contentHash, index],
            );
        }
        return count;
    }

    private async pruneStaleRows(w: GeneratedSectionWrite): Promise<number> {
        const preserveClause = w.preserveUserConfirmed ? ' AND is_user_confirmed = FALSE' : '';
        if (w.rows.length > 0) {
            const deleted = await this.client.query(
                `DELETE FROM ${w.table}
                  WHERE project_id = $1
                    AND content_hash <> ALL($2::text[])${preserveClause}`,
                [w.projectId, w.rows.map((r) => r.contentHash)],
            );
            return deleted.rowCount ?? 0;
        }
        // The agent produced no rows for this section — clear stale machine rows
        // (NULL-hash user rows and, if requested, user-confirmed rows survive).
        const deleted = await this.client.query(
            `DELETE FROM ${w.table}
              WHERE project_id = $1
                AND content_hash IS NOT NULL${preserveClause}`,
            [w.projectId],
        );
        return deleted.rowCount ?? 0;
    }

    async upsertDepthMarkers(d: DepthMarkersWrite): Promise<void> {
        await this.client.query(
            `INSERT INTO project_depth_markers (
                user_id, project_id, has_tests, test_coverage_signal, has_ci,
                ci_maturity, documentation_density, has_deployment_evidence,
                deployment_url, refactor_count, computed_at
             ) VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10, NOW())
             ON CONFLICT (project_id) DO UPDATE
               SET has_tests              = EXCLUDED.has_tests,
                   test_coverage_signal   = EXCLUDED.test_coverage_signal,
                   has_ci                 = EXCLUDED.has_ci,
                   ci_maturity            = EXCLUDED.ci_maturity,
                   documentation_density  = EXCLUDED.documentation_density,
                   has_deployment_evidence = EXCLUDED.has_deployment_evidence,
                   deployment_url         = EXCLUDED.deployment_url,
                   refactor_count         = EXCLUDED.refactor_count,
                   computed_at            = NOW()`,
            [
                d.userId, d.projectId,
                d.hasTests, d.testCoverageSignal, d.hasCi, d.ciMaturity,
                d.documentationDensity, d.hasDeploymentEvidence,
                d.deploymentUrl, d.refactorCount,
            ],
        );
    }

    async upsertArchitecture(a: ArchitectureWrite): Promise<void> {
        await this.client.query(
            `INSERT INTO project_architecture (
                user_id, project_id, diagram_format, diagram_source, nodes, edges,
                generated_at, is_user_edited, pipeline_run_id
             )
             VALUES ($1,$2,$3,$4,$5::jsonb,$6::jsonb, NOW(), FALSE, $7)
             ON CONFLICT (project_id) DO UPDATE
               SET diagram_format  = EXCLUDED.diagram_format,
                   diagram_source  = EXCLUDED.diagram_source,
                   nodes           = EXCLUDED.nodes,
                   edges           = EXCLUDED.edges,
                   generated_at    = NOW(),
                   -- Don't clobber user edits.
                   is_user_edited  = project_architecture.is_user_edited,
                   pipeline_run_id = EXCLUDED.pipeline_run_id
             WHERE project_architecture.is_user_edited = FALSE`,
            [
                a.userId, a.projectId,
                a.diagramFormat, a.diagramSource,
                JSON.stringify(a.nodes), JSON.stringify(a.edges),
                a.pipelineRunId,
            ],
        );
    }

    async upsertResumeBullets(
        userId: string,
        projectId: string,
        pipelineRunId: string,
        sets: readonly ResumeBulletSetWrite[],
    ): Promise<number> {
        let upserted = 0;
        for (const set of sets) {
            const r = await this.client.query(
                `INSERT INTO project_resume_bullets (
                    user_id, project_id, angle, bullets, generated_at, pipeline_run_id
                 )
                 VALUES ($1,$2,$3,$4::jsonb, NOW(), $5)
                 ON CONFLICT (project_id, angle) DO UPDATE
                   SET bullets        = EXCLUDED.bullets,
                       generated_at   = NOW(),
                       pipeline_run_id = EXCLUDED.pipeline_run_id`,
                [userId, projectId, set.angle, JSON.stringify(set.bullets), pipelineRunId],
            );
            upserted += r.rowCount ?? 0;
        }
        return upserted;
    }
}
