/**
 * @format
 * Book one model call into the usage ledger, then warn when the user's
 * month-to-date spend crosses the alert threshold or the limit. Moved from
 * ai-shared `recordBedrockCost`; the ledger is injected instead of a pool.
 */
import type { IUsageReader, IUsageSink } from '@tucaken/db/contracts';

import { toUsageEntry, type CostRecord } from '../models/usage-pricing';
import { checkBudget } from './budget';

/** What booking a call needs: the write, and the two budget reads. */
export type UsageLedger = IUsageSink & Pick<IUsageReader, 'monthToDateCents' | 'getOrCreateBudget'>;

export const bookUsage = async (usage: UsageLedger, record: CostRecord): Promise<void> => {
    await usage.record(toUsageEntry(record));

    const budget = await checkBudget(usage, record.userId);

    if (budget.level === 'exceeded') {
        console.warn('[bedrock-cost] user exceeded monthly budget', {
            userId:     record.userId,
            spendCents: budget.spendCents,
            limitCents: budget.limitCents,
        });
        // NOTE(production): throw BudgetExceededError here to reject job start
        // when spend >= monthlyLimitCents (pre-flight check, not post-call).
    } else if (budget.level === 'approaching') {
        console.warn('[bedrock-cost] user approaching monthly budget', {
            userId:     record.userId,
            spendCents: budget.spendCents,
            limitCents: budget.limitCents,
            pct: budget.pct,
        });
    }
};
