/** @format */
import { describe, it, expect, jest, beforeEach } from '@jest/globals';

const mockEnrichAndEmbedRole = jest.fn();

jest.mock('../enrich-role.controller.js', () => ({ enrichAndEmbedRole: mockEnrichAndEmbedRole }));

import { runEnrichImport, type EnrichImportDeps } from '../enrich-import.controller.js';

const makeDeps = (rows: Array<{ id: string; raw_data: unknown }>) => {
  const imports = { updateStatus: jest.fn(async () => undefined) };
  const careers = { listExperienceEntries: jest.fn(async () => rows) };
  const outcomes: string[] = [];
  const deps = {
    imports, careers, usage: {}, embed: {}, searchTool: {},
    log: { info: jest.fn(), warn: jest.fn() },
    onRoleOutcome: (o: string) => { outcomes.push(o); },
  } as unknown as EnrichImportDeps;
  return { deps, imports, careers, outcomes };
};

const span = { setAttribute: jest.fn() } as never;

describe('runEnrichImport', () => {
  beforeEach(() => { jest.clearAllMocks(); });

  it('enriches every entry in order, counts outcomes, and completes with the embedding total', async () => {
    const { deps, imports, careers, outcomes } = makeDeps([
      { id: 'a', raw_data: { title: 'A' } },
      { id: 'b', raw_data: { title: 'B' } },
    ]);
    mockEnrichAndEmbedRole
      .mockResolvedValueOnce({ embeddings: 3, outcome: 'success' } as never)
      .mockResolvedValueOnce({ embeddings: 1, outcome: 'skipped' } as never);

    await runEnrichImport(deps, { importId: 'imp1', userId: 'u1', awsRegion: 'eu-west-1' }, span);

    expect(imports.updateStatus).toHaveBeenNthCalledWith(1, 'imp1', 'enriching', 'Researching roles');
    expect(careers.listExperienceEntries).toHaveBeenCalledWith('imp1', 'u1');
    expect(mockEnrichAndEmbedRole.mock.calls.map((c) => (c[0] as { careerEntryId: string; roleIndex: number })))
      .toEqual([
        expect.objectContaining({ careerEntryId: 'a', roleIndex: 0, region: 'eu-west-1' }),
        expect.objectContaining({ careerEntryId: 'b', roleIndex: 1 }),
      ]);
    expect(outcomes).toEqual(['success', 'skipped']);
    expect(imports.updateStatus).toHaveBeenLastCalledWith('imp1', 'completed', 'Enrichment complete', {
      embeddingsCreatedCount: 4,
      completedAt: expect.any(Date),
    });
  });
});
