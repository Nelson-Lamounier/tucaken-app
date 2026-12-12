/**
 * @format
 * Hybrid retrieval over a user's knowledge base: the profile layer
 * (repository_profile_embeddings, cosine) and the chunk layer
 * (document_embeddings, vector + BM25 fused by Reciprocal Rank Fusion, plus
 * same-file neighbour chunks). Rows are user-scoped by the queries and each
 * layer runs in its own transaction with `app.current_user_id` set. Scoring
 * beyond the raw similarity (boosts, role weights, merging) is the caller's.
 */

/** Filters on the profile layer. Repo signals must be true in either jsonb map. */
export interface ProfileSearchFilters {
    readonly filterByDomain?: string;
    readonly filterByTechStack?: string[];
    readonly filterByRepoSignals?: string[];
    readonly filterByPrimaryLanguage?: string[];
}

export interface ProfileSearch {
    readonly userId: string;
    readonly embedding: readonly number[];
    readonly limit: number;
    /** Multiplies the cosine similarity in the returned `score`. */
    readonly profileWeight: number;
    readonly filters: ProfileSearchFilters;
}

export interface ProfileHitRow {
    content: string;
    chunk_type: string | null;
    metadata: Record<string, unknown>;
    repo_full_name: string;
    domain: string | null;
    tech_stack: string[] | null;
    archetype_signals: Record<string, unknown> | null;
    evidence_topology: Record<string, unknown> | null;
    primary_language: string | null;
    score: number | string;
}

export interface ChunkSearch {
    readonly userId: string;
    readonly embedding: readonly number[];
    /** BM25 query text (plainto_tsquery); a non-matching text degrades to pure vector. */
    readonly queryText: string;
    /** Candidates taken from each ranking before fusion. */
    readonly candidatePool: number;
    readonly limit: number;
    readonly fileClasses?: string[];
    readonly docTypes?: string[];
    /** Chunks either side of each hit to fetch from the same file; 0 fetches none. */
    readonly neighbourRadius: number;
}

export interface ChunkHitRow {
    content: string;
    repo_full_name: string;
    file_path: string;
    chunk_index: number | null;
    metadata: Record<string, unknown>;
    /** Cosine similarity (RRF chooses the rows, not the score). */
    score: number | string;
}

/** A chunk within the radius of a hit (hits themselves may reappear). */
export interface ChunkNeighbourRow {
    content: string;
    repo_full_name: string;
    file_path: string;
    chunk_index: number;
    metadata: Record<string, unknown>;
}

export interface IVectorSearch {
    searchProfiles(query: ProfileSearch): Promise<ProfileHitRow[]>;
    searchChunks(query: ChunkSearch): Promise<{ hits: ChunkHitRow[]; neighbours: ChunkNeighbourRow[] }>;
}
