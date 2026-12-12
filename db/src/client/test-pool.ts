/**
 * @format
 * Pool for integration tests against the local stack (deploy/local). Reads the
 * same STACK_PG_* variables as deploy/local/.env, defaulting to the stack's
 * local-only credentials. Test-only: deliberately not exported from the
 * package barrel.
 */
import type { Pool } from 'pg';

import { createPool } from './create-pool';

const DEFAULT_PORT = 5433;

export const testPool = (env: NodeJS.ProcessEnv = process.env): Pool =>
    createPool({
        host: env.STACK_PG_HOST ?? 'localhost',
        port: env.STACK_PG_PORT ? Number.parseInt(env.STACK_PG_PORT, 10) : DEFAULT_PORT,
        database: env.STACK_PG_DATABASE ?? 'tucaken',
        user: env.STACK_PG_USER ?? 'postgres',
        password: env.STACK_PG_PASSWORD ?? 'postgres',
        ssl: false,
        max: 2,
        applicationName: 'tucaken-db-integration-test',
    });
