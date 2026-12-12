/** @format */
import type { Pool } from 'pg';

import {
    TitanEmbeddingProvider as AiTitanEmbeddingProvider,
    type TitanCostContext as AiTitanCostContext,
} from '@tucaken/ai';

import { withUsageLedger } from './usage-ledger.js';

/** The pre-@tucaken/ai cost context: a pool instead of a usage ledger. */
export type TitanCostContext = Omit<AiTitanCostContext, 'usage'> & { pool: Pool };

/**
 * @deprecated transitional — removed when the jobs are repointed (Phase 4):
 * pass `{ usage: new PgUsageRepository(pool), … }` to the `@tucaken/ai` class.
 */
export class TitanEmbeddingProvider extends AiTitanEmbeddingProvider {
    constructor(region: string, dimension: 256 | 512 | 1024 = 1024, costCtx?: TitanCostContext) {
        super(region, dimension, costCtx ? withUsageLedger(costCtx) : undefined);
    }
}
