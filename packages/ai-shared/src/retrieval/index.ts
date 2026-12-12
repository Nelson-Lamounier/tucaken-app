/**
 * @format
 * Retrieval — Public API
 *
 * Reranking and other retrieval-time components. Keeps these out of the
 * `rds/` namespace because they are storage-agnostic — the same reranker
 * works for Bedrock KB (Pinecone) candidates and RDS pgvector candidates.
 */

export type {
    IReranker,
    RerankCandidate,
    RerankResult,
    RerankOptions,
} from '@tucaken/ai';

export { BedrockReranker } from '@tucaken/ai';
export type { BedrockRerankerConfig } from '@tucaken/ai';

export type {
    RetrievedPassage,
    RetrieveOptions,
} from '@tucaken/ai';

export { PgVectorRetriever } from '../shims/PgVectorRetriever.js';
