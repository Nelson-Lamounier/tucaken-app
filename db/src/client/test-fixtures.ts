/**
 * @format
 * Integration-test fixtures for the local stack. Every per-user table cascades
 * from `users`, so deleting the throwaway user removes everything a test wrote.
 * Test-only: not exported from the package barrel.
 */
import { randomUUID } from 'node:crypto';
import type { Pool } from 'pg';

export type TestUser = {
    readonly id: string;
    readonly cleanup: () => Promise<void>;
};

export const createTestUser = async (pool: Pool): Promise<TestUser> => {
    const id = randomUUID();
    await pool.query(`INSERT INTO users (id, email) VALUES ($1, $2)`, [id, `it-${id}@example.test`]);
    return {
        id,
        cleanup: async () => {
            await pool.query(`DELETE FROM users WHERE id = $1`, [id]);
        },
    };
};

/** A 1024-dimension unit vector with 1 at `axis`, matching vector(1024). */
export const unitVector = (axis: number, dims = 1024): number[] =>
    Array.from({ length: dims }, (_, i) => (i === axis ? 1 : 0));
