/**
 * @format
 * Per-application isolated cost of the summary passes (strategist-summary +
 * strategist-summary-rewrite). The rows come from the usage ledger reader;
 * this sums them.
 */
import type { IUsageReader, SummaryCostPass } from '@tucaken/db/contracts';

export type { SummaryCostPass };

export interface SummaryCostSummary {
    passes: SummaryCostPass[];
    total: { calls: number; inputTokens: number; outputTokens: number; costCents: number };
}

export const totalSummaryCost = (passes: SummaryCostPass[]): SummaryCostSummary => {
    const total = passes.reduce(
        (a, p) => ({
            calls: a.calls + 1,
            inputTokens: a.inputTokens + p.inputTokens,
            outputTokens: a.outputTokens + p.outputTokens,
            costCents: a.costCents + p.costCents,
        }),
        { calls: 0, inputTokens: 0, outputTokens: 0, costCents: 0 },
    );
    return { passes, total };
};

export const summarizeSummaryCost = async (
    usage: Pick<IUsageReader, 'listSummaryPasses'>,
    applicationId: string,
): Promise<SummaryCostSummary> => totalSummaryCost(await usage.listSummaryPasses(applicationId));
