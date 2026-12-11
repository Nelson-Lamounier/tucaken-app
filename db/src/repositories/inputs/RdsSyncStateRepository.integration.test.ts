/**
 * @format
 * Runs against the local stack: `just stack-up && just db-it`.
 */
import { afterAll, beforeAll, describe, expect, it } from '@jest/globals';

import { testPool } from '../../client/test-pool';
import { createTestUser, testClientConfig, type TestUser } from '../../client/test-fixtures';
import { RdsSyncStateRepository } from './RdsSyncStateRepository';

describe('RdsSyncStateRepository (integration)', () => {
    const pool = testPool();
    const repo = new RdsSyncStateRepository(testClientConfig(), 4242);
    const repoName = 'it-owner/it-repo';
    let user: TestUser;

    beforeAll(async () => {
        user = await createTestUser(pool);
    });

    afterAll(async () => {
        await user.cleanup();
        await repo.end();
        await pool.end();
    });

    it('returns undefined for a repo it has never seen', async () => {
        expect(await repo.get(user.id, repoName)).toBeUndefined();
    });

    it('round-trips upsert -> get and stamps the github repo id', async () => {
        await repo.upsert({
            userId: user.id,
            repoFullName: repoName,
            syncStatus: 'complete',
            fileCount: 12,
            chunkCount: 34,
            kbQualityScore: 0.75,
        });

        const state = await repo.get(user.id, repoName);

        expect(state).toMatchObject({
            syncStatus: 'complete',
            fileCount: 12,
            chunkCount: 34,
            kbQualityScore: 0.75,
        });
        const { rows } = await pool.query<{ github_repo_id: string }>(
            `SELECT github_repo_id FROM repo_sync_state WHERE user_id = $1 AND repo_full_name = $2`,
            [user.id, repoName],
        );
        expect(rows[0].github_repo_id).toBe('4242');
    });

    it('stores and reads the last-synced commit sha watermark', async () => {
        await repo.setLastSyncedCommitSha(user.id, repoName, 'abc123');

        expect(await repo.getLastSyncedCommitSha(user.id, repoName)).toBe('abc123');
    });
});
