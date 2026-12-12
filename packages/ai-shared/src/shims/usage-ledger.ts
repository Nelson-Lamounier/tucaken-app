/** @format */
import type { Pool } from 'pg';

import type { UsageLedger } from '@tucaken/ai';
import { PgUsageRepository } from '@tucaken/db';

/** The pool-based cost context the jobs pass today, as `{ usage }` for @tucaken/ai. */
export const withUsageLedger = <T extends { pool: Pool }>(ctx: T): Omit<T, 'pool'> & { usage: UsageLedger } => {
    const { pool, ...rest } = ctx;
    return { ...rest, usage: new PgUsageRepository(pool) };
};
