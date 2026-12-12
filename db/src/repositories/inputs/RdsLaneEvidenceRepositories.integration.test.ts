/**
 * @format
 * Runs against the local stack: `just stack-up && just db-it`.
 * AI and DSA lanes: scanned-commit marker, idempotent inserts and reads,
 * all under row-level security (another user sees nothing).
 */
import { afterAll, beforeAll, describe, expect, it } from '@jest/globals';

import { testPool } from '../../client/test-pool';
import { createTestUser, type TestUser } from '../../client/test-fixtures';
import { RdsAiEvidenceRepository } from './RdsAiEvidenceRepository';
import { RdsDsaEvidenceRepository } from './RdsDsaEvidenceRepository';

describe('lane evidence repositories (integration)', () => {
    const pool = testPool();
    const repoName = 'it-owner/lanes';
    let user: TestUser;
    let stranger: TestUser;
    let aiTopic: string;
    let dsaTopic: string;

    beforeAll(async () => {
        user = await createTestUser(pool);
        stranger = await createTestUser(pool);
        aiTopic = (await pool.query<{ canonical_name: string }>(`SELECT canonical_name FROM ai_topics LIMIT 1`)).rows[0].canonical_name;
        dsaTopic = (await pool.query<{ canonical_name: string }>(`SELECT canonical_name FROM dsa_topics LIMIT 1`)).rows[0].canonical_name;
    });

    afterAll(async () => {
        await user.cleanup();
        await stranger.cleanup();
        await pool.end();
    });

    const base = { repoFullName: repoName, commitSha: 'sha1', signal: 's', rawName: 'r', filePath: 'a.ts', lineStart: 3, confidence: 0.75 };

    it('AI lane: marker, idempotent insert, RLS-scoped read', async () => {
        const repo = new RdsAiEvidenceRepository(pool);
        const row = { ...base, aiTopic };

        expect(await repo.hasAiScanForCommit(user.id, repoName, 'sha1')).toBe(false);
        await repo.recordAiScan(user.id, repoName, 'sha1', 1);
        await repo.recordAiScan(user.id, repoName, 'sha1', 2);
        await repo.insertMany(user.id, [row]);
        await repo.insertMany(user.id, [row]);

        expect(await repo.hasAiScanForCommit(user.id, repoName, 'sha1')).toBe(true);
        expect(await repo.listForRepo(user.id, repoName)).toEqual([row]);
        expect(await repo.listForRepo(stranger.id, repoName)).toEqual([]);
        expect(await repo.hasAiScanForCommit(stranger.id, repoName, 'sha1')).toBe(false);
    });

    it('DSA lane: marker, idempotent insert, RLS-scoped read', async () => {
        const repo = new RdsDsaEvidenceRepository(pool);
        const row = { ...base, dsaTopic };

        await repo.recordDsaScan(user.id, repoName, 'sha1', 1);
        await repo.insertMany(user.id, [row]);
        await repo.insertMany(user.id, [row]);

        expect(await repo.hasDsaScanForCommit(user.id, repoName, 'sha1')).toBe(true);
        expect(await repo.listForRepo(user.id, repoName)).toEqual([row]);
        expect(await repo.listForRepo(stranger.id, repoName)).toEqual([]);
    });
});
