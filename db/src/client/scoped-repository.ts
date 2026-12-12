/** @format */
import type { Pool, PoolClient } from 'pg';

import type { WithRepository } from '../contracts/scoped-repository';

/**
 * Build a `WithRepository` over `pool`: each call checks out one client,
 * wraps it with `make`, runs the work, and always releases the client.
 */
export const scopedRepository = <R>(pool: Pool, make: (client: PoolClient) => R): WithRepository<R> =>
    async <T>(work: (repo: R) => Promise<T>): Promise<T> => {
        const client = await pool.connect();
        try {
            return await work(make(client));
        } finally {
            client.release();
        }
    };
