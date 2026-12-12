/**
 * @format
 * Skill vocabulary import use case (spec 001, US1): import the skill canonicals
 * from the enabled sources into skill_ontology, embed the new ones so the
 * resolver picks them up, then merge near-duplicates.
 *
 * Both sources pre-categorise, so there is no LLM categoriser in the loop — the
 * only model call is the embedding backfill. DRY_RUN counts without writing.
 */
import { backfillSkillEmbeddings, dedupeSkillCanonicals, type IEmbeddingProvider } from '@tucaken/ai';
import type { ImportRunCounts } from '@tucaken/db/domain/ontology-import';
import type {
    OntologyImportRunRepository,
    SkillOntologyRepository,
    SkillOntologyWriteRepository,
} from '@tucaken/db';
import type { JobLog } from '../composition.js';
import type { SkillSource } from '../sources/SkillSource.js';
import { emptyCounts } from '../views/import-counts.js';

/** Sources allowed to write (licence allowlist — SC-003). */
const ALLOWED_LICENCES = new Set(['curated', 'derived']);

/** The write operations the loop needs — narrowed for testability. */
export interface SkillWriteOps {
    insertAutoImported(canonical: string, display: string, category: string, source: string, licence: string, url: string | null): Promise<{ id: string; curatedSkip: boolean }>;
    insertAliases(id: string, aliases: readonly string[], source: string): Promise<number>;
}

/**
 * Drain one source into the write repo, mutating `counts`. Licence-gated (an
 * off-allowlist source writes nothing). On a curated collision the import's name
 * + aliases attach as aliases of the curated canonical (FR-008). DRY_RUN counts
 * without writing.
 */
export const importSource = async (
    src: SkillSource,
    write: SkillWriteOps,
    dryRun: boolean,
    counts: ImportRunCounts,
    log: Pick<JobLog, 'warn'>,
): Promise<void> => {
    if (!ALLOWED_LICENCES.has(src.licence)) {
        log.warn({ source: src.name, licence: src.licence }, 'skill_import.source_rejected (licence not on allowlist)');
        return;
    }
    for await (const entry of src.fetch()) {
        counts.entriesFetched++;
        const meta = entry.source_metadata as { category?: unknown; aliases?: unknown };
        const category = typeof meta?.category === 'string' ? meta.category : 'other';
        const aliases = Array.isArray(meta?.aliases) ? (meta.aliases as string[]) : (entry.keywords ?? []);
        if (dryRun) { counts.entriesInserted++; continue; }

        const { id, curatedSkip } = await write.insertAutoImported(
            entry.proposed_canonical_name, entry.proposed_display_name, category, src.name, src.licence, null,
        );
        if (curatedSkip) {
            counts.aliasMerges += await write.insertAliases(id, [entry.proposed_canonical_name, ...aliases], src.name);
        } else {
            counts.entriesInserted++;
            counts.aliasMerges += await write.insertAliases(id, aliases, src.name);
        }
    }
};

export interface ImportSkillsDeps {
    readonly runs:     Pick<OntologyImportRunRepository, 'begin' | 'finish'>;
    readonly write:    SkillWriteOps & Pick<SkillOntologyWriteRepository, 'mergeCanonical'>;
    readonly skills:   Parameters<typeof backfillSkillEmbeddings>[0] & Pick<SkillOntologyRepository, 'loadActiveWithEmbeddings'>;
    readonly embedder: IEmbeddingProvider;
    readonly log:      JobLog;
}

export interface ImportSkillsInput {
    readonly sources: readonly SkillSource[];
    readonly dryRun:  boolean;
    /** Pairs at or above this similarity are merged automatically. */
    readonly autoMergeThreshold: number;
    /** Pairs in [reviewFloor, autoMergeThreshold) are logged as review candidates. */
    readonly reviewFloor: number;
}

/**
 * Near-duplicate pass (FR-006, US3) over the now-embedded canonicals: auto-merge
 * pairs at or above the threshold, log the grey band as review candidates.
 * Runs after the embed (it needs vectors). Mutates `counts`.
 */
const dedupeImported = async (deps: ImportSkillsDeps, input: ImportSkillsInput, counts: ImportRunCounts): Promise<void> => {
    const candidates = await deps.skills.loadActiveWithEmbeddings();
    const actions = dedupeSkillCanonicals(candidates, {
        autoMergeThreshold: input.autoMergeThreshold,
        reviewFloor:        input.reviewFloor,
    });
    const nameById = new Map(candidates.map((c) => [c.id, c.canonical]));
    for (const a of actions) {
        if (a.kind === 'merge') {
            await deps.write.mergeCanonical(a.keepId, a.dropId, nameById.get(a.dropId) ?? '', 'auto-dedup');
            counts.entriesDeactivated++;
        } else {
            counts.reviewQueueAdded++;
            deps.log.info({ keep: nameById.get(a.keepId), drop: nameById.get(a.dropId), similarity: a.similarity }, 'skill_import.dedup_review_candidate');
        }
    }
};

/** Import, embed and dedupe; records the run unless dry. Returns the counts and embeddings made. */
export const runSkillImport = async (
    deps: ImportSkillsDeps,
    input: ImportSkillsInput,
): Promise<{ counts: ImportRunCounts; embedded: number }> => {
    const counts = emptyCounts();
    const runId = input.dryRun ? null : await deps.runs.begin('skill_vocabulary', 'manual');
    try {
        for (const src of input.sources) await importSource(src, deps.write, input.dryRun, counts, deps.log);
        const embedded = input.dryRun ? 0 : await backfillSkillEmbeddings(deps.skills, deps.embedder);
        if (!input.dryRun) await dedupeImported(deps, input, counts);
        if (runId) await deps.runs.finish(runId, 'success', counts);
        return { counts, embedded };
    } catch (err) {
        if (runId) await deps.runs.finish(runId, 'failed', counts, { errorSummary: String(err) }).catch(() => { /* best-effort */ });
        throw err;
    }
};
