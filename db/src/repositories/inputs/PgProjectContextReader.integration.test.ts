/**
 * @format
 * Runs against the local stack: `just stack-up && just db-it`.
 * One project with one repo, seeded across every table the projects-domain
 * agents read, then each reader query checked against it.
 */
import { randomInt, randomUUID } from 'node:crypto';

import { afterAll, beforeAll, describe, expect, it } from '@jest/globals';

import { testPool } from '../../client/test-pool';
import { createTestUser, type TestUser, unitVector } from '../../client/test-fixtures';
import { PgProjectContextReader } from './PgProjectContextReader';

describe('PgProjectContextReader (integration)', () => {
    const pool = testPool();
    const reader = new PgProjectContextReader(pool);
    let user: TestUser;
    let projectId: string;
    let repositoryId: string;
    let repoName: string;
    let names: string[];

    const one = async (sql: string, params: unknown[]): Promise<string> =>
        (await pool.query<{ id: string }>(sql, params)).rows[0].id;

    const chunk = (filePath: string, index: number, content: string, fileClass: string | null) => pool.query(
        `INSERT INTO document_embeddings (user_id, repo_full_name, file_path, content, chunk_index,
                                          total_chunks, content_hash, embedding, metadata)
         VALUES ($1, $2, $3, $4, $5, 2, $6, $7::vector, $8::jsonb)`,
        [user.id, repoName, filePath, content, index, randomUUID(), `[${unitVector(2).join(',')}]`,
         JSON.stringify(fileClass ? { fileClass } : {})],
    );

    const commit = (sha: string, message: string, at: string, file: string) => Promise.all([
        pool.query(
            `INSERT INTO repo_commits (user_id, repository_id, repo_full_name, sha, author_name, authored_at, message)
             VALUES ($1, $2, $3, $4, 'Octo', $5, $6)`,
            [user.id, repositoryId, repoName, sha, at, message],
        ),
        pool.query(
            `INSERT INTO repo_commit_files (user_id, repository_id, repo_full_name, commit_sha, file_path, status,
                                            additions, deletions, changes)
             VALUES ($1, $2, $3, $4, $5, 'modified', 10, 2, 12)`,
            [user.id, repositoryId, repoName, sha, file],
        ),
    ]);

    beforeAll(async () => {
        user = await createTestUser(pool);
        repoName = `it-owner/it-${randomUUID()}`;
        names = [repoName];
        projectId = await one(
            `INSERT INTO projects (user_id, slug, name, tagline, product_description)
             VALUES ($1, $2, 'Telemetry', 'pipeline', 'What it does') RETURNING id`,
            [user.id, `it-${randomUUID()}`],
        );
        const componentId = await one(
            `INSERT INTO project_components (user_id, project_id, name, kind) VALUES ($1, $2, 'api', 'backend') RETURNING id`,
            [user.id, projectId],
        );
        repositoryId = await one(
            `INSERT INTO repositories (user_id, provider, full_name, github_repo_id, description, primary_language)
             VALUES ($1, 'github', $2, $3, 'A repo', 'TypeScript') RETURNING id`,
            [user.id, repoName, randomInt(1, 2 ** 47)],
        );
        await pool.query(
            `INSERT INTO project_repositories (user_id, project_component_id, repository_id) VALUES ($1, $2, $3)`,
            [user.id, componentId, repositoryId],
        );
        const profileId = await one(
            `INSERT INTO repository_profiles (user_id, repo_full_name, classification, extracted)
             VALUES ($1, $2, 'project', '{"tech_stack": ["postgres"]}'::jsonb) RETURNING id`,
            [user.id, repoName],
        );
        await pool.query(
            `INSERT INTO repository_profile_embeddings (user_id, profile_id, chunk_type, content, content_hash, embedding)
             VALUES ($1, $2, 'description', 'desc', 'h', $3::vector)`,
            [user.id, profileId, `[${unitVector(0).join(',')}]`],
        );
        await pool.query(
            `INSERT INTO repo_sync_state (user_id, repo_full_name, archetype_signals)
             VALUES ($1, $2, '{"has_ci": true}'::jsonb)`,
            [user.id, repoName],
        );
        await chunk('README.md', 0, 'Intro', null);
        await chunk('README.md', 1, 'More', null);
        await chunk('docs/telemetry.md', 0, 'telemetry pipeline design', 'docs');
        await chunk('src/index.ts', 0, 'export const x = 1', 'source');
        await commit('c1', 'Initial commit', '2026-01-01T00:00:00Z', 'src/index.ts');
        await commit('c2', 'fix flaky retry', '2026-02-01T00:00:00Z', 'src/index.ts');
        await pool.query(
            `INSERT INTO repo_pull_requests (user_id, repository_id, repo_full_name, number, title, state,
                                             created_at_gh, html_url, merged_at)
             VALUES ($1, $2, $3, 1, 'First', 'merged', now(), 'https://example.test/pr/1', now())`,
            [user.id, repositoryId, repoName],
        );
        const techId = (await pool.query<{ id: string }>(`SELECT id FROM technology_ontology LIMIT 1`)).rows[0].id;
        await pool.query(
            `INSERT INTO technology_evidence (user_id, repo_full_name, commit_sha, raw_name, source_layer,
                                              file_path, extracted_at_ontology_version, technology_id)
             VALUES ($1, $2, 'c2', 'pg', 'syft', 'package.json', 1, $3)`,
            [user.id, repoName, techId],
        );
        await pool.query(
            `INSERT INTO user_profile_rollup (user_id, direction)
             VALUES ($1, '{"seniority": [{"area": "backend", "level": "senior"}]}'::jsonb)`,
            [user.id],
        );
    });

    afterAll(async () => {
        await user.cleanup();
        await pool.end();
    });

    it('reads the project, its components and its repos', async () => {
        expect(await reader.getProject(projectId)).toMatchObject({
            id: projectId, user_id: user.id, name: 'Telemetry', product_description: 'What it does',
        });
        expect(await reader.getProject(randomUUID())).toBeNull();
        expect(await reader.listComponents(projectId)).toEqual([expect.objectContaining({ name: 'api', kind: 'backend' })]);
        const repos = await reader.listProjectRepos(projectId);
        expect(repos).toHaveLength(1);
        expect(repos[0]).toMatchObject({
            id: repositoryId, full_name: repoName, description: 'A repo', primary_language: 'TypeScript',
            tech_stack: ['postgres'],
        });
    });

    it('reads archetype signals, README chunks in order and relevance-ranked KB chunks', async () => {
        expect(await reader.listArchetypeSignals(user.id, names)).toEqual([{ has_ci: true }]);
        expect((await reader.listReadmeChunks(user.id, names)).map((r) => r.content)).toEqual(['Intro', 'More']);

        const kb = await reader.selectKbChunks(user.id, names, 24, 'telemetry');

        expect(kb.map((r) => r.file_path)).toEqual(['docs/telemetry.md', 'src/index.ts']);
        expect(await reader.selectKbChunks(user.id, names, 1, '')).toHaveLength(1);
    });

    it('reads commits, pull requests, file lanes and changed files', async () => {
        expect((await reader.listCommitsInterleaved(user.id, names)).map((c) => c.sha)).toEqual(['c2', 'c1']);
        expect(await reader.listPullRequests(user.id, names)).toEqual([expect.objectContaining({ number: 1, state: 'merged' })]);
        expect(await reader.countFileClasses(user.id, names)).toEqual(expect.arrayContaining([
            { fc: 'docs', cnt: '1' }, { fc: 'source', cnt: '1' },
        ]));
        expect(await reader.topChangedFiles(user.id, names, 30)).toEqual([{
            repo_full_name: repoName, file_path: 'src/index.ts', additions: '20', deletions: '4', changes: '24',
        }]);
    });

    it('derives difficulty areas and the commit span', async () => {
        const areas = await reader.listDifficultyAreas(user.id, names, 8);
        const span = await reader.getCommitSpan(user.id, names);

        expect(areas).toEqual([expect.objectContaining({
            area: `${repoName.split('/')[1]}:src/index.ts`, fix_commits: '1', total_commits: '2',
        })]);
        expect(span).toMatchObject({ total: '2' });
        expect(await reader.getCommitSpan(user.id, ['nobody/nothing'])).toBeNull();
    });

    it('reads code stack evidence and the rollup direction', async () => {
        expect(await reader.listCodeStackEvidence(user.id, names)).toEqual([
            expect.objectContaining({ filePath: 'package.json' }),
        ]);
        expect(await reader.getRollupDirection(user.id)).toEqual({ seniority: [{ area: 'backend', level: 'senior' }] });
        expect(await reader.getRollupDirection(randomUUID())).toBeNull();
    });

    it('reads clustering digests, description embeddings and role-signal rows', async () => {
        expect(await reader.listRepoDigests(user.id)).toEqual([expect.objectContaining({
            repository_id: repositoryId, tech_stack: ['postgres'], classification: 'project',
        })]);
        const [embedding] = await reader.listDescriptionEmbeddings(user.id);
        expect(embedding.repo_full_name).toBe(repoName);
        expect(embedding.embedding.startsWith('[1,0,0')).toBe(true);
        expect(await reader.listRoleSignalRows(user.id)).toEqual([expect.objectContaining({
            repository_id: repositoryId,
            archetype_signals: { has_ci: true },
            file_class_counts: { docs: 1, source: 1 },
        })]);
    });

    it('reads the case-study header and its sections in order', async () => {
        expect(await reader.getCaseStudyHeader(projectId)).toEqual({ tagline: 'pipeline', pitch: null, case_study_generated_at: null });
        expect(await reader.getCaseStudyHeader(randomUUID())).toBeNull();

        await pool.query(
            `INSERT INTO project_decisions (user_id, project_id, title, confidence, order_index)
             VALUES ($1, $2, 'second', 'high', 1), ($1, $2, 'first', 'low', 0)`,
            [user.id, projectId],
        );
        await pool.query(
            `INSERT INTO project_stack_items (user_id, project_id, category, name, order_index)
             VALUES ($1, $2, 'database', 'postgres', 0)`,
            [user.id, projectId],
        );

        const sections = await reader.listCaseStudySections(projectId);

        expect(sections.decisions.map((d) => d.title)).toEqual(['first', 'second']);
        expect(sections.stack).toEqual([{ category: 'database', name: 'postgres', justification: null, source_signals: expect.anything() }]);
        expect(sections.highlights).toEqual([]);
        expect(sections.challenges).toEqual([]);
    });

    it('maps the user\'s repo full names to github_repo_id text', async () => {
        const { rows: [repo] } = await pool.query<{ id: string }>(
            `SELECT github_repo_id::text AS id FROM repositories WHERE id = $1`, [repositoryId],
        );

        expect(await reader.listGithubRepoIds(user.id, [repoName, 'nobody/nothing'])).toEqual([
            { full_name: repoName, github_repo_id: repo?.id },
        ]);
        expect(await reader.listGithubRepoIds(randomUUID(), [repoName])).toEqual([]);
    });
});
