/** @format */
import { describe, it, expect } from '@jest/globals';
import { summarizeSummaryCost } from './summary-cost.js';

describe('summarizeSummaryCost', () => {
  it('returns per-pass rows and a summed total for the two summary agents', async () => {
    const passes = [
      { agent: 'strategist-summary', model: 'eu.anthropic.claude-sonnet-4-6', inputTokens: 15447, outputTokens: 247, costCents: 5.0046, latencyMs: 6974 },
      { agent: 'strategist-summary-rewrite', model: 'eu.anthropic.claude-sonnet-4-6', inputTokens: 16000, outputTokens: 250, costCents: 5.2, latencyMs: 7000 },
    ];
    const r = await summarizeSummaryCost({ listSummaryPasses: async () => passes }, 'app-uuid');
    expect(r.passes).toHaveLength(2);
    expect(r.passes[0]).toEqual({ agent: 'strategist-summary', model: 'eu.anthropic.claude-sonnet-4-6', inputTokens: 15447, outputTokens: 247, costCents: 5.0046, latencyMs: 6974 });
    expect(r.total).toEqual({ calls: 2, inputTokens: 31447, outputTokens: 497, costCents: 10.2046 });
  });
});
