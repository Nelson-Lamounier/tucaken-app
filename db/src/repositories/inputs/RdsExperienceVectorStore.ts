/** @format */
import type { Pool } from 'pg';

import { sharedPoolFromEnv } from '../../client/shared-pool';
import type { QueryParams, SimilarityResult } from '../../domain/rds-types';

interface ExperienceRow {
    id: string;
    chunk_type: string;
    content: string;
    similarity: number;
}

/**
 * Read-only vector retriever over `experience_embeddings` (résumé Career Data).
 * Mirrors RdsVectorStore.querySimilar's return type so the Research agent can
 * treat repo-KB and career evidence uniformly. Vector-only: experience_embeddings
 * has no content_tsv, so `useHybrid` is ignored.
 */
export class RdsExperienceVectorStore {
    private readonly pool: Pool;

    constructor(pool: Pool) {
        this.pool = pool;
    }

    /**
     * @deprecated transitional — inject the job's pool instead; removed when
     * job-strategist is repointed. Uses the process-wide shared pool.
     */
    static fromEnvironment(): RdsExperienceVectorStore {
        return new RdsExperienceVectorStore(sharedPoolFromEnv());
    }

    async querySimilar(params: QueryParams): Promise<SimilarityResult[]> {
        const limit = params.limit ?? 40;
        const r = await this.pool.query<ExperienceRow>(
            `SELECT id, chunk_type, content,
                    1 - (embedding <=> $2::vector) AS similarity
               FROM experience_embeddings
              WHERE user_id = $1
              ORDER BY embedding <=> $2::vector
              LIMIT $3`,
            [params.userId, JSON.stringify(params.queryEmbedding), limit],
        );
        return r.rows.map(row => ({
            id: row.id,
            repoFullName: 'career',
            filePath: row.chunk_type,
            heading: null,
            content: row.content,
            chunkIndex: 0,
            tags: [],
            similarity: Number(row.similarity),
            cosine: Number(row.similarity),
        }));
    }
}
