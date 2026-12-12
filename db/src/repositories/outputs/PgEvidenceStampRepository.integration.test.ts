/**
 * @format
 * Runs against the local stack: `just stack-up && just db-it`.
 * Covers the evidence-stamp reads (login, ingested repos, profiles,
 * authorship, code-layer tech) and both metadata merges on
 * document_embeddings.
 */
import { randomInt, randomUUID } from 'node:crypto';

import { afterAll, beforeAll, describe, expect, it } from '@jest/globals';

import { testPool } from '../../client/test-pool';
import { createTestUser, type TestUser, unitVector } from '../../client/test-fixtures';
import { PgEvidenceStampRepository } from './PgEvidenceStampRepository';

describe('PgEvidenceStampRepository (integration)', () => {
    const pool = testPool();
    const repo = new PgEvidenceStampRepository(pool);
    let user: TestUser;
    let repoName: string;
    let techName: string;

    const insertChunk = (filePath: string, metadata: object) => pool.query(
        `INSERT INTO document_embeddings (user_id, repo_full_name, file_path, content, chunk_index,
                                          total_chunks, content_hash, embedding, metadata)
         VALUES ($1, $2, $3, 'chunk', 0, 1, $4, $5::vector, $6::jsonb)`,
        [user.id, repoName, filePath, randomUUID(), `[${unitVector(1).join(',')}]`, JSON.stringify(metadata)],
    );

    beforeAll(async () => {
        user = await createTestUser(pool);
        repoName = `octo-${randomUUID().slice(0, 8)}/svc`;
        await pool.query(
            `INSERT INTO oauth_connections (user_id, provider, provider_user_id, username, access_token_enc)
             VALUES ($1, 'github', '1', $2, 'enc')`,
            [user.id, repoName.split('/')[0]],
        );
        const repository = await pool.query<{ id: string }>(
            `INSERT INTO repositories (user_id, provider, full_name, github_repo_id)
             VALUES ($1, 'github', $2, $3) RETURNING id`,
            [user.id, repoName, randomInt(1, 2 ** 47)],
        );
        await pool.query(
            `INSERT INTO repo_commits (user_id, repository_id, repo_full_name, sha, author_name, author_login, authored_at, message)
             VALUES ($1, $2, $3, 'abc', 'Octo', $4, now(), 'init')`,
            [user.id, repository.rows[0].id, repoName, repoName.split('/')[0].toUpperCase()],
        );
        await pool.query(
            `INSERT INTO repository_profiles (user_id, repo_full_name, classification, quality_score)
             VALUES ($1, $2, 'project', 0.8)`,
            [user.id, repoName],
        );
        const tech = await pool.query<{ id: string; canonical_name: string }>(
            `SELECT id, canonical_name FROM technology_ontology ORDER BY canonical_name LIMIT 1`,
        );
        techName = tech.rows[0].canonical_name.toLowerCase();
        await pool.query(
            `INSERT INTO technology_evidence (user_id, repo_full_name, commit_sha, raw_name, source_layer,
                                              file_path, extracted_at_ontology_version, technology_id)
             VALUES ($1, $2, 'abc', 'raw', 'syft', 'package.json', 1, $3)`,
            [user.id, repoName, tech.rows[0].id],
        );
        await insertChunk('package.json', { keep: 'me' });
        await insertChunk('README.md', {});
    });

    afterAll(async () => {
        await user.cleanup();
        await pool.end();
    });

    it('reads the stamp inputs for a user', async () => {
        const login = await repo.githubLogin(user.id);

        expect(login).toBe(repoName.split('/')[0]);
        expect(await repo.ingestedRepos(user.id)).toEqual([repoName]);
        expect((await repo.repoProfiles(user.id)).get(repoName)?.classification).toBe('project');
        expect([...await repo.authoredRepos(user.id, login)]).toEqual([repoName]);
        expect(await repo.authoredRepos(user.id, '')).toEqual(new Set());
        expect((await repo.codeTechByRepo(user.id)).get(repoName)).toEqual([techName]);
    });

    it('merges the repo stamp and file tech into chunk metadata without replacing it', async () => {
        await repo.mergeRepoStamp(user.id, repoName, { is_fork: false });
        await repo.stampFileTechStack(user.id, repoName);

        const { rows } = await pool.query<{ file_path: string; metadata: Record<string, unknown> }>(
            `SELECT file_path, metadata FROM document_embeddings WHERE user_id = $1 ORDER BY file_path COLLATE "C"`,
            [user.id],
        );
        expect(rows).toEqual([
            { file_path: 'README.md', metadata: { is_fork: false } },
            { file_path: 'package.json', metadata: { keep: 'me', is_fork: false, file_tech_stack: [techName] } },
        ]);
    });
});
