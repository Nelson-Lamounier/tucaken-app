/**
 * @format
 * Postgres + pgvector implementation of `ISemanticCacheStore` (SQL moved
 * verbatim from ai-shared `cache/pg-semantic-cache.ts`). Errors propagate:
 * the fail-open policy belongs to the caller.
 */
import type { Pool } from 'pg';

import type {
    ISemanticCacheStore,
    SemanticCacheLookup,
    SemanticCacheMatch,
    SemanticCacheRow,
    SemanticCacheScope,
} from '../../contracts/outputs/semantic-cache';

const toVectorLiteral = (v: readonly number[]): string => `[${v.join(',')}]`;

export class PgSemanticCacheStore implements ISemanticCacheStore {
    constructor(private readonly pool: Pool) {}

    async nearest(l: SemanticCacheLookup): Promise<SemanticCacheMatch | null> {
        const res = await this.pool.query<{ id: number; response: unknown; similarity: number }>(
            `WITH _ AS (SELECT set_config('hnsw.ef_search', $1, true))
             SELECT id, response,
                    1 - (query_embedding <=> $4::vector) AS similarity
             FROM semantic_cache, _
             WHERE scope = $2 AND kb_tag = $3
               AND created_at > NOW() - ($5 || ' days')::interval
             ORDER BY query_embedding <=> $4::vector
             LIMIT 1`,
            [String(l.efSearch), l.scope, l.kbTag, toVectorLiteral(l.embedding), String(l.ttlDays)],
        );
        const row = res.rows[0];
        if (!row) return null;
        return { id: Number(row.id), response: row.response, similarity: Number(row.similarity) };
    }

    async recordHit(id: number): Promise<void> {
        await this.pool.query('UPDATE semantic_cache SET hit_count = hit_count + 1 WHERE id = $1', [id]);
    }

    async insert(r: SemanticCacheRow): Promise<void> {
        await this.pool.query(
            `INSERT INTO semantic_cache
               (scope, kb_tag, query_text, query_embedding, response)
             VALUES ($1, $2, $3, $4::vector, $5::jsonb)`,
            [r.scope, r.kbTag, r.queryText, toVectorLiteral(r.embedding), JSON.stringify(r.response)],
        );
    }

    async deleteWhere(filter: SemanticCacheScope): Promise<number> {
        const params: string[] = [];
        const clauses: string[] = [];
        if (filter.scope) {
            params.push(filter.scope);
            clauses.push(`scope = $${params.length}`);
        }
        if (filter.kbTag) {
            params.push(filter.kbTag);
            clauses.push(`kb_tag = $${params.length}`);
        }
        const where = clauses.length ? ` WHERE ${clauses.join(' AND ')}` : '';
        const res = await this.pool.query(`DELETE FROM semantic_cache${where}`, params);
        return res.rowCount ?? 0;
    }
}
