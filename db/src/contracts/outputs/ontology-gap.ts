/**
 * @format
 * Ontology resolution gaps: free-text phrases that failed to canonicalise
 * during enrichment (migration 109). Implemented by `RdsOntologyGapRecorder`
 * and the no-op `NullOntologyGapRecorder`.
 */

export interface OntologyGap {
    readonly kind: 'skill' | 'tech';
    /** Normalised (lowercased, trimmed) phrase that did not canonicalise. */
    readonly rawPhrase: string;
    /** 'raw' = no canonical found; 'low_fold' = low-confidence embedding fold (future). */
    readonly method?: 'raw' | 'low_fold';
    readonly resolvedCanonical?: string | null;
    readonly similarity?: number | null;
}

/** Run-constant context stamped onto every recorded gap. */
export interface OntologyGapContext {
    readonly userId?: string | null;
    readonly repoFullName?: string | null;
    readonly modelId?: string | null;
    readonly ontologyVersion?: number | null;
}

export interface IOntologyGapRecorder {
    record(gap: OntologyGap): void;
    flush(): Promise<void>;
}
