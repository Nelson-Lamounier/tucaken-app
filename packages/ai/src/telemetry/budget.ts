/**
 * @format
 * Monthly budget check: compares the user's month-to-date spend with their
 * budget. `exceeded` at or over the limit; `approaching` at or over the
 * alert threshold (a percentage of the limit); otherwise `ok`. Logic moved
 * unchanged from ai-shared `recordBedrockCost`.
 */
import type { IUsageReader } from '@tucaken/db/contracts';

export type BudgetLevel = 'ok' | 'approaching' | 'exceeded';

export interface BudgetStatus {
    readonly level: BudgetLevel;
    readonly spendCents: number;
    readonly limitCents: number;
    /** Spend as a whole percentage of the limit. */
    readonly pct: number;
}

const levelFor = (spend: number, limit: number, threshold: number): BudgetLevel => {
    if (spend >= limit) return 'exceeded';
    if (spend >= threshold) return 'approaching';
    return 'ok';
};

export const checkBudget = async (
    usage: Pick<IUsageReader, 'monthToDateCents' | 'getOrCreateBudget'>,
    userId: string,
): Promise<BudgetStatus> => {
    const spendCents = await usage.monthToDateCents(userId);
    const budget = await usage.getOrCreateBudget(userId);
    const threshold = budget.monthlyLimitCents * (budget.alertThresholdPct / 100);
    return {
        level: levelFor(spendCents, budget.monthlyLimitCents, threshold),
        spendCents,
        limitCents: budget.monthlyLimitCents,
        pct: Math.round((spendCents / budget.monthlyLimitCents) * 100),
    };
};
