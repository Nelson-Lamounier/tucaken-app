/** @format */
import { describe, it, expect, jest } from '@jest/globals';
import type { Pool } from 'pg';

import { loadRepoRoleSignals } from './pool.js';

describe('loadRepoRoleSignals', () => {
    it('keys the signals map by repository id', async () => {
        const query = jest.fn(async () => ({ rows: [
            { repository_id: 'kb', primary_language: 'TypeScript', topics: [], tech_stack: [],
              archetype_signals: { has_helm_chart: true }, evidence_topology: {}, file_class_counts: { source: 1 } },
        ] }));
        const pool = { query } as unknown as Pool;
        const map = await loadRepoRoleSignals(pool, 'user-1');
        expect(map.has('kb')).toBe(true);
        expect(map.get('kb')!.archetype.has_helm_chart).toBe(true);
        expect((query.mock.calls[0] as unknown[])[1]).toEqual(['user-1']);
    });
});
