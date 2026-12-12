/**
 * @format
 * Batch follow-up use case: for each pending pooled batch, poll Bedrock; when
 * it has finished, route every classified record to the ontology (yes), the
 * skipped list (no) or the review queue (maybe); a failed batch is closed.
 */
import type { ImportRunCounts } from '@tucaken/db/domain/ontology-import';
import type {
    OntologyImportRunRepository,
    OntologyImportSourceRepository,
    OntologyReviewQueueRepository,
    OntologySkippedImportRepository,
    OntologyWriteRepository,
} from '@tucaken/db';
import type { BedrockBatchClassifier } from '../ai/outputs/agents/BedrockBatchClassifier.js';
import { parseModelOutput } from '../ai/outputs/agents/BedrockBatchClassifier.js';
import type { JobLog } from '../composition.js';
import { emptyCounts } from '../views/import-counts.js';

type FollowupRun = Awaited<ReturnType<OntologyImportRunRepository['findPendingBatches']>>[number];

export interface BatchFollowupDeps {
    readonly runs:          Pick<OntologyImportRunRepository, 'findPendingBatches' | 'finish'>;
    readonly ontology:      Pick<OntologyWriteRepository, 'insertAutoImported'>;
    readonly importSources: Pick<OntologyImportSourceRepository, 'upsertSeen'>;
    readonly skipped:       Pick<OntologySkippedImportRepository, 'add'>;
    readonly reviewQueue:   Pick<OntologyReviewQueueRepository, 'add'>;
    readonly classifier:    Pick<BedrockBatchClassifier, 'retrieve' | 'readResults'>;
    readonly log:           JobLog;
}

const TERMINAL_FAILURES = new Set(['Failed', 'Stopped', 'Expired']);

/**
 * Route one classified batch record to insert / skip / review-queue, mutating
 * `counts`. Returns true if the record errored so the caller can tally it — a
 * single bad record (DB constraint, parse failure, transient pg error) must
 * NOT abort the whole batch; the unrouted record is re-pooled next import.
 */
const routeBatchRecord = async (
    record: Parameters<typeof parseModelOutput>[0],
    run:    FollowupRun,
    deps:   BatchFollowupDeps,
    counts: ImportRunCounts,
): Promise<boolean> => {
    try {
        const { decision, category, reasoning } = parseModelOutput(record);
        const mapped = run.recordMap[record.recordId];
        if (!mapped) { deps.log.warn({ recordId: record.recordId }, 'followup.unmapped_record'); return false; }
        const { ecosystem, identifier } = mapped;

        if (decision === 'yes' && category) {
            const id = await deps.ontology.insertAutoImported(identifier.toLowerCase(), identifier, category, 'pooled_llm_batch');
            await deps.importSources.upsertSeen(id, 'pooled_llm_batch', identifier, null, {});
            counts.entriesInserted++;
        } else if (decision === 'no') {
            await deps.skipped.add({ rawName: identifier, ecosystem, source: 'pooled_llm_batch', llmDecision: 'no', llmReasoning: reasoning ?? null, llmRunId: run.llmBatchId });
        } else {
            await deps.reviewQueue.add({ rawName: identifier, ecosystem, source: 'pooled_llm_batch', reason: 'llm_maybe', suggestedCategory: category ?? null, llmReasoning: reasoning ?? null });
            counts.reviewQueueAdded++;
        }
        return false;
    } catch (err) {
        deps.log.warn({ recordId: record.recordId, err: String(err) }, 'followup.record_failed');
        return true;
    }
};

/** Poll one pending batch; route its records when complete. */
const followUpBatch = async (deps: BatchFollowupDeps, run: FollowupRun): Promise<void> => {
    const { runs, classifier, log } = deps;
    const { status } = await classifier.retrieve(run.llmBatchId);
    if (status !== 'Completed' && status !== 'PartiallyCompleted') {
        if (TERMINAL_FAILURES.has(status)) {
            await runs.finish(run.id, 'failed', emptyCounts(), { errorSummary: `batch ${status}` }).catch(() => {});
            log.warn({ batch: run.llmBatchId, status }, 'followup.batch.failed');
        } else {
            log.info({ batch: run.llmBatchId, status }, 'followup.batch.pending');
        }
        return;
    }

    const counts = emptyCounts();
    let recordErrors = 0;
    for await (const record of classifier.readResults(run.runKey)) {
        if (await routeBatchRecord(record, run, deps, counts)) recordErrors++;
    }
    if (recordErrors > 0) log.warn({ batch: run.llmBatchId, recordErrors }, 'followup.record_errors');

    await runs.finish(run.id, 'success', counts, {});
    log.info({ batch: run.llmBatchId, ...counts }, 'followup.batch.complete');
};

export const runBatchFollowup = async (deps: BatchFollowupDeps): Promise<void> => {
    const pending = await deps.runs.findPendingBatches();
    deps.log.info({ pending: pending.length }, 'followup.start');
    for (const run of pending) await followUpBatch(deps, run);
};
