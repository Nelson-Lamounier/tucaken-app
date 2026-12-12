/** @format */
import { describe, it, expect, jest } from '@jest/globals';
import type { Pool, PoolClient } from 'pg';

import { scopedRepository } from './scoped-repository';

const fakePool = () => {
    const release = jest.fn();
    const client = { release } as unknown as PoolClient;
    const connect = jest.fn(async () => client);
    return { pool: { connect } as unknown as Pool, client, release };
};

describe('scopedRepository', () => {
    it('lends a repository built on one client and releases it', async () => {
        const { pool, client, release } = fakePool();
        const withRepo = scopedRepository(pool, (c) => ({ c }));
        const seen = await withRepo(async (repo) => repo.c);
        expect(seen).toBe(client);
        expect(release).toHaveBeenCalledTimes(1);
    });

    it('releases the client when the work throws', async () => {
        const { pool, release } = fakePool();
        const withRepo = scopedRepository(pool, (c) => ({ c }));
        await expect(withRepo(async () => { throw new Error('boom'); })).rejects.toThrow('boom');
        expect(release).toHaveBeenCalledTimes(1);
    });
});
