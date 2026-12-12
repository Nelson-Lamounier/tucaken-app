/**
 * @format
 * The one place a runtime `pg` Pool is built.
 *
 * Jobs and services call `createPool(poolConfigFromEnv(process.env, '<name>'))`
 * once in their composition root and pass the pool to repositories; nothing
 * else constructs a Pool (the db-migrate runner keeps its own PG*-based pool
 * in `src/migrate/bootstrap.ts`).
 *
 * SSL matches the existing jobs: off for the PgBouncer leg (it terminates TLS
 * to the server itself); `RDS_SSL=require` encrypts a direct connection
 * without verifying the certificate, for local tunnels and evals.
 */
import { Pool } from 'pg';

export type PoolConfigInput = {
    readonly host: string;
    readonly port: number;
    readonly database: string;
    readonly user: string;
    readonly password: string;
    readonly ssl: boolean;
    readonly max: number;
    readonly applicationName: string;
};

const DEFAULT_PORT = 5432;
const DEFAULT_MAX = 5;
const CONNECT_TIMEOUT_MS = 10_000;

const required = (env: NodeJS.ProcessEnv, name: string): string => {
    const value = env[name];
    if (!value) throw new Error(`${name} is required`);
    return value;
};

/** Reads RDS_HOST, RDS_PORT, RDS_DB_NAME, RDS_USER, RDS_PASSWORD and RDS_SSL. */
export const poolConfigFromEnv = (env: NodeJS.ProcessEnv, applicationName: string): PoolConfigInput => ({
    host: required(env, 'RDS_HOST'),
    port: env.RDS_PORT ? Number.parseInt(env.RDS_PORT, 10) : DEFAULT_PORT,
    database: required(env, 'RDS_DB_NAME'),
    user: required(env, 'RDS_USER'),
    password: required(env, 'RDS_PASSWORD'),
    ssl: env.RDS_SSL === 'require',
    max: DEFAULT_MAX,
    applicationName,
});

export const createPool = (config: PoolConfigInput): Pool =>
    new Pool({
        host: config.host,
        port: config.port,
        database: config.database,
        user: config.user,
        password: config.password,
        ssl: config.ssl ? { rejectUnauthorized: false } : false,
        max: config.max,
        connectionTimeoutMillis: CONNECT_TIMEOUT_MS,
        application_name: config.applicationName,
    });
