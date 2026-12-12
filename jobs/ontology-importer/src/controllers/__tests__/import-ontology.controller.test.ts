/** @format */
import { describe, it, expect, jest } from '@jest/globals';
import { Registry } from 'prom-client';
import type { ImportRunCounts, RawImportEntry } from '@tucaken/db/domain/ontology-import';
import { buildMetrics } from '../../metrics.js';
import type { Source } from '../../sources/Source.js';
import { emptyCounts } from '../../views/import-counts.js';
import { runOntologyImport, type ImportOntologyDeps, type ImportOntologyInput } from '../import-ontology.controller.js';

const log = { debug: jest.fn(), info: jest.fn(), warn: jest.fn(), error: jest.fn() };

const entry = (id: string): RawImportEntry => ({
    source_identifier: id, proposed_canonical_name: id, proposed_display_name: id, source_metadata: {},
});

const source = (name: string): Source => ({ name, ecosystem: 'npm', async *fetch() { /* the importer is faked */ } });

/** Fakes: `unresolvedBySource` sets what each source leaves unresolved; a source named "broken" throws. */
const buildDeps = (unresolvedBySource: Record<string, number>) => {
    const mocks = {
        runs: {
            begin: jest.fn(async (name: string) => `run-${name}`),
            finish: jest.fn(async () => undefined),
            recordBatchRun: jest.fn(async () => 'batch-run'),
        },
        importSources: {
            incrementMissesOlderThan: jest.fn(async () => 0),
            deactivateStale: jest.fn(async () => 0),
        },
        reviewQueue: { add: jest.fn(async () => undefined) },
        classifier: { submit: jest.fn<(records: readonly unknown[], runKey: string) => Promise<string>>(async () => 'arn:job') },
    };
    const deps: ImportOntologyDeps = {
        ...mocks,
        importer: {
            run: async (src: Source): Promise<{ counts: ImportRunCounts; unresolved: RawImportEntry[] }> => {
                if (src.name === 'broken') throw new Error('registry down');
                const n = unresolvedBySource[src.name] ?? 0;
                return { counts: { ...emptyCounts(), entriesFetched: n }, unresolved: Array.from({ length: n }, (_, i) => entry(`${src.name}-${i}`)) };
            },
        },
        metrics: buildMetrics(new Registry()),
        log,
    };
    return { mocks, deps };
};

const input = (sources: Source[], minBatchRecords: number): ImportOntologyInput => ({
    sources, triggeredBy: 'manual', deactivationThreshold: 3, minBatchRecords,
});

describe('runOntologyImport', () => {
    it('records a failing source as failed and carries on with the next', async () => {
        const { mocks, deps } = buildDeps({ npm: 0 });
        await runOntologyImport(deps, input([source('broken'), source('npm')], 100));

        expect(mocks.runs.finish).toHaveBeenCalledWith('run-broken', 'failed', expect.any(Object), { errorSummary: 'Error: registry down' });
        expect(mocks.runs.finish).toHaveBeenCalledWith('run-npm', 'success', expect.any(Object), {});
    });

    it('skips sources not in the enabled list', async () => {
        const { mocks, deps } = buildDeps({});
        await runOntologyImport(deps, { ...input([source('npm'), source('pypi')], 100), enabled: ['pypi'] });
        expect(mocks.runs.begin.mock.calls.map((c) => c[0])).toEqual(['pypi']);
    });

    it('pools unresolved entries across sources into one batch once they reach the minimum', async () => {
        const { mocks, deps } = buildDeps({ npm: 2, pypi: 1 });
        await runOntologyImport(deps, input([source('npm'), source('pypi')], 3));

        expect(mocks.classifier.submit).toHaveBeenCalledTimes(1);
        expect(mocks.classifier.submit.mock.calls[0][0]).toHaveLength(3);
        expect(mocks.runs.recordBatchRun).toHaveBeenCalledWith('pooled_llm_batch', 'manual', 'arn:job', expect.any(Object), expect.stringMatching(/^import_/));
        expect(mocks.reviewQueue.add).not.toHaveBeenCalled();
    });

    it('queues the pooled entries for review instead of a batch when below the minimum', async () => {
        const { mocks, deps } = buildDeps({ npm: 2 });
        await runOntologyImport(deps, input([source('npm')], 3));

        expect(mocks.classifier.submit).not.toHaveBeenCalled();
        expect(mocks.reviewQueue.add).toHaveBeenCalledTimes(2);
        expect(mocks.reviewQueue.add).toHaveBeenCalledWith(expect.objectContaining({ rawName: 'npm-0', reason: 'llm_maybe', llmReasoning: 'below MIN_BATCH_RECORDS' }));
    });
});
