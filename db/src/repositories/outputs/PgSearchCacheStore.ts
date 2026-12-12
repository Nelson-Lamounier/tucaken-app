/** @format */
import type { Pool } from 'pg';

import type { ISearchCacheStore } from '../../contracts/outputs/resume-import';

/** tavily_cache: TTL-gated read, hit accounting, UPSERT refresh. */
export class PgSearchCacheStore<R> implements ISearchCacheStore<R> {
    constructor(private readonly pool: Pool) {}

    async getFresh(queryHash: string, ttlDays: number): Promise<R[] | null> {
        const cached = await this.pool.query<{ results: R[] }>(
            `SELECT results FROM tavily_cache
        WHERE query_hash = $1
          AND fetched_at > NOW() - ($2 || ' days')::interval`,
            [queryHash, String(ttlDays)],
        );
        return cached.rows[0]?.results ?? null;
    }

    async recordHit(queryHash: string): Promise<void> {
        await this.pool.query(`UPDATE tavily_cache SET hit_count = hit_count + 1 WHERE query_hash = $1`, [queryHash]);
    }

    async upsert(queryHash: string, queryText: string, maxResults: number, results: readonly R[]): Promise<void> {
        await this.pool.query(
            `INSERT INTO tavily_cache (query_hash, query_text, max_results, results, fetched_at, hit_count)
         VALUES ($1, $2, $3, $4::jsonb, NOW(), 0)
         ON CONFLICT (query_hash) DO UPDATE
            SET results    = EXCLUDED.results,
                query_text = EXCLUDED.query_text,
                fetched_at = NOW(),
                hit_count  = 0`,
            [queryHash, queryText, maxResults, JSON.stringify(results)],
        );
    }
}
