/**
 * @format
 * Hybrid retriever over a user's knowledge base: embeds the query, searches
 * the profile and chunk layers through `IVectorSearch` (SQL in `@tucaken/db`
 * `PgVectorSearchRepository`), then scores and merges: profile weight and
 * repo-signal boosts, per-role chunk weights, and neighbour chunks ranked
 * just below their anchor.
 */
import type { ChunkHitRow, ChunkNeighbourRow, IVectorSearch, ProfileHitRow, ProfileSearchFilters } from '@tucaken/db/contracts';
import type { IEmbeddingProvider } from '../embedding/IEmbeddingProvider.js';

export interface RetrievedPassage {
    text:      string;
    score:     number;
    source:    'profile' | 'chunk';
    sourceUri: string;
    metadata: {
        repo_full_name: string;
        chunk_type?:    string;
        file_path?:     string;
        chunk_index?:   number;
        fileClass?:     string;
        domain?:        string;
        technologies?:  string[];
        /** Repo's dominant source language (profile passages only). */
        primaryLanguage?: string;
        /**
         * Set on chunks pulled in by neighbour expansion rather than by the
         * vector/BM25 hit itself. Value is `<file_path>#<anchor chunk_index>` —
         * the hit whose context this chunk extends.
         */
        neighbourOf?:   string;
    };
}

export interface RetrieveOptions {
    maxProfiles?:       number;
    maxChunks?:         number;
    profileWeight?:     number;
    filterByDomain?:    string;
    filterByTechStack?: string[];
    /**
     * Pull this many chunks either side of each chunk hit from the same file
     * (Graph-RAG-lite: restores cross-chunk context a top-K cut would drop —
     * e.g. the rest of a function split across chunk boundaries). 0 disables.
     * Default: 1.
     */
    neighbourRadius?:   number;
    /**
     * Restrict chunk hits to these `metadata.fileClass` roles
     * (e.g. ['source','iac']). Omit to consider all roles.
     */
    filterByFileClass?: string[];
    /**
     * Restrict chunk hits to these `metadata.docType` values (docs lane only,
     * e.g. ['adr','readme']). Omit to consider all doc types.
     */
    filterByDocType?:   string[];
    /**
     * Per-role score multiplier. Overrides {@link DEFAULT_FILE_CLASS_WEIGHTS}
     * for the named roles; unlisted roles keep their default. Lets a query
     * favour, say, IaC over docs without excluding either.
     */
    fileClassWeights?:  Record<string, number>;
    /**
     * Restrict profile hits to repos whose `repo_sync_state` carries ALL of
     * these signals as true — drawn from either the archetype map
     * (`has_ci`, `has_iac`, `has_dockerfile`, …) or the evidence topology
     * (`has_test_script`, `has_migrations`, …). e.g. ['has_ci','has_iac'].
     */
    filterByRepoSignals?: string[];
    /** Restrict profile hits to repos whose dominant language is in this set. */
    filterByPrimaryLanguage?: string[];
    /**
     * Soft preference: multiply a profile's score by
     * (1 + SIGNAL_BOOST × matchedCount) for repos carrying these signals.
     * Favours, say, repos with real CI + IaC without excluding the rest.
     */
    boostByRepoSignals?: string[];
}

const DEFAULT_MAX_PROFILES    = 5;
const DEFAULT_MAX_CHUNKS      = 5;
const DEFAULT_PROFILE_WEIGHT  = 1.5;
const DEFAULT_NEIGHBOUR_RADIUS = 1;
/** A neighbour ranks just below its anchor so it stays adjacent on merge. */
const NEIGHBOUR_SCORE_DELTA   = 0.001;
/** Score multiplier per matched repo signal for {@link RetrieveOptions.boostByRepoSignals}. */
const SIGNAL_BOOST            = 0.1;

/**
 * Default per-role score multipliers. High-signal evidence (source, IaC, db,
 * commit history) keeps full weight; lower-signal or noisier roles (config,
 * test, raw data) are de-emphasised so they inform but do not crowd out the
 * code that answers "how did you build X". Unlisted roles default to 1.0.
 */
const DEFAULT_FILE_CLASS_WEIGHTS: Record<string, number> = {
    source:  1,
    iac:     1,
    db:      1,
    history: 1,
    docs:    1,
    ci:      0.95,
    script:  0.9,
    config:  0.7,
    test:    0.6,
    data:    0.5,
    other:   0.8,
};

const weightFor = (
    fileClass: string | undefined,
    overrides: Record<string, number> | undefined,
): number => {
    if (!fileClass) return 1;
    return overrides?.[fileClass] ?? DEFAULT_FILE_CLASS_WEIGHTS[fileClass] ?? 1;
};

/** Filters/boosts applied to the profile layer. */
interface ProfileFilters extends ProfileSearchFilters {
    boostByRepoSignals?: string[];
}

/** A signal is "on" when it is true (or the string 'true') in either jsonb map. */
const signalIsOn = (row: ProfileHitRow, key: string): boolean => {
    const a = row.archetype_signals?.[key];
    const t = row.evidence_topology?.[key];
    return a === true || a === 'true' || t === true || t === 'true';
};

const countMatchedSignals = (row: ProfileHitRow, keys: string[]): number =>
    keys.reduce((n, k) => n + (signalIsOn(row, k) ? 1 : 0), 0);

/** A chunk hit usable as a centre point for neighbour expansion. */
interface Anchor {
    repo:  string;
    file:  string;
    idx:   number;
    score: number;
}

const keyOf = (repo: string, file: string, idx: number): string => `${repo}|${file}|${idx}`;

/** Chunk hits with a concrete file path and integer chunk_index. */
const toAnchors = (passages: RetrievedPassage[]): Anchor[] => {
    const out: Anchor[] = [];
    for (const p of passages) {
        const idx = p.metadata.chunk_index;
        if (p.metadata.file_path && idx !== undefined && Number.isInteger(idx)) {
            out.push({ repo: p.metadata.repo_full_name, file: p.metadata.file_path, idx, score: p.score });
        }
    }
    return out;
};

/** The closest anchor in the same file, or null if none. */
const nearestAnchor = (anchors: Anchor[], repo: string, file: string, idx: number): Anchor | null => {
    let best: Anchor | null = null;
    for (const a of anchors) {
        if (a.repo !== repo || a.file !== file) continue;
        if (best === null || Math.abs(a.idx - idx) < Math.abs(best.idx - idx)) best = a;
    }
    return best;
};

const toProfilePassage = (row: ProfileHitRow, boostKeys: string[] | undefined): RetrievedPassage => {
    const matched = boostKeys ? countMatchedSignals(row, boostKeys) : 0;
    return {
        text:      row.content,
        score:     Number(row.score) * (1 + SIGNAL_BOOST * matched),
        source:    'profile' as const,
        sourceUri: row.repo_full_name,
        metadata: {
            repo_full_name:  row.repo_full_name,
            chunk_type:      row.chunk_type ?? undefined,
            domain:          row.domain ?? undefined,
            technologies:    row.tech_stack ?? undefined,
            primaryLanguage: row.primary_language ?? undefined,
        },
    };
};

const toChunkPassage = (row: ChunkHitRow, fileClassWeights: Record<string, number> | undefined): RetrievedPassage => {
    const rawClass = row.metadata?.['fileClass'];
    const fileClass = typeof rawClass === 'string' ? rawClass : undefined;
    return {
        text:      row.content,
        // Role weighting: multiply cosine by the class weight so
        // low-signal roles inform without crowding out source/IaC.
        score:     Number(row.score) * weightFor(fileClass, fileClassWeights),
        source:    'chunk' as const,
        sourceUri: row.file_path,
        metadata: {
            repo_full_name: row.repo_full_name,
            file_path:      row.file_path,
            chunk_index:    row.chunk_index ?? undefined,
            fileClass,
        },
    };
};

/**
 * Neighbour chunks pulled in around the hits. A neighbour inherits its anchor's
 * score minus a small delta so it sorts immediately after the anchor rather
 * than competing on its own (possibly low) similarity. Chunks already returned
 * as primary hits are not duplicated.
 */
const toNeighbourPassages = (primary: RetrievedPassage[], rows: ChunkNeighbourRow[]): RetrievedPassage[] => {
    const anchors = toAnchors(primary);
    const taken = new Set(anchors.map((a) => keyOf(a.repo, a.file, a.idx)));
    const out: RetrievedPassage[] = [];
    for (const row of rows) {
        const key = keyOf(row.repo_full_name, row.file_path, row.chunk_index);
        if (taken.has(key)) continue;
        taken.add(key);

        const anchor = nearestAnchor(anchors, row.repo_full_name, row.file_path, row.chunk_index);
        if (!anchor) continue;

        out.push({
            text:      row.content,
            score:     anchor.score - NEIGHBOUR_SCORE_DELTA,
            source:    'chunk',
            sourceUri: row.file_path,
            metadata: {
                repo_full_name: row.repo_full_name,
                file_path:      row.file_path,
                chunk_index:    row.chunk_index,
                neighbourOf:    `${row.file_path}#${anchor.idx}`,
            },
        });
    }
    return out;
};

export class VectorRetriever {
    constructor(
        private readonly search:   IVectorSearch,
        private readonly embedder: IEmbeddingProvider,
    ) {}

    async retrieve(
        userId:  string,
        query:   string,
        options: RetrieveOptions = {},
    ): Promise<RetrievedPassage[]> {
        const {
            maxProfiles     = DEFAULT_MAX_PROFILES,
            maxChunks       = DEFAULT_MAX_CHUNKS,
            profileWeight   = DEFAULT_PROFILE_WEIGHT,
            neighbourRadius = DEFAULT_NEIGHBOUR_RADIUS,
            filterByDomain,
            filterByTechStack,
            filterByFileClass,
            filterByDocType,
            fileClassWeights,
            filterByRepoSignals,
            filterByPrimaryLanguage,
            boostByRepoSignals,
        } = options;

        const embedding = await this.embedder.embed(query);

        const [profilePassages, chunkPassages] = await Promise.all([
            this.queryProfileLayer(userId, embedding, maxProfiles, profileWeight, {
                filterByDomain, filterByTechStack, filterByRepoSignals, filterByPrimaryLanguage, boostByRepoSignals,
            }),
            this.queryChunkLayer(userId, embedding, query, maxChunks, neighbourRadius, filterByFileClass, filterByDocType, fileClassWeights),
        ]);

        return [...profilePassages, ...chunkPassages].sort((a, b) => b.score - a.score);
    }

    private async queryProfileLayer(
        userId:        string,
        embedding:     number[],
        limit:         number,
        profileWeight: number,
        filters:       ProfileFilters,
    ): Promise<RetrievedPassage[]> {
        const { boostByRepoSignals, ...searchFilters } = filters;
        const rows = await this.search.searchProfiles({ userId, embedding, limit, profileWeight, filters: searchFilters });
        return rows.map((row) => toProfilePassage(row, boostByRepoSignals));
    }

    private async queryChunkLayer(
        userId:            string,
        embedding:         number[],
        queryText:         string,
        limit:             number,
        neighbourRadius:   number,
        filterByFileClass?: string[],
        filterByDocType?:   string[],
        fileClassWeights?:  Record<string, number>,
    ): Promise<RetrievedPassage[]> {
        // Fuse a wider candidate pool (vector + BM25) via Reciprocal Rank Fusion,
        // then cut to `limit`. RRF picks WHICH chunks return (recall); the reported
        // score stays cosine so chunk/profile layers remain comparable on merge.
        const candidatePool = Math.min(limit * 4, 50);
        const { hits, neighbours } = await this.search.searchChunks({
            userId, embedding, queryText, candidatePool, limit,
            fileClasses: filterByFileClass, docTypes: filterByDocType, neighbourRadius,
        });
        const primary = hits.map((row) => toChunkPassage(row, fileClassWeights));
        return [...primary, ...toNeighbourPassages(primary, neighbours)];
    }
}
