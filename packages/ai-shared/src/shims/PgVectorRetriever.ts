/** @format */
import type { Pool } from 'pg';

import { VectorRetriever, type IEmbeddingProvider } from '@tucaken/ai';
import { PgVectorSearchRepository } from '@tucaken/db';

/**
 * @deprecated transitional — removed when the jobs are repointed (Phase 4):
 * build `VectorRetriever` from `@tucaken/ai` with a `PgVectorSearchRepository`.
 */
export class PgVectorRetriever extends VectorRetriever {
    constructor(pool: Pool, embedder: IEmbeddingProvider) {
        super(new PgVectorSearchRepository(pool), embedder);
    }
}
