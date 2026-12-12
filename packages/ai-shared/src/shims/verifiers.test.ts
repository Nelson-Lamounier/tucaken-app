/** @format */
import { beforeEach, describe, expect, it, jest } from '@jest/globals';
import type { Pool } from 'pg';

const sendMock = jest.fn<(cmd: unknown) => Promise<unknown>>();
jest.mock('@aws-sdk/client-bedrock-runtime', () => ({
    BedrockRuntimeClient: jest.fn(() => ({ send: sendMock })),
    ConverseCommand: jest.fn((input) => ({ input })),
}));

import { BedrockGroundingVerifier, BedrockProseLinter } from './verifiers.js';

// The Pool-taking shims end to end: a `{ pool, userId }` context reaches the
// usage ledger as a PgUsageRepository INSERT into prompt_invocations.
const fakePool = () => {
    const query = jest.fn(async (sql: string, _params?: unknown[]) => {
        if (/SUM\(total_cost_cents\)/.test(sql)) return { rows: [{ total: '0' }] };
        if (/SELECT monthly_limit_cents/.test(sql)) return { rows: [{ monthly_limit_cents: 500, alert_threshold_pct: 80 }] };
        return { rows: [] };
    });
    return { pool: { query } as unknown as Pool, query };
};

const inserts = (query: ReturnType<typeof fakePool>['query']) =>
    query.mock.calls.filter(([sql]) => String(sql).includes('INSERT INTO prompt_invocations'));

describe('verifier shims', () => {
    beforeEach(() => {
        sendMock.mockReset();
    });

    it('books grounding spend from a per-call { pool } context', async () => {
        sendMock.mockResolvedValueOnce({
            output: { message: { content: [{ text: 'GROUNDED\nReason: ok' }] } },
            usage: { inputTokens: 320, outputTokens: 12 },
        });
        const { pool, query } = fakePool();

        await new BedrockGroundingVerifier({ mode: 'flag' })
            .verify({ query: 'q', contextChunks: ['ctx'], answer: 'a' }, { pool, userId: '00000000-0000-0000-0000-000000000009' });

        expect(inserts(query)).toHaveLength(1);
        expect(inserts(query)[0]?.[1]).toEqual(expect.arrayContaining(['grounding-verify', 'grounding-verifier']));
    });

    it('books prose-lint spend from a per-call { pool } context', async () => {
        sendMock.mockResolvedValueOnce({
            output: { message: { content: [{ toolUse: { name: 'emit_prose_quality', input: {} } }] } },
            usage: { inputTokens: 800, outputTokens: 40 },
        });
        const { pool, query } = fakePool();

        await new BedrockProseLinter({ mode: 'flag' }).lint(
            { sections: [{ location: 'x', register: 'advice', text: 'text' }], stage: 'phone_screen' },
            { pool, userId: '00000000-0000-0000-0000-000000000009' },
        );

        expect(inserts(query)).toHaveLength(1);
        expect(inserts(query)[0]?.[1]).toEqual(expect.arrayContaining(['prose-lint']));
    });
});
