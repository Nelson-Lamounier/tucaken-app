/**
 * @format
 * Runs against the local stack: `just stack-up && just db-it`.
 *
 * Pins the RLS contract every per-user repository relies on: inside
 * withUserRls the session is demoted to tucaken_app with app.current_user_id
 * set, and both are transaction-scoped (SET LOCAL), so the pooled connection
 * goes back clean.
 */
import { afterAll, describe, expect, it } from '@jest/globals';
import { randomUUID } from 'node:crypto';

import { withUserRls } from './with-user-rls';
import { testPool } from './test-pool';

type Session = { user_id: string | null; role: string };

const SESSION_SQL =
    `SELECT current_setting('app.current_user_id', true) AS user_id, current_user AS role`;

describe('withUserRls (integration)', () => {
    // max 2, but every borrow below is released before the next, so a single
    // physical connection is reused — which is what proves nothing leaks.
    const pool = testPool();

    afterAll(async () => {
        await pool.end();
    });

    it('demotes to tucaken_app and sets app.current_user_id inside the call', async () => {
        const userId = randomUUID();

        const inside = await withUserRls(pool, userId, async (client) => {
            const { rows } = await client.query<Session>(SESSION_SQL);
            return rows[0];
        });

        expect(inside).toEqual({ user_id: userId, role: 'tucaken_app' });
    });

    it('leaves the pooled connection clean after commit', async () => {
        await withUserRls(pool, randomUUID(), async () => undefined);

        const { rows } = await pool.query<Session>(SESSION_SQL);

        expect(rows[0].role).toBe('postgres');
        expect(rows[0].user_id ?? '').toBe('');
    });

    it('rolls back and leaves the connection clean when fn throws', async () => {
        await expect(
            withUserRls(pool, randomUUID(), async () => {
                throw new Error('boom');
            }),
        ).rejects.toThrow('boom');

        const { rows } = await pool.query<Session>(SESSION_SQL);

        expect(rows[0].role).toBe('postgres');
        expect(rows[0].user_id ?? '').toBe('');
    });
});
