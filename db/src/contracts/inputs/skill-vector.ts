/**
 * @format
 * Nearest canonical skill by embedding (skill_ontology, migration 094).
 * Reference data, not user-scoped: no RLS context. The acceptance threshold
 * is the caller's.
 */

export interface SkillVectorMatch {
    readonly canonical: string;
    /** Cosine similarity, 1 - cosine distance. */
    readonly similarity: number;
}

export interface ISkillVectorSearch {
    /** The nearest embedded canonical skill, whatever its similarity; null when none is embedded. */
    nearestCanonical(queryVec: readonly number[]): Promise<SkillVectorMatch | null>;
}

/** The canonical skills still missing an embedding, and the write that fills one. */
export interface ISkillEmbeddingBackfillStore {
    loadCanonicalsNeedingEmbedding(limit: number): Promise<{ id: string; canonicalName: string }[]>;
    updateEmbedding(id: string, embedding: readonly number[]): Promise<void>;
}
