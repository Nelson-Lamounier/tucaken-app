/** @format */
// Writes and reads of the resume-import and resume-enrichment jobs:
// resume_imports, user_career_history, experience_embeddings, tavily_cache.

/** Optional columns an import status update may also set. */
export interface ResumeImportStatusExtras {
    readonly rawExtractedText?:       string;
    readonly extractionMethod?:       string;
    readonly careerEntriesCreated?:   readonly string[];
    readonly embeddingsCreatedCount?: number;
    readonly completedAt?:            Date;
    readonly errorCode?:              string;
    /** Already PII-scrubbed JSON text. */
    readonly errorDetails?:           string;
}

export interface IResumeImportRepository {
    /** Set status + current_step (+ any extras) and bump updated_at. */
    updateStatus(importId: string, status: string, currentStep: string, extras?: ResumeImportStatusExtras): Promise<void>;
    /** Terminal failure: status 'failed', the error code, scrubbed details JSON, completed_at. */
    markFailed(importId: string, errorCode: string, errorDetailsJson: string): Promise<void>;
    /** Store the gap-analysis report JSON and stamp when it was generated. */
    saveGapReport(importId: string, reportJson: string): Promise<void>;
}

/** One career entry to persist for an import. */
export interface CareerEntryWrite {
    readonly entryType:    string;
    readonly rawData:      Record<string, unknown>;
    readonly displayOrder: number;
}

/** Starts a duration timer for a persistence step; call the result to stop it. */
export type PersistTimer = (op: string) => () => void;

/** A stored experience entry of an import. */
export interface CareerExperienceRow<T> {
    readonly id:       string;
    readonly raw_data: T;
}

export type EnrichmentSkipReason = 'free_tier_limit' | 'no_search_results';

export interface ICareerEntryRepository {
    /**
     * Replace this import's entries in one transaction: delete the import's own
     * rows, delete prior rows whose identity matches an incoming entry, insert
     * the entries, record the experience ids on resume_imports. Returns the
     * created experience row ids.
     */
    replaceForImport(userId: string, importId: string, entries: readonly CareerEntryWrite[], timer?: PersistTimer): Promise<string[]>;
    listExperienceEntries<T>(importId: string, userId: string): Promise<CareerExperienceRow<T>[]>;
    /** Enriched experience entries across ALL the user's imports (free-tier cap). */
    countEnrichedExperience(userId: string): Promise<number>;
    markEnrichmentSkipped(careerEntryId: string, reason: EnrichmentSkipReason): Promise<void>;
    markEnriching(careerEntryId: string): Promise<void>;
    markEnrichmentFailed(careerEntryId: string): Promise<void>;
    markEnrichmentComplete(careerEntryId: string, enrichedJson: string): Promise<void>;
}

export interface ExperienceEmbeddingWrite {
    readonly userId:        string;
    readonly careerEntryId: string;
    readonly chunkType:     string;
    readonly content:       string;
    readonly contentHash:   string;
    readonly embedding:     readonly number[];
    readonly metadata:      Record<string, unknown>;
}

export interface IExperienceEmbeddingRepository {
    /** True when an identical chunk (same content hash) is already stored for the entry. */
    hasChunk(careerEntryId: string, contentHash: string): Promise<boolean>;
    insert(write: ExperienceEmbeddingWrite): Promise<void>;
}

/** Memoised web-search results keyed on a query hash. */
export interface ISearchCacheStore<R> {
    /** Results fetched within the last `ttlDays`, else null. */
    getFresh(queryHash: string, ttlDays: number): Promise<R[] | null>;
    recordHit(queryHash: string): Promise<void>;
    upsert(queryHash: string, queryText: string, maxResults: number, results: readonly R[]): Promise<void>;
}
