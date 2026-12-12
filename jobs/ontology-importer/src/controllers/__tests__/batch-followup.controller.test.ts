/** @format */
import { describe, it, expect, jest } from '@jest/globals';
import { runBatchFollowup, type BatchFollowupDeps } from '../batch-followup.controller.js';

type PendingRun = Awaited<ReturnType<BatchFollowupDeps['runs']['findPendingBatches']>>[number];
type OutputRecord = { recordId: string; modelOutput?: { content?: Array<{ type: string; name?: string; input?: unknown }> } };

const log = { debug: jest.fn(), info: jest.fn(), warn: jest.fn(), error: jest.fn() };

const classified = (recordId: string, decision: string, category: string | null): OutputRecord => ({
    recordId,
    modelOutput: { content: [{ type: 'tool_use', name: 'classify_package', input: { decision, category, reasoning: 'r' } }] },
});

const pendingRun = (): PendingRun => ({
    id: 'run-1',
    source: 'pooled_llm_batch',
    llmBatchId: 'arn:job',
    runKey: 'import_1',
    recordMap: {
        r1: { ecosystem: 'npm', identifier: 'Express' },
        r2: { ecosystem: 'npm', identifier: 'left-pad' },
        r3: { ecosystem: 'npm', identifier: 'odd-pkg' },
        r4: { ecosystem: 'npm', identifier: 'breaks' },
    },
});

const buildDeps = (status: string, records: OutputRecord[]) => {
    const mocks = {
        runs: { findPendingBatches: jest.fn(async () => [pendingRun()]), finish: jest.fn(async () => undefined) },
        ontology: {
            insertAutoImported: jest.fn(async (canonical: string): Promise<string> => {
                if (canonical === 'breaks') throw new Error('constraint');
                return `id-${canonical}`;
            }),
        },
        importSources: { upsertSeen: jest.fn(async () => undefined) },
        skipped: { add: jest.fn(async () => undefined) },
        reviewQueue: { add: jest.fn(async () => undefined) },
    };
    const deps: BatchFollowupDeps = {
        ...mocks,
        classifier: {
            retrieve: async () => ({ status }),
            readResults: async function* () { yield* records; },
        },
        log,
    };
    return { mocks, deps };
};

describe('runBatchFollowup', () => {
    it('routes a completed batch: yes → ontology, no → skipped, maybe → review; a bad record does not stop the rest', async () => {
        const { mocks, deps } = buildDeps('Completed', [
            classified('r1', 'yes', 'framework_web'),
            classified('r2', 'no', null),
            classified('r3', 'maybe', 'library'),
            classified('r4', 'yes', 'framework_web'),
        ]);

        await runBatchFollowup(deps);

        expect(mocks.ontology.insertAutoImported).toHaveBeenCalledWith('express', 'Express', 'framework_web', 'pooled_llm_batch');
        expect(mocks.importSources.upsertSeen).toHaveBeenCalledWith('id-express', 'pooled_llm_batch', 'Express', null, {});
        expect(mocks.skipped.add).toHaveBeenCalledWith(expect.objectContaining({ rawName: 'left-pad', llmDecision: 'no', llmRunId: 'arn:job' }));
        expect(mocks.reviewQueue.add).toHaveBeenCalledWith(expect.objectContaining({ rawName: 'odd-pkg', reason: 'llm_maybe' }));
        expect(mocks.runs.finish).toHaveBeenCalledWith('run-1', 'success', expect.objectContaining({ entriesInserted: 1, reviewQueueAdded: 1 }), {});
        expect(log.warn).toHaveBeenCalledWith({ batch: 'arn:job', recordErrors: 1 }, 'followup.record_errors');
    });

    it('closes a failed batch as failed and leaves an in-progress one open', async () => {
        const failed = buildDeps('Failed', []);
        await runBatchFollowup(failed.deps);
        expect(failed.mocks.runs.finish).toHaveBeenCalledWith('run-1', 'failed', expect.any(Object), { errorSummary: 'batch Failed' });

        const running = buildDeps('InProgress', []);
        await runBatchFollowup(running.deps);
        expect(running.mocks.runs.finish).not.toHaveBeenCalled();
    });
});
