/**
 * @format
 * Runs against the local stack: `just stack-up && just db-it`.
 * Covers the clustering write rules: confirmed groupings win, prior
 * unconfirmed AI proposals are cleared, proposals left with fewer than two
 * repos are skipped, and slug collisions get a suffix.
 */
import { randomInt, randomUUID } from 'node:crypto';

import { afterAll, beforeAll, describe, expect, it } from '@jest/globals';
import type { PoolClient } from 'pg';

import { testPool } from '../../client/test-pool';
import { createTestUser, type TestUser } from '../../client/test-fixtures';
import { PgClusteringRepository } from './PgClusteringRepository';

describe('PgClusteringRepository (integration)', () => {
    const pool = testPool();
    let user: TestUser;
    let client: PoolClient;
    let runId: string;
    let repoIds: string[];

    const insertRepository = async (): Promise<string> => {
        const { rows } = await pool.query<{ id: string }>(
            `INSERT INTO repositories (user_id, provider, full_name, github_repo_id)
             VALUES ($1, 'github', $2, $3) RETURNING id`,
            [user.id, `it-owner/it-${randomUUID()}`, randomInt(1, 2 ** 47)],
        );
        return rows[0].id;
    };

    const insertProject = async (slug: string, confirmed: boolean, aiSuggested: boolean, shape: string): Promise<string> => {
        const { rows } = await pool.query<{ id: string }>(
            `INSERT INTO projects (user_id, slug, name, shape, is_user_confirmed, is_ai_suggested)
             VALUES ($1, $2, $2, $3, $4, $5) RETURNING id`,
            [user.id, slug, shape, confirmed, aiSuggested],
        );
        return rows[0].id;
    };

    const linkRepo = async (projectId: string, repositoryId: string): Promise<void> => {
        const component = await pool.query<{ id: string }>(
            `INSERT INTO project_components (user_id, project_id, name, kind) VALUES ($1, $2, 'c', 'backend') RETURNING id`,
            [user.id, projectId],
        );
        await pool.query(
            `INSERT INTO project_repositories (user_id, project_component_id, repository_id) VALUES ($1, $2, $3)`,
            [user.id, component.rows[0].id, repositoryId],
        );
    };

    beforeAll(async () => {
        user = await createTestUser(pool);
        const run = await pool.query<{ id: string }>(
            `INSERT INTO pipeline_runs (user_id, pipeline_type) VALUES ($1, 'clustering') RETURNING id`,
            [user.id],
        );
        runId = run.rows[0].id;
        repoIds = [await insertRepository(), await insertRepository(), await insertRepository()];

        const confirmed = await insertProject('confirmed-project', true, false, 'single_repo');
        await linkRepo(confirmed, repoIds[0]);
        const prior = await insertProject('old-ai-proposal', false, true, 'multi_repo');
        await linkRepo(prior, repoIds[1]);
        await insertProject('platform', false, false, 'single_repo'); // slug collision target
        client = await pool.connect();
    });

    afterAll(async () => {
        client?.release();
        await pool.query(`DELETE FROM projects WHERE user_id = $1`, [user.id]);
        await pool.query(`DELETE FROM pipeline_runs WHERE user_id = $1`, [user.id]);
        await user.cleanup();
        await pool.end();
    });

    it('applies a clustering result under the confirmed-wins and min-two-repos rules', async () => {
        const repo = new PgClusteringRepository(client);
        const [confirmedRepo, repoB, repoC] = repoIds;

        const summary = await repo.persistProposals({
            userId: user.id,
            pipelineRunId: runId,
            proposals: [
                {
                    name: 'Platform', confidence: 'high', reasoning: 'shared infra',
                    components: [
                        { name: 'api', kind: 'backend', repositoryIds: [confirmedRepo, repoB] },
                        { name: 'web', kind: 'frontend', repositoryIds: [repoC] },
                    ],
                },
                {
                    name: 'Leftover', confidence: 'low', reasoning: 'only one repo survives',
                    components: [
                        { name: 'a', kind: 'backend', repositoryIds: [confirmedRepo] },
                        { name: 'b', kind: 'backend', repositoryIds: [repoC] },
                    ],
                },
            ],
        });

        expect(summary).toEqual({
            proposalsInserted: 1,
            componentsInserted: 2,
            linksInserted: 2,
            proposalsSkipped: 1,
            priorProposalsCleared: 1,
        });
        const { rows } = await pool.query<{ slug: string; proposal_confidence: string; is_ai_suggested: boolean }>(
            `SELECT slug, proposal_confidence, is_ai_suggested FROM projects
              WHERE user_id = $1 AND proposal_pipeline_run_id = $2`,
            [user.id, runId],
        );
        expect(rows).toHaveLength(1);
        expect(rows[0].slug).toMatch(/^platform-[0-9a-f]{6}$/);
        expect(rows[0]).toMatchObject({ proposal_confidence: 'high', is_ai_suggested: true });
        const old = await pool.query(`SELECT 1 FROM projects WHERE user_id = $1 AND slug = 'old-ai-proposal'`, [user.id]);
        expect(old.rows).toHaveLength(0);
    });

    it('rolls back every write when one fails', async () => {
        const repo = new PgClusteringRepository(client);
        const before = await pool.query(`SELECT count(*)::int AS n FROM projects WHERE user_id = $1`, [user.id]);

        await expect(repo.persistProposals({
            userId: user.id,
            pipelineRunId: runId,
            proposals: [{
                name: 'Broken', confidence: 'high', reasoning: 'bad kind',
                components: [
                    { name: 'x', kind: 'not-a-kind', repositoryIds: [repoIds[1]] },
                    { name: 'y', kind: 'backend', repositoryIds: [repoIds[2]] },
                ],
            }],
        })).rejects.toThrow(/project_components_kind_check/);

        const after = await pool.query(`SELECT count(*)::int AS n FROM projects WHERE user_id = $1`, [user.id]);
        expect(after.rows[0].n).toBe(before.rows[0].n);
    });
});
