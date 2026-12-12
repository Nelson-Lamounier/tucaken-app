/**
 * @format
 * Runs against the local stack: `just stack-up && just db-it`.
 * Reads ingested commits / pull requests and upserts candidates on their
 * natural key, all under row-level security.
 */
import { randomInt } from 'node:crypto';

import { afterAll, beforeAll, describe, expect, it } from '@jest/globals';

import { testPool } from '../../client/test-pool';
import { createTestUser, type TestUser } from '../../client/test-fixtures';
import { RdsStoryCandidateRepository } from './RdsStoryCandidateRepository';

describe('RdsStoryCandidateRepository (integration)', () => {
    const pool = testPool();
    const repo = new RdsStoryCandidateRepository(pool);
    const repoName = 'it-owner/stories';
    let user: TestUser;
    let stranger: TestUser;

    beforeAll(async () => {
        user = await createTestUser(pool);
        stranger = await createTestUser(pool);
        const repositoryId = (await pool.query<{ id: string }>(
            `INSERT INTO repositories (user_id, provider, full_name, github_repo_id) VALUES ($1, 'github', $2, $3) RETURNING id`,
            [user.id, repoName, randomInt(1, 2 ** 47)],
        )).rows[0].id;
        await pool.query(
            `INSERT INTO repo_commits (user_id, repository_id, repo_full_name, sha, author_name, authored_at, message)
             VALUES ($1, $2, $3, 'c1', 'Octo', now(), 'Revert "x"')`,
            [user.id, repositoryId, repoName],
        );
        await pool.query(
            `INSERT INTO repo_pull_requests (user_id, repository_id, repo_full_name, number, title, state, created_at_gh, html_url, body)
             VALUES ($1, $2, $3, 7, 't', 'merged', now(), 'https://example.test/pr/7', NULL)`,
            [user.id, repositoryId, repoName],
        );
    });

    afterAll(async () => {
        await user.cleanup();
        await stranger.cleanup();
        await pool.end();
    });

    it('reads commits and pull requests, defaulting a null body to empty', async () => {
        expect(await repo.readCommits(user.id, repoName)).toEqual([{ sha: 'c1', message: 'Revert "x"' }]);
        expect(await repo.readPulls(user.id, repoName)).toEqual([
            { number: 7, body: '', state: 'merged', htmlUrl: 'https://example.test/pr/7' },
        ]);
        expect(await repo.readCommits(stranger.id, repoName)).toEqual([]);
    });

    it('upserts on (user, repo, type, anchor) and lists the latest values', async () => {
        const candidate = { storyType: 'incident', anchorKey: 'c1', anchors: { revertSha: 'c1' }, confidence: 0.5 };
        await repo.upsertMany(user.id, repoName, [candidate]);
        await repo.upsertMany(user.id, repoName, [{ ...candidate, confidence: 0.75 }]);

        expect(await repo.listForRepo(user.id, repoName)).toEqual([{ ...candidate, confidence: 0.75 }]);
        expect(await repo.listForRepo(stranger.id, repoName)).toEqual([]);
    });
});
