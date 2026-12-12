/**
 * @format
 * Storage for the semantic response cache (`semantic_cache`, pgvector).
 * The store works on vectors only: embedding the query, scrubbing PII,
 * the similarity threshold and the fail-open policy belong to the caller.
 */

export interface SemanticCacheMatch {
    readonly id: number;
    readonly response: unknown;
    /** Cosine similarity, 1 - cosine distance. */
    readonly similarity: number;
}

export interface SemanticCacheLookup {
    readonly scope: string;
    readonly kbTag: string;
    readonly embedding: readonly number[];
    /** Rows older than this many days are ignored. */
    readonly ttlDays: number;
    /** HNSW `ef_search` for this query only. */
    readonly efSearch: number;
}

export interface SemanticCacheRow {
    readonly scope: string;
    readonly kbTag: string;
    /** Stored as given: the caller normalises and scrubs it first. */
    readonly queryText: string;
    readonly embedding: readonly number[];
    readonly response: unknown;
}

export interface SemanticCacheScope {
    readonly scope?: string;
    readonly kbTag?: string;
}

export interface ISemanticCacheStore {
    /** The nearest live row in the scope and tag, whatever its similarity. */
    nearest(lookup: SemanticCacheLookup): Promise<SemanticCacheMatch | null>;
    recordHit(id: number): Promise<void>;
    insert(row: SemanticCacheRow): Promise<void>;
    /** Deletes the matching rows (every row when both filters are absent). */
    deleteWhere(filter: SemanticCacheScope): Promise<number>;
}
