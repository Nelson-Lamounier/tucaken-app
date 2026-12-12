/**
 * @format
 * db-migrate entrypoint: applies the role DDL and every pending migration
 * (see ./bootstrap.ts), then exits 0 on success or 1 on error, so a job
 * runner's retry policy handles failures.
 *
 * Connection settings: PGHOST, PGPORT, PGDATABASE, PGUSER, PGPASSWORD, and
 * PGSSL=disable for a server without TLS (the local stack).
 */
import { createPool, runBootstrap } from './bootstrap';

async function main(): Promise<void> {
    console.log('db-migrate starting...');
    const pool = createPool();
    try {
        await runBootstrap(pool);
        console.log('Bootstrap complete.');
    } finally {
        await pool.end();
    }
}

main().catch((err) => {
    console.error('Bootstrap failed:', err);
    process.exit(1);
});
