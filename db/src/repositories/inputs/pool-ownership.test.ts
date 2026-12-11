/**
 * @format
 * Pool ownership for the stores that used to build their own pg Pool
 * (RdsVectorStore, RdsExperienceVectorStore, RdsSyncStateRepository).
 *
 * A store that builds its own pool silently multiplies connections per job
 * (the 2026-07-05 outage pattern). These tests pin the rule: stores never
 * construct a Pool, never close one, and the transitional fromEnvironment()
 * factories all share ONE pool per process.
 */
import { afterEach, beforeEach, describe, expect, it, jest } from '@jest/globals';

const poolCtor = jest.fn();
jest.mock('pg', () => ({
    Pool: jest.fn().mockImplementation((config: unknown) => {
        poolCtor(config);
        return { query: jest.fn(), connect: jest.fn(), end: jest.fn() };
    }),
}));

import type { Pool } from 'pg';

import { resetSharedPoolForTests } from '../../client/shared-pool';
import { RdsExperienceVectorStore } from './RdsExperienceVectorStore';
import { RdsSyncStateRepository } from './RdsSyncStateRepository';
import { RdsVectorStore } from './RdsVectorStore';

const ENV = {
    RDS_HOST: 'db.internal',
    RDS_PORT: '5432',
    RDS_DB_NAME: 'tucaken',
    RDS_USER: 'app',
    RDS_PASSWORD: 'secret',
};

const injected = { query: jest.fn(), connect: jest.fn(), end: jest.fn() } as unknown as Pool;

describe('store pool ownership', () => {
    const saved = { ...process.env };

    beforeEach(() => {
        poolCtor.mockClear();
        resetSharedPoolForTests();
        Object.assign(process.env, ENV);
    });

    afterEach(() => {
        process.env = { ...saved };
    });

    it('never constructs a pool when one is injected', () => {
        new RdsVectorStore(injected, 42, 'sha', null);
        new RdsExperienceVectorStore(injected);
        new RdsSyncStateRepository(injected, 42);

        expect(poolCtor).not.toHaveBeenCalled();
    });

    it('exposes no end(): a store must not close a pool it does not own', () => {
        expect('end' in new RdsVectorStore(injected)).toBe(false);
        expect('end' in new RdsSyncStateRepository(injected)).toBe(false);
    });

    it('fromEnvironment() factories share one pool per process', () => {
        RdsVectorStore.fromEnvironment();
        RdsVectorStore.fromEnvironment();
        RdsExperienceVectorStore.fromEnvironment();
        RdsSyncStateRepository.fromEnvironment();

        expect(poolCtor).toHaveBeenCalledTimes(1);
        expect(poolCtor).toHaveBeenCalledWith(expect.objectContaining({
            host: 'db.internal',
            port: 5432,
            database: 'tucaken',
            ssl: false,
        }));
    });

    it('fromEnvironment() keeps RDS_SSL=require semantics', () => {
        process.env.RDS_SSL = 'require';

        RdsVectorStore.fromEnvironment();

        expect(poolCtor).toHaveBeenCalledWith(expect.objectContaining({ ssl: { rejectUnauthorized: false } }));
    });

    it('fromEnvironment() fails fast on missing configuration', () => {
        delete process.env.RDS_HOST;

        expect(() => RdsVectorStore.fromEnvironment()).toThrow('RDS_HOST is required');
    });
});
