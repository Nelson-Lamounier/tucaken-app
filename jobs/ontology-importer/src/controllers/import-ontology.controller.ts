/**
 * @format
 * Ontology import use case: import each enabled source, then send the entries
 * no source could resolve to one pooled Bedrock batch (or straight to the
 * review queue when there are too few to justify a batch).
 *
 * A source that throws is recorded as a failed run and the rest continue; the
 * caller (run-import.ts) owns the pool and teardown.
 */
import type {
    OntologyImportRunRepository,
    OntologyImportSourceRepository,
    OntologyReviewQueueRepository,
} from '@tucaken/db';
import type { BedrockBatchClassifier, PooledItem } from '../ai/outputs/agents/BedrockBatchClassifier.js';
import { buildJsonlRecords } from '../ai/outputs/agents/BedrockBatchClassifier.js';
import type { JobLog } from '../composition.js';
import type { TriggeredBy } from '../env.js';
import type { OntologyImporter } from '../importer/OntologyImporter.js';
import type { OntologyImportMetrics } from '../metrics.js';
import type { Source } from '../sources/Source.js';
import { emptyCounts } from '../views/import-counts.js';

export interface ImportOntologyDeps {
    readonly runs:          Pick<OntologyImportRunRepository, 'begin' | 'finish' | 'recordBatchRun'>;
    readonly importSources: Pick<OntologyImportSourceRepository, 'incrementMissesOlderThan' | 'deactivateStale'>;
    readonly reviewQueue:   Pick<OntologyReviewQueueRepository, 'add'>;
    readonly importer:      Pick<OntologyImporter, 'run'>;
    readonly classifier:    Pick<BedrockBatchClassifier, 'submit'>;
    readonly metrics:       OntologyImportMetrics;
    readonly log:           JobLog;
}

export interface ImportOntologyInput {
    readonly sources:               readonly Source[];
    /** Only these source names run; undefined = all. */
    readonly enabled?:              readonly string[];
    readonly triggeredBy:           TriggeredBy;
    readonly deactivationThreshold: number;
    readonly minBatchRecords:       number;
}

/** Import one source, record its run, and add its unresolved entries to `pooled`. */
const importOneSource = async (
    deps: ImportOntologyDeps,
    input: ImportOntologyInput,
    source: Source,
    pooled: PooledItem[],
): Promise<void> => {
    const { runs, importSources, importer, metrics, log } = deps;
    const runStart = new Date();
    const stopTimer = metrics.importDuration.startTimer({ source: source.name });
    const runId = await runs.begin(source.name, input.triggeredBy);
    try {
        const { counts, unresolved } = await importer.run(source, runStart);
        await importSources.incrementMissesOlderThan(source.name, runStart);
        counts.entriesDeactivated += await importSources.deactivateStale(source.name, input.deactivationThreshold);

        for (const entry of unresolved) pooled.push({ entry, ecosystem: source.ecosystem });

        await runs.finish(runId, 'success', counts, {});

        metrics.importEntries.inc({ source: source.name, outcome: 'inserted' }, counts.entriesInserted);
        metrics.importEntries.inc({ source: source.name, outcome: 'updated' }, counts.entriesUpdated);
        metrics.importEntries.inc({ source: source.name, outcome: 'deactivated' }, counts.entriesDeactivated);
        metrics.importEntries.inc({ source: source.name, outcome: 'unresolved' }, counts.unresolvedCount);
        if (counts.entriesFetched > 0) {
            const resolved = counts.entriesInserted + counts.entriesUpdated;
            metrics.resolutionRate.set({ ecosystem: source.ecosystem }, resolved / counts.entriesFetched);
        }
        log.info({ source: source.name, ...counts }, 'import.source.complete');
    } catch (err) {
        await runs.finish(runId, 'failed', emptyCounts(), { errorSummary: String(err) }).catch(() => {});
        log.error({ source: source.name, err: String(err) }, 'import.source.failed');
    } finally {
        stopTimer();
    }
};

/** Submit the pooled Layer-4 batch, or queue the entries for review when below the minimum. */
const routePooled = async (deps: ImportOntologyDeps, input: ImportOntologyInput, pooled: PooledItem[]): Promise<void> => {
    const { runs, reviewQueue, classifier, log } = deps;
    if (pooled.length >= input.minBatchRecords) {
        const runKey = `import_${Date.now()}`;
        const { records, recordMap } = buildJsonlRecords(pooled);
        const jobArn = await classifier.submit(records, runKey);
        await runs.recordBatchRun('pooled_llm_batch', input.triggeredBy, jobArn, recordMap, runKey);
        log.info({ pooled: pooled.length, jobArn }, 'import.batch.submitted');
        return;
    }
    if (pooled.length === 0) return;
    for (const { entry, ecosystem } of pooled) {
        await reviewQueue.add({ rawName: entry.source_identifier, ecosystem, source: 'pooled_llm_batch', reason: 'llm_maybe', suggestedCategory: null, llmReasoning: 'below MIN_BATCH_RECORDS' }).catch(() => {});
    }
    log.info({ pooled: pooled.length, min: input.minBatchRecords }, 'import.batch.below_min.queued_for_review');
};

export const runOntologyImport = async (deps: ImportOntologyDeps, input: ImportOntologyInput): Promise<void> => {
    const pooled: PooledItem[] = [];
    for (const source of input.sources) {
        if (input.enabled && !input.enabled.includes(source.name)) continue;
        await importOneSource(deps, input, source, pooled);
    }
    await routePooled(deps, input, pooled);
};
