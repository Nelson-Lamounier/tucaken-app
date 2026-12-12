/**
 * @format
 * Postgres + pgvector implementation of `IVectorSearch` (SQL moved verbatim
 * from ai-shared `retrieval/implementations/PgVectorRetriever.ts`).
 */
import type { Pool, PoolClient } from 'pg';

import type {
    ChunkHitRow,
    ChunkNeighbourRow,
    ChunkSearch,
    IVectorSearch,
    ProfileHitRow,
    ProfileSearch,
    ProfileSearchFilters,
} from '../../contracts/inputs/vector-search';

const toVectorLiteral = (v: readonly number[]): string => `[${v.join(',')}]`;

/**
 * Append profile-layer filter SQL, pushing bind params. Repo-signal filtering
 * requires every requested key to be true in EITHER the archetype map or the
 * evidence topology (the two jsonb columns that hold them).
 */
const buildProfileFilters = (params: unknown[], filters: ProfileSearchFilters): string => {
    const clauses: string[] = [];
    if (filters.filterByDomain) {
        params.push(filters.filterByDomain);
        clauses.push(`AND p.extracted->>'domain' = $${params.length}`);
    }
    if (filters.filterByTechStack?.length) {
        params.push(JSON.stringify(filters.filterByTechStack));
        clauses.push(`AND p.extracted->'tech_stack' @> $${params.length}::jsonb`);
    }
    if (filters.filterByRepoSignals?.length) {
        params.push(filters.filterByRepoSignals);
        clauses.push(
            `AND NOT EXISTS (
                SELECT 1 FROM unnest($${params.length}::text[]) AS k
                WHERE COALESCE(s.archetype_signals->>k, 'false') <> 'true'
                  AND COALESCE(s.evidence_topology->>k, 'false') <> 'true'
            )`,
        );
    }
    if (filters.filterByPrimaryLanguage?.length) {
        params.push(filters.filterByPrimaryLanguage);
        clauses.push(`AND s.evidence_topology->>'primary_language' = ANY($${params.length})`);
    }
    return clauses.join('\n                  ');
};

/** Chunk hits with a file path and an integer chunk_index: the neighbour centres. */
const toAnchors = (hits: ChunkHitRow[]): { repo: string; file: string; idx: number }[] =>
    hits.flatMap((h) => {
        const idx = h.chunk_index;
        if (!h.file_path || idx === null || !Number.isInteger(idx)) return [];
        return [{ repo: h.repo_full_name, file: h.file_path, idx }];
    });

/** Runs `fn` in a transaction with `app.current_user_id` set for RLS. */
const inUserTransaction = async <T>(pool: Pool, userId: string, fn: (client: PoolClient) => Promise<T>): Promise<T> => {
    // read path: superuser connection; rows are user_id-scoped by the query itself
    const client = await pool.connect();
    try {
        await client.query('BEGIN');
        await client.query(`SELECT set_config('app.current_user_id', $1, true)`, [userId]);
        const result = await fn(client);
        await client.query('COMMIT');
        return result;
    } catch (err) {
        await client.query('ROLLBACK');
        throw err;
    } finally {
        client.release();
    }
};

export class PgVectorSearchRepository implements IVectorSearch {
    constructor(private readonly pool: Pool) {}

    searchProfiles(q: ProfileSearch): Promise<ProfileHitRow[]> {
        return inUserTransaction(this.pool, q.userId, async (client) => {
            const params: unknown[] = [q.userId, toVectorLiteral(q.embedding), q.profileWeight, q.limit];
            const filterSql = buildProfileFilters(params, q.filters);

            const result = await client.query<ProfileHitRow>(
                // LEFT JOIN repo_sync_state surfaces the per-repo archetype signals
                // and evidence topology (incl. primary language) so retrieval can
                // filter/boost by them — the signals that were previously derived
                // post-ingestion but never reached a query.
                `SELECT
                    e.content,
                    e.chunk_type,
                    e.metadata,
                    p.repo_full_name,
                    p.extracted->>'domain'    AS domain,
                    p.extracted->'tech_stack' AS tech_stack,
                    s.archetype_signals,
                    s.evidence_topology,
                    s.evidence_topology->>'primary_language' AS primary_language,
                    (1 - (e.embedding <=> $2::vector)) * $3 AS score
                 FROM repository_profile_embeddings e
                 JOIN repository_profiles p ON p.id = e.profile_id
                 LEFT JOIN repo_sync_state s
                        ON s.user_id = e.user_id AND s.repo_full_name = p.repo_full_name
                WHERE e.user_id = $1::uuid
                  ${filterSql}
                ORDER BY e.embedding <=> $2::vector
                LIMIT $4`,
                params,
            );
            return result.rows;
        });
    }

    searchChunks(q: ChunkSearch): Promise<{ hits: ChunkHitRow[]; neighbours: ChunkNeighbourRow[] }> {
        return inUserTransaction(this.pool, q.userId, async (client) => {
            const result = await client.query<ChunkHitRow>(
                // $6 (nullable text[]) optionally restricts both candidate CTEs to
                // the requested fileClass roles before fusion; $7 (nullable text[])
                // likewise restricts to the requested docType values.
                `WITH vector_ranked AS (
                    SELECT d.id, ROW_NUMBER() OVER (ORDER BY d.embedding <=> $2::vector) AS vrank
                    FROM document_embeddings d
                    WHERE d.user_id = $1::uuid
                      AND ($6::text[] IS NULL OR d.metadata->>'fileClass' = ANY($6))
                      AND ($7::text[] IS NULL OR d.metadata->>'docType' = ANY($7))
                    ORDER BY d.embedding <=> $2::vector
                    LIMIT $4
                ),
                text_ranked AS (
                    SELECT d.id, ROW_NUMBER() OVER (
                        ORDER BY ts_rank(d.content_tsv, plainto_tsquery('english', $3)) DESC
                    ) AS trank
                    FROM document_embeddings d
                    WHERE d.user_id = $1::uuid
                      AND d.content_tsv @@ plainto_tsquery('english', $3)
                      AND ($6::text[] IS NULL OR d.metadata->>'fileClass' = ANY($6))
                      AND ($7::text[] IS NULL OR d.metadata->>'docType' = ANY($7))
                    ORDER BY ts_rank(d.content_tsv, plainto_tsquery('english', $3)) DESC
                    LIMIT $4
                ),
                rrf AS (
                    SELECT COALESCE(v.id, t.id) AS id,
                           COALESCE(1.0 / (60 + v.vrank), 0.0)
                             + COALESCE(1.0 / (60 + t.trank), 0.0) AS rrf_score
                    FROM vector_ranked v
                    FULL OUTER JOIN text_ranked t ON v.id = t.id
                )
                SELECT
                    d.content,
                    d.repo_full_name,
                    d.file_path,
                    d.chunk_index,
                    d.metadata,
                    1 - (d.embedding <=> $2::vector) AS score
                 FROM rrf r
                 JOIN document_embeddings d ON d.id = r.id
                ORDER BY r.rrf_score DESC
                LIMIT $5`,
                [q.userId, toVectorLiteral(q.embedding), q.queryText, q.candidatePool, q.limit,
                 q.fileClasses ?? null, q.docTypes ?? null],
            );
            const hits = result.rows;
            const neighbours = q.neighbourRadius > 0
                ? await this.fetchNeighbours(client, q.userId, hits, q.neighbourRadius)
                : [];
            return { hits, neighbours };
        });
    }

    /** Chunks within `radius` of each hit in the same file, in the same transaction. */
    private async fetchNeighbours(
        client: PoolClient,
        userId: string,
        hits: ChunkHitRow[],
        radius: number,
    ): Promise<ChunkNeighbourRow[]> {
        const anchors = toAnchors(hits);
        if (anchors.length === 0) return [];

        const res = await client.query<ChunkNeighbourRow>(
            `SELECT d.content, d.repo_full_name, d.file_path, d.chunk_index, d.metadata
               FROM document_embeddings d
               JOIN unnest($2::text[], $3::text[], $4::int[], $5::int[])
                    AS a(repo, file, lo, hi)
                 ON d.repo_full_name = a.repo
                AND d.file_path      = a.file
                AND d.chunk_index BETWEEN a.lo AND a.hi
              WHERE d.user_id = $1::uuid`,
            [
                userId,
                anchors.map((a) => a.repo),
                anchors.map((a) => a.file),
                anchors.map((a) => a.idx - radius),
                anchors.map((a) => a.idx + radius),
            ],
        );
        return res.rows;
    }
}
