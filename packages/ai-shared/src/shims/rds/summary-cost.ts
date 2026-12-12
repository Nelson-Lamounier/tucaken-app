/** @format */
import type { Pool } from 'pg';

import { summarizeSummaryCost as summarise, type SummaryCostSummary } from '@tucaken/ai';
import { PgUsageRepository } from '@tucaken/db';

export type { SummaryCostPass, SummaryCostSummary } from '@tucaken/ai';

/**
 * @deprecated transitional — removed when job-strategist is repointed
 * (Phase 4): call `summarizeSummaryCost` from `@tucaken/ai` with an
 * `IUsageReader`.
 */
export const summarizeSummaryCost = (pool: Pool, applicationId: string): Promise<SummaryCostSummary> =>
    summarise(new PgUsageRepository(pool), applicationId);
