/**
 * @format
 * Runs against the local stack: `just stack-up && just db-it`.
 * Two users hold identical vectors: every search must return only the
 * caller's rows (the queries scope by user_id inside a transaction that sets
 * app.current_user_id).
 */
import { afterAll, beforeAll, describe, expect, it } from '@jest/globals';

import { testPool } from '../../client/test-pool';
import { createTestUser, unitVector, type TestUser } from '../../client/test-fixtures';
import { PgVectorSearchRepository } from './PgVectorSearchRepository';

const REPO = 'it-owner/operator';
const FILE = 'pkg/reconcile/loop.go';
const literal = (v: number[]): string => `[${v.join(',')}]`;

describe('PgVectorSearchRepository (integration)', () => {
    const pool = testPool();
    const repo = new PgVectorSearchRepository(pool);
    let owner: TestUser;
    let other: TestUser;

    const seed = async (userId: string): Promise<void> => {
        const { rows: [profile] } = await pool.query<{ id: string }>(
            `INSERT INTO repository_profiles (user_id, repo_full_name, extracted)
             VALUES ($1, $2, '{"domain":"devops","tech_stack":["Go"]}') RETURNING id`,
            [userId, REPO],
        );
        await pool.query(
            `INSERT INTO repository_profile_embeddings (user_id, profile_id, chunk_type, content, content_hash, embedding)
             VALUES ($1, $2, 'highlight', $3, 'h', $4::vector)`,
            [userId, profile?.id, `profile of ${userId}`, literal(unitVector(0))],
        );
        for (let i = 0; i < 4; i++) {
            const axis = i === 1 ? 1 : 50 + i;
            const content = i === 1 ? `reconciliation loop for ${userId}` : `helper ${i}`;
            await pool.query(
                `INSERT INTO document_embeddings (user_id, repo_full_name, file_path, content, chunk_index,
                                                  total_chunks, content_hash, embedding, metadata)
                 VALUES ($1, $2, $3, $4, $5, 4, $6, $7::vector, '{"fileClass":"source"}')`,
                [userId, REPO, FILE, content, i, `h${i}`, literal(unitVector(axis))],
            );
        }
    };

    beforeAll(async () => {
        owner = await createTestUser(pool);
        other = await createTestUser(pool);
        await seed(owner.id);
        await seed(other.id);
    });

    afterAll(async () => {
        const ids = [owner.id, other.id];
        await pool.query(`DELETE FROM document_embeddings WHERE user_id = ANY($1::uuid[])`, [ids]);
        await pool.query(`DELETE FROM repository_profile_embeddings WHERE user_id = ANY($1::uuid[])`, [ids]);
        await pool.query(`DELETE FROM repository_profiles WHERE user_id = ANY($1::uuid[])`, [ids]);
        await owner.cleanup();
        await other.cleanup();
        await pool.end();
    });

    it('returns only the caller\'s profile rows, scored by cosine × weight', async () => {
        const rows = await repo.searchProfiles({
            userId: owner.id, embedding: unitVector(0), limit: 5, profileWeight: 1.5, filters: {},
        });

        expect(rows).toHaveLength(1);
        expect(rows[0]?.content).toBe(`profile of ${owner.id}`);
        expect(rows[0]?.domain).toBe('devops');
        expect(Number(rows[0]?.score)).toBeCloseTo(1.5, 6);
    });

    it('applies profile filters', async () => {
        const rows = await repo.searchProfiles({
            userId: owner.id, embedding: unitVector(0), limit: 5, profileWeight: 1.5,
            filters: { filterByDomain: 'web' },
        });

        expect(rows).toEqual([]);
    });

    it('returns the caller\'s chunk hit and its same-file neighbours', async () => {
        const { hits, neighbours } = await repo.searchChunks({
            userId: owner.id, embedding: unitVector(1), queryText: 'reconciliation',
            candidatePool: 20, limit: 1, neighbourRadius: 1,
        });

        expect(hits).toHaveLength(1);
        expect(hits[0]).toMatchObject({ content: `reconciliation loop for ${owner.id}`, file_path: FILE, chunk_index: 1 });
        expect(Number(hits[0]?.score)).toBeCloseTo(1, 6);
        expect(neighbours.map((n) => n.chunk_index).sort((a, b) => a - b)).toEqual([0, 1, 2]);
        expect(neighbours.every((n) => !n.content.includes(other.id))).toBe(true);
    });

    it('fetches no neighbours at radius 0 and honours the file-class filter', async () => {
        const base = { userId: owner.id, embedding: unitVector(1), queryText: 'reconciliation', candidatePool: 20, limit: 1 };

        expect((await repo.searchChunks({ ...base, neighbourRadius: 0 })).neighbours).toEqual([]);
        expect((await repo.searchChunks({ ...base, neighbourRadius: 1, fileClasses: ['test'] })).hits).toEqual([]);
    });
});
