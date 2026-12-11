/**
 * @format
 * Runs against the local stack: `just stack-up && just db-it`.
 */
import { afterAll, beforeAll, describe, expect, it } from '@jest/globals';

import { testPool } from '../../client/test-pool';
import { createTestUser, testClientConfig, unitVector, type TestUser } from '../../client/test-fixtures';
import { RdsVectorStore } from './RdsVectorStore';

describe('RdsVectorStore (integration)', () => {
    const pool = testPool();
    const store = new RdsVectorStore(testClientConfig(), pool);
    const repoName = 'it-owner/it-repo';
    let user: TestUser;

    const chunk = (filePath: string, axis: number) => ({
        userId: user.id,
        repoFullName: repoName,
        filePath,
        content: `content of ${filePath}`,
        chunkIndex: 0,
        totalChunks: 1,
        contentHash: `hash-${filePath}`,
        embedding: unitVector(axis),
    });

    beforeAll(async () => {
        user = await createTestUser(pool);
    });

    afterAll(async () => {
        await user.cleanup();
        await pool.end();
    });

    it('upserts chunks, then finds the nearest one first', async () => {
        const result = await store.upsertBatch([chunk('src/a.ts', 0), chunk('src/b.ts', 1)]);

        expect(result.errors).toBe(0);
        expect(await store.countChunks(user.id, repoName)).toBe(2);

        const hits = await store.querySimilar({
            userId: user.id,
            repoFullName: repoName,
            queryEmbedding: unitVector(1),
            limit: 2,
        });

        expect(hits[0]?.filePath).toBe('src/b.ts');
    });

    it('deletes every chunk of a repo', async () => {
        expect(await store.deleteChunksByRepo(user.id, repoName)).toBe(2);
        expect(await store.countChunks(user.id, repoName)).toBe(0);
    });
});
