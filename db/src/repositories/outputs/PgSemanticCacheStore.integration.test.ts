/**
 * @format
 * Runs against the local stack: `just stack-up && just db-it`.
 * The store returns the nearest live row in a scope and tag; the threshold
 * decision is the caller's. Rows are isolated by a per-run scope.
 */
import { randomUUID } from 'node:crypto';

import { afterAll, describe, expect, it } from '@jest/globals';

import { testPool } from '../../client/test-pool';
import { unitVector } from '../../client/test-fixtures';
import { PgSemanticCacheStore } from './PgSemanticCacheStore';

describe('PgSemanticCacheStore (integration)', () => {
    const pool = testPool();
    const store = new PgSemanticCacheStore(pool);
    const scope = `it-${randomUUID()}`;
    const lookup = (axis: number, kbTag = 'kb-a') => ({
        scope, kbTag, embedding: unitVector(axis), ttlDays: 7, efSearch: 40,
    });

    afterAll(async () => {
        await pool.query('DELETE FROM semantic_cache WHERE scope = $1', [scope]);
        await pool.end();
    });

    it('returns null when the scope holds no rows', async () => {
        expect(await store.nearest(lookup(0))).toBeNull();
    });

    it('returns the nearest row in the scope and tag with its similarity', async () => {
        await store.insert({ scope, kbTag: 'kb-a', queryText: 'q0', embedding: unitVector(0), response: { a: 0 } });
        await store.insert({ scope, kbTag: 'kb-a', queryText: 'q1', embedding: unitVector(1), response: { a: 1 } });
        await store.insert({ scope, kbTag: 'kb-b', queryText: 'q2', embedding: unitVector(2), response: { a: 2 } });

        const exact = await store.nearest(lookup(1));
        expect(exact?.response).toEqual({ a: 1 });
        expect(exact?.similarity).toBeCloseTo(1, 6);

        // Axis 2 lives under kb-b only: within kb-a the nearest is orthogonal.
        const orthogonal = await store.nearest(lookup(2));
        expect(orthogonal?.similarity).toBeCloseTo(0, 6);
    });

    it('ignores rows older than the TTL', async () => {
        await pool.query(
            `UPDATE semantic_cache SET created_at = NOW() - interval '30 days'
              WHERE scope = $1 AND kb_tag = 'kb-b'`,
            [scope],
        );
        expect(await store.nearest(lookup(2, 'kb-b'))).toBeNull();
    });

    it('increments hit_count', async () => {
        const match = await store.nearest(lookup(0));
        if (!match) throw new Error('expected a match');
        await store.recordHit(match.id);
        await store.recordHit(match.id);
        const { rows } = await pool.query<{ hit_count: number }>(
            'SELECT hit_count FROM semantic_cache WHERE id = $1', [match.id],
        );
        expect(rows[0]?.hit_count).toBe(2);
    });

    it('deletes by scope and tag, then by scope', async () => {
        expect(await store.deleteWhere({ scope, kbTag: 'kb-b' })).toBe(1);
        expect(await store.deleteWhere({ scope })).toBe(2);
        expect(await store.nearest(lookup(0))).toBeNull();
    });
});
