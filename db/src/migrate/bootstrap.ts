/**
 * @format
 * Database bootstrap: role DDL + checksummed migration runner.
 *
 * Exposes the role DDL, the on-disk migration loader, and `runBootstrap`,
 * which applies them in order against a pg `Pool`. Used by the db-migrate
 * entrypoint (`index.ts`) and by tests.
 *
 * Schema lives entirely in `migrations/`: `000_baseline.sql` (the schema
 * squashed from the original 124 migrations, archived in
 * `migrations-archive/`), `001_reference_data.sql` (seed rows), then new
 * migrations from 002. The DDL here only creates what pg_dump cannot carry:
 * the cluster-level `tucaken_app` role that the baseline GRANTs reference.
 */
import { Pool } from 'pg';
import { createHash } from 'node:crypto';
import * as fs from 'node:fs';
import * as path from 'node:path';

export const DDL = `
-- Application role referenced by GRANTs and RLS policies in the baseline.
-- Roles are cluster-level, so pg_dump leaves them out of 000_baseline.sql.
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'tucaken_app') THEN
    CREATE ROLE tucaken_app NOLOGIN;
  END IF;
END$$;
`;

export function loadMigrations(
    migrationsDir: string = path.resolve(__dirname, '../../migrations'),
): { name: string; sql: string }[] {
    if (!fs.existsSync(migrationsDir)) return [];
    return fs
        .readdirSync(migrationsDir)
        .filter((f) => f.endsWith('.sql'))
        .sort()
        .map((f) => ({
            name: f,
            sql:  fs.readFileSync(path.join(migrationsDir, f), 'utf8'),
        }));
}

export function createPool(overrides: Partial<ConstructorParameters<typeof Pool>[0]> = {}): Pool {
    return new Pool({
        host:     process.env.PGHOST,
        port:     parseInt(process.env.PGPORT ?? '5432', 10),
        database: process.env.PGDATABASE,
        user:     process.env.PGUSER,
        password: process.env.PGPASSWORD,
        ssl:      process.env.PGSSL === 'disable' ? false : { rejectUnauthorized: false },
        max:      1,
        connectionTimeoutMillis: 10_000,
        ...overrides,
    });
}

// ─── Migration ledger ────────────────────────────────────────────────────────
//
// A checksummed `schema_migrations` ledger makes the runner apply each migration
// exactly once and reject a changed historical migration, instead of re-applying
// every file on every boot (which made non-idempotent migrations re-run and could
// halt the whole bootstrap). See docs/decisions/0009-idempotent-re-apply-bootstrap.md.

/** The ledger table. Idempotent so the bootstrap can always ensure it. */
export const SCHEMA_MIGRATIONS_DDL = `
CREATE TABLE IF NOT EXISTS schema_migrations (
    name        TEXT        PRIMARY KEY,
    checksum    TEXT        NOT NULL,
    applied_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);
`;

/** SHA-256 of a migration's SQL — the identity used to detect edited history. */
export function checksum(sql: string): string {
    return createHash('sha256').update(sql).digest('hex');
}

export type MigrationDecision = 'skip' | 'apply' | 'reject';

/**
 * Decide what to do with a migration given the checksum recorded in the ledger
 * (or undefined when it has never been applied). Pure + unit-tested.
 *   - never applied            → apply
 *   - applied, same checksum   → skip
 *   - applied, diff checksum   → reject (the historical migration was edited)
 */
export function decideMigration(currentChecksum: string, recordedChecksum: string | undefined): MigrationDecision {
    if (recordedChecksum === undefined) return 'apply';
    return recordedChecksum === currentChecksum ? 'skip' : 'reject';
}

/** The subset of `pg`'s client this runner needs — keeps it mockable in tests. */
export interface QueryClient {
    query(text: string, values?: unknown[]): Promise<{ rows: Array<Record<string, unknown>> }>;
}

async function loadLedger(client: QueryClient): Promise<Map<string, string>> {
    const r = await client.query('SELECT name, checksum FROM schema_migrations');
    return new Map(r.rows.map((row) => [String(row.name), String(row.checksum)]));
}

async function recordMigration(client: QueryClient, name: string, sum: string): Promise<void> {
    await client.query(
        `INSERT INTO schema_migrations (name, checksum) VALUES ($1, $2)
         ON CONFLICT (name) DO UPDATE SET checksum = EXCLUDED.checksum, applied_at = now()`,
        [name, sum],
    );
}

/**
 * Apply the role DDL, ensure the ledger, then every migration not yet
 * recorded, in lexical order. A recorded migration whose SQL has changed is
 * rejected (history is immutable). Separated from `runBootstrap` so tests can
 * drive it with a mock client and an injected migration list.
 */
export async function applyMigrations(
    client: QueryClient,
    migrations: { name: string; sql: string }[] = loadMigrations(),
): Promise<void> {
    await client.query(DDL);
    await client.query(SCHEMA_MIGRATIONS_DDL);

    const ledger = await loadLedger(client);
    for (const { name, sql } of migrations) {
        const decision = decideMigration(checksum(sql), ledger.get(name));
        if (decision === 'skip') continue;
        if (decision === 'reject') {
            throw new Error(
                `Migration ${name} was edited after it was applied (checksum mismatch). ` +
                `Historical migrations are immutable — add a NEW migration instead of changing this one.`,
            );
        }
        console.log(`  → ${name}`);
        await client.query(sql);
        await recordMigration(client, name, checksum(sql));
    }
}

export async function runBootstrap(pool: Pool): Promise<void> {
    const client = await pool.connect();
    try {
        await applyMigrations(client);
    } finally {
        client.release();
    }
}
