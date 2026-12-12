import { computeCostCents } from './usage-pricing';

describe('computeCostCents', () => {
  it('computes Haiku costs correctly', () => {
    const result = computeCostCents(
      'eu.anthropic.claude-haiku-4-5-20251001-v1:0',
      1000,
      500,
    );
    expect(result.inputCostCents).toBeCloseTo(0.080, 3);
    expect(result.outputCostCents).toBeCloseTo(0.200, 3);
    expect(result.totalCostCents).toBeCloseTo(0.280, 3);
  });

  it('computes Titan costs correctly (output is zero)', () => {
    const result = computeCostCents('amazon.titan-embed-text-v2:0', 500, 0);
    expect(result.inputCostCents).toBeCloseTo(0.0013002, 6);
    expect(result.outputCostCents).toBe(0);
  });

  it('falls back to default pricing for unknown model', () => {
    const result = computeCostCents('unknown-model', 1000, 1000);
    expect(result.totalCostCents).toBeGreaterThan(0);
  });

  it('prices the bare (non-EU) Haiku id like the EU profile id', () => {
    const bare = computeCostCents('anthropic.claude-haiku-4-5-20251001-v1:0', 1000, 500);
    const eu   = computeCostCents('eu.anthropic.claude-haiku-4-5-20251001-v1:0', 1000, 500);
    expect(bare.totalCostCents).toBeCloseTo(eu.totalCostCents, 6);
  });

  it('prices the bare Sonnet id (the only valid eu inference-profile form)', () => {
    // The dated `...-20260310-v1:0` form is not a valid eu inference-profile
    // id; every agent emits the bare `eu.anthropic.claude-sonnet-4-6`. Verify
    // it maps to Sonnet rates explicitly (input 0.300 / output 1.500 per 1k).
    const sonnet = computeCostCents('eu.anthropic.claude-sonnet-4-6', 1000, 500);
    expect(sonnet.inputCostCents).toBeCloseTo(0.300, 3);
    expect(sonnet.outputCostCents).toBeCloseTo(0.750, 3);
    expect(sonnet.totalCostCents).toBeCloseTo(1.050, 3);
  });
});
