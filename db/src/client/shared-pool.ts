/**
 * @format
 * One pg Pool per process for the transitional `fromEnvironment()` factories.
 *
 * Before this, every `RdsVectorStore.fromEnvironment()` call built its own
 * 5-connection pool and nothing closed it: job-strategist calls it at six
 * sites, so one run could hold dozens of idle connections. Sharing one pool
 * caps that at the pool's `max`. Jobs should inject their own pool instead;
 * the factories go away as each job is repointed (Phase 4).
 */
import type { Pool } from 'pg';

import { createPool, poolConfigFromEnv } from './create-pool';

let shared: Pool | undefined;

export const sharedPoolFromEnv = (env: NodeJS.ProcessEnv = process.env): Pool => {
    shared ??= createPool(poolConfigFromEnv(env, 'tucaken-shared'));
    return shared;
};

/** Test-only: forget the memoised pool so each test starts clean. */
export const resetSharedPoolForTests = (): void => {
    shared = undefined;
};
