import { describe, it, expect, jest, beforeEach } from '@jest/globals';

const mockEnrichRole         = jest.fn();
const mockEmbedAndPersist    = jest.fn();
const mockBookUsage          = jest.fn();

jest.mock('../../ai/outputs/agents/enrich-role.js', () => ({ enrichRole: mockEnrichRole }));
jest.mock('../../ai/inputs/embed.js', () => ({ embedAndPersistEntry: mockEmbedAndPersist }));
jest.mock('@tucaken/ai', () => ({ bookUsage: mockBookUsage }));

import { enrichAndEmbedRole } from '../enrich-role.controller.js';
import type { ResumeExperience } from '../../ai/outputs/agents/extract-career.js';

const EXP: ResumeExperience = {
  company: 'TechCorp',
  title: 'Senior Engineer',
  period: '2020-2023',
  highlights: ['Led team'],
  confidenceFlags: [],
};

const ENRICHED = {
  roleDescription: 'desc',
  responsibilities: ['r1'],
  transferableSkills: ['s1'],
  industryContext: 'ctx',
  typicalTechStack: ['ts'],
  careerLevel: 'senior' as const,
};

const log = { info: jest.fn(), warn: jest.fn() };

/** Fake career repository that records each enrichment status write in order. */
function makeCareers(enrichedCount = 0) {
  const writes: string[] = [];
  const careers = {
    countEnrichedExperience: jest.fn(async () => enrichedCount),
    markEnrichmentSkipped:   jest.fn(async (_id: string, reason: string) => {
      writes.push(reason === 'free_tier_limit' ? 'skipped:free_tier' : 'skipped:no_results');
    }),
    markEnriching:          jest.fn(async () => { writes.push('enriching'); }),
    markEnrichmentFailed:   jest.fn(async () => { writes.push('failed'); }),
    markEnrichmentComplete: jest.fn(async () => { writes.push('complete'); }),
  };
  return { careers, writes };
}

const USAGE = {} as never;
const EMBED = { tag: 'embed-deps' } as never;

const baseArgs = (careers: ReturnType<typeof makeCareers>['careers']) => ({
  careers: careers as never,
  usage: USAGE,
  embed: EMBED,
  region: 'eu-west-1',
  userId: 'u1',
  importId: 'imp1',
  searchTool: { search: jest.fn(async () => []) } as never,
  log: log as never,
  exp: EXP,
  careerEntryId: 'ce1',
  roleIndex: 0,
});

describe('enrichAndEmbedRole', () => {
  beforeEach(() => {
    jest.clearAllMocks();
    mockEmbedAndPersist.mockResolvedValue(3 as never);
    // the controller calls bookUsage(...).catch(...) — the mock must
    // return a promise or the .catch() throws synchronously.
    mockBookUsage.mockResolvedValue(undefined as never);
  });

  it('skips enrichment when the free-tier cap is reached, still embeds', async () => {
    const { careers, writes } = makeCareers(5); // >= FREE_TIER_ENRICHMENT_CAP
    const res = await enrichAndEmbedRole(baseArgs(careers));

    expect(res.outcome).toBe('skipped');
    expect(res.embeddings).toBe(3);
    expect(mockEnrichRole).not.toHaveBeenCalled();
    expect(writes).toContain('skipped:free_tier');
    // embed called with null enrichment
    expect(mockEmbedAndPersist).toHaveBeenCalledWith(
      EMBED, 'u1', 'ce1', EXP, null, 'imp1',
    );
  });

  it('marks complete and embeds enriched data on success', async () => {
    const { careers, writes } = makeCareers(0);
    mockEnrichRole.mockResolvedValue({ data: ENRICHED, inputTokens: 100, outputTokens: 50 } as never);

    const res = await enrichAndEmbedRole(baseArgs(careers));

    expect(res.outcome).toBe('success');
    expect(res.embeddings).toBe(3);
        expect(writes).toContain('enriching');
    expect(writes).toContain('complete');
    expect(mockBookUsage).toHaveBeenCalled();
    expect(mockEmbedAndPersist).toHaveBeenCalledWith(
      EMBED, 'u1', 'ce1', EXP, ENRICHED, 'imp1',
    );
  });

  it('marks skipped:no_results when enrichRole returns null data', async () => {
    const { careers, writes } = makeCareers(0);
    mockEnrichRole.mockResolvedValue({ data: null, inputTokens: 0, outputTokens: 0 } as never);

    const res = await enrichAndEmbedRole(baseArgs(careers));

    expect(res.outcome).toBe('skipped');
    expect(writes).toContain('skipped:no_results');
    expect(mockBookUsage).not.toHaveBeenCalled();
  });

  it('marks failed without a double status write when enrichRole throws', async () => {
    const { careers, writes } = makeCareers(0);
    mockEnrichRole.mockRejectedValue(new Error('bedrock 500') as never);

    const res = await enrichAndEmbedRole(baseArgs(careers));

    expect(res.outcome).toBe('failed');
        expect(writes).toContain('failed');
    // The bug this guards: 'failed' must NOT be followed by a skipped/complete write
    expect(writes.filter((w) => w.startsWith('skipped') || w === 'complete')).toHaveLength(0);
    // Embeddings still run so basic retrieval works without enrichment
    expect(mockEmbedAndPersist).toHaveBeenCalled();
    expect(res.embeddings).toBe(3);
  });
});
