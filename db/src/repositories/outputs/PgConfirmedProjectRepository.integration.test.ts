/**
 * @format
 * Runs against the local stack: `just stack-up && just db-it`.
 * Covers the confirmed-project component rewrite: only confirmed projects
 * are read, the optional project scope, and the in-place replacement of
 * components + repo links.
 */
import { randomInt, randomUUID } from 'node:crypto';

import { afterAll, beforeAll, describe, expect, it } from '@jest/globals';
import type { PoolClient } from 'pg';

import { testPool } from '../../client/test-pool';
import { createTestUser, type TestUser } from '../../client/test-fixtures';
import { PgConfirmedProjectRepository } from './PgConfirmedProjectRepository';

describe('PgConfirmedProjectRepository (integration)', () => {
    const pool = testPool();
    let user: TestUser;
    let client: PoolClient;
    let confirmedId: string;
    let otherConfirmedId: string;
    let repoIds: string[];

    const insertProject = async (confirmed: boolean): Promise<string> => {
        const { rows } = await pool.query<{ id: string }>(
            `INSERT INTO projects (user_id, slug, name, is_user_confirmed) VALUES ($1, $2, 'p', $3) RETURNING id`,
            [user.id, `it-${randomUUID()}`, confirmed],
        );
        return rows[0].id;
    };

    const link = async (projectId: string, repositoryId: string): Promise<void> => {
        const c = await pool.query<{ id: string }>(
            `INSERT INTO project_components (user_id, project_id, name, kind) VALUES ($1, $2, 'old', 'docs') RETURNING id`,
            [user.id, projectId],
        );
        await pool.query(
            `INSERT INTO project_repositories (user_id, project_component_id, repository_id) VALUES ($1, $2, $3)`,
            [user.id, c.rows[0].id, repositoryId],
        );
    };

    beforeAll(async () => {
        user = await createTestUser(pool);
        repoIds = [];
        for (let i = 0; i < 3; i++) {
            const r = await pool.query<{ id: string }>(
                `INSERT INTO repositories (user_id, provider, full_name, github_repo_id)
                 VALUES ($1, 'github', $2, $3) RETURNING id`,
                [user.id, `it-owner/it-${randomUUID()}`, randomInt(1, 2 ** 47)],
            );
            repoIds.push(r.rows[0].id);
        }
        confirmedId = await insertProject(true);
        await link(confirmedId, repoIds[0]);
        await link(confirmedId, repoIds[1]);
        otherConfirmedId = await insertProject(true);
        await link(otherConfirmedId, repoIds[2]);
        await link(await insertProject(false), repoIds[2]); // unconfirmed: never read
        client = await pool.connect();
    });

    afterAll(async () => {
        client?.release();
        await user.cleanup();
        await pool.end();
    });

    it('groups repo ids by confirmed project, optionally scoped to one', async () => {
        const repo = new PgConfirmedProjectRepository(client);

        const all = await repo.loadConfirmedProjectRepoIds(user.id);
        const scoped = await repo.loadConfirmedProjectRepoIds(user.id, confirmedId);

        expect(new Map([...all].map(([k, v]) => [k, [...v].sort()]))).toEqual(new Map([
            [confirmedId, [repoIds[0], repoIds[1]].sort()],
            [otherConfirmedId, [repoIds[2]]],
        ]));
        expect([...scoped.keys()]).toEqual([confirmedId]);
    });

    it('replaces the component layer of a project in place', async () => {
        const repo = new PgConfirmedProjectRepository(client);

        const written = await repo.replaceComponents(user.id, confirmedId, [
            { name: 'API', kind: 'backend', repositoryIds: [repoIds[0]] },
            { name: 'Web', kind: 'frontend', repositoryIds: [repoIds[1]] },
        ]);

        expect(written).toBe(2);
        const { rows } = await pool.query(
            `SELECT pc.name, pc.kind, pc.order_index, pr.repository_id
               FROM project_components pc JOIN project_repositories pr ON pr.project_component_id = pc.id
              WHERE pc.project_id = $1 ORDER BY pc.order_index`,
            [confirmedId],
        );
        expect(rows).toEqual([
            { name: 'API', kind: 'backend', order_index: 0, repository_id: repoIds[0] },
            { name: 'Web', kind: 'frontend', order_index: 1, repository_id: repoIds[1] },
        ]);
    });
});
