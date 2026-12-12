/**
 * @format
 * Runs against the local stack: `just stack-up && just db-it`.
 * Proves the tour round-trips under row-level security (`withUserRls`
 * demotes to tucaken_app) and that another user cannot read it.
 */
import { randomUUID } from 'node:crypto';

import { afterAll, beforeAll, describe, expect, it } from '@jest/globals';

import { testPool } from '../../client/test-pool';
import { createTestUser, type TestUser } from '../../client/test-fixtures';
import { RdsSystemTourRepository } from './RdsSystemTourRepository';

describe('RdsSystemTourRepository (integration)', () => {
    const pool = testPool();
    const repo = new RdsSystemTourRepository<{ area: string }>(pool);
    let owner: TestUser;
    let stranger: TestUser;
    let projectId: string;

    beforeAll(async () => {
        owner = await createTestUser(pool);
        stranger = await createTestUser(pool);
        const { rows } = await pool.query<{ id: string }>(
            `INSERT INTO projects (user_id, slug, name) VALUES ($1, $2, 'tour') RETURNING id`,
            [owner.id, `it-${randomUUID()}`],
        );
        projectId = rows[0].id;
    });

    afterAll(async () => {
        await owner.cleanup();
        await stranger.cleanup();
        await pool.end();
    });

    it('returns null before any tour exists', async () => {
        expect(await repo.getForProject(owner.id, projectId)).toBeNull();
    });

    it('upserts one tour per project and replaces it on re-run', async () => {
        await repo.upsert(owner.id, projectId, { area: 'first' }, 'hash-1');
        await repo.upsert(owner.id, projectId, { area: 'second' }, 'hash-2');

        expect(await repo.getForProject(owner.id, projectId)).toEqual({ area: 'second' });
        const { rows } = await pool.query(
            `SELECT content_hash FROM project_system_tours WHERE project_id = $1`,
            [projectId],
        );
        expect(rows).toEqual([{ content_hash: 'hash-2' }]);
    });

    it('hides the tour from another user under RLS', async () => {
        expect(await repo.getForProject(stranger.id, projectId)).toBeNull();
    });
});
