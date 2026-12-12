/** @format */
import { createPool, poolConfigFromEnv } from './create-pool';

const baseEnv = {
    RDS_HOST: 'db.internal',
    RDS_PORT: '6432',
    RDS_DB_NAME: 'tucaken',
    RDS_USER: 'app',
    RDS_PASSWORD: 'secret',
};

describe('poolConfigFromEnv', () => {
    it('maps the RDS_* variables', () => {
        expect(poolConfigFromEnv(baseEnv, 'ingestion')).toEqual({
            host: 'db.internal',
            port: 6432,
            database: 'tucaken',
            user: 'app',
            password: 'secret',
            ssl: false,
            max: 5,
            applicationName: 'ingestion',
        });
    });

    it('turns RDS_SSL=require into an encrypted, non-verifying connection', () => {
        expect(poolConfigFromEnv({ ...baseEnv, RDS_SSL: 'require' }, 'x').ssl).toBe(true);
    });

    it('leaves SSL off for any other RDS_SSL value (PgBouncer leg)', () => {
        expect(poolConfigFromEnv({ ...baseEnv, RDS_SSL: 'true' }, 'x').ssl).toBe(false);
    });

    it('defaults the port to 5432', () => {
        const { RDS_PORT: _omit, ...env } = baseEnv;
        expect(poolConfigFromEnv(env, 'x').port).toBe(5432);
    });

    it.each(['RDS_HOST', 'RDS_DB_NAME', 'RDS_USER', 'RDS_PASSWORD'])('throws when %s is unset', (name) => {
        const env: Record<string, string> = { ...baseEnv };
        delete env[name];
        expect(() => poolConfigFromEnv(env, 'x')).toThrow(`${name} is required`);
    });
});

describe('createPool', () => {
    it('passes max, timeout, ssl and application_name through to pg', async () => {
        const pool = createPool({ ...poolConfigFromEnv(baseEnv, 'job-strategist'), max: 3, ssl: true });
        expect(pool.options).toMatchObject({
            host: 'db.internal',
            max: 3,
            connectionTimeoutMillis: 10_000,
            application_name: 'job-strategist',
            ssl: { rejectUnauthorized: false },
        });
        await pool.end();
    });

    it('sends ssl:false when ssl is off', async () => {
        const pool = createPool(poolConfigFromEnv(baseEnv, 'x'));
        expect(pool.options.ssl).toBe(false);
        await pool.end();
    });
});
