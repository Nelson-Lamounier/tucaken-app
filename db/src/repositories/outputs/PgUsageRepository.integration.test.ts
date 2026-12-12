/**
 * @format
 * Runs against the local stack: `just stack-up && just db-it`.
 * The usage ledger drives the monthly spend cap: month-to-date spend must
 * equal SUM(total_cost_cents) for the user this calendar month, excluding
 * other users and earlier months.
 */
import { afterAll, beforeAll, describe, expect, it } from '@jest/globals';

import { testPool } from '../../client/test-pool';
import { createTestUser, type TestUser } from '../../client/test-fixtures';
import type { UsageEntry } from '../../contracts/outputs/usage';
import { PgUsageRepository } from './PgUsageRepository';

describe('PgUsageRepository (integration)', () => {
    const pool = testPool();
    const repo = new PgUsageRepository(pool);
    let user: TestUser;
    let other: TestUser;

    const entry = (userId: string, totalCostCents: number): UsageEntry => ({
        pipeline: 'prose-lint',
        agent: '__direct_invoke__',
        modelId: 'eu.anthropic.claude-sonnet-4-6',
        systemPromptHash: '__direct_invoke__',
        inputCostCents: totalCostCents / 2,
        outputCostCents: totalCostCents / 2,
        totalCostCents,
        latencyMs: 0,
        userId,
        importId: null,
        repoName: 'it-owner/repo',
        applicationId: null,
        projectId: null,
        syncKind: null,
        traceId: 'trace-1',
        userMessageTokens: 1200,
        outputTokens: 300,
        githubRepoId: null,
        promptId: 'prompt-a',
        promptVersion: '3',
    });

    beforeAll(async () => {
        user = await createTestUser(pool);
        other = await createTestUser(pool);
    });

    afterAll(async () => {
        // prompt_invocations.user_id is ON DELETE SET NULL: delete the rows
        // explicitly so the ledger keeps no orphaned test spend.
        await pool.query(`DELETE FROM prompt_invocations WHERE user_id = ANY($1::uuid[])`, [[user.id, other.id]]);
        await user.cleanup();
        await other.cleanup();
        await pool.end();
    });

    it('records an entry with its attribution columns', async () => {
        await repo.record(entry(user.id, 1.5));

        const { rows } = await pool.query(
            `SELECT pipeline, model_id, total_cost_cents, system_prompt_tokens, user_message_tokens,
                    output_tokens, repo_name, trace_id, prompt_id, prompt_version
               FROM prompt_invocations WHERE user_id = $1`,
            [user.id],
        );
        expect(rows).toEqual([{
            pipeline: 'prose-lint', model_id: 'eu.anthropic.claude-sonnet-4-6', total_cost_cents: '1.5000',
            system_prompt_tokens: 0, user_message_tokens: 1200, output_tokens: 300,
            repo_name: 'it-owner/repo', trace_id: 'trace-1', prompt_id: 'prompt-a', prompt_version: '3',
        }]);
    });

    it('sums month-to-date spend for the user only, excluding earlier months', async () => {
        await repo.record(entry(user.id, 2.25));
        await repo.record(entry(other.id, 100));
        await pool.query(
            `INSERT INTO prompt_invocations (pipeline, agent, model_id, system_prompt_hash, total_cost_cents,
                                             latency_ms, user_id, invoked_at)
             VALUES ('prose-lint', 'a', 'm', 'h', 50, 0, $1, date_trunc('month', now()) - interval '1 day')`,
            [user.id],
        );

        const monthToDate = await repo.monthToDateCents(user.id);

        const { rows } = await pool.query<{ total: string }>(
            `SELECT sum(total_cost_cents) AS total FROM prompt_invocations
              WHERE user_id = $1 AND invoked_at >= date_trunc('month', now())`,
            [user.id],
        );
        expect(monthToDate).toBe(3.75);
        expect(monthToDate).toBe(Number.parseFloat(rows[0].total));
    });

    it('is 0 for a user with no spend', async () => {
        const fresh = await createTestUser(pool);
        try {
            expect(await repo.monthToDateCents(fresh.id)).toBe(0);
        } finally {
            await fresh.cleanup();
        }
    });

    it('creates the default budget once and returns the stored one after', async () => {
        expect(await repo.getOrCreateBudget(user.id)).toEqual({ monthlyLimitCents: 500, alertThresholdPct: 80 });
        await pool.query(`UPDATE user_token_budgets SET monthly_limit_cents = 900 WHERE user_id = $1`, [user.id]);

        expect(await repo.getOrCreateBudget(user.id)).toEqual({ monthlyLimitCents: 900, alertThresholdPct: 80 });
    });

    it('lists the strategist-summary calls for one application in call order', async () => {
        const { rows: [app] } = await pool.query<{ id: string }>(
            `INSERT INTO job_applications (user_id, company, role, job_description)
             VALUES ($1, 'Acme', 'Engineer', 'jd') RETURNING id`,
            [user.id],
        );
        const insert = (agent: string, cost: number, offsetSeconds: number) => pool.query(
            `INSERT INTO prompt_invocations (pipeline, agent, model_id, system_prompt_hash, total_cost_cents,
                                             latency_ms, user_id, application_id, system_prompt_tokens,
                                             user_message_tokens, output_tokens, invoked_at)
             VALUES ('job-strategist', $1, 'm', 'h', $2, 7000, $3, $4, 100, 15000, 250,
                     now() - make_interval(secs => $5))`,
            [agent, cost, user.id, app?.id, offsetSeconds],
        );
        await insert('strategist-summary-rewrite', 5.2, 10);
        await insert('strategist-summary', 5.0046, 20);
        await insert('strategist-research', 9, 30);

        expect(await repo.listSummaryPasses(app?.id ?? '')).toEqual([
            { agent: 'strategist-summary', model: 'm', inputTokens: 15100, outputTokens: 250, costCents: 5.0046, latencyMs: 7000 },
            { agent: 'strategist-summary-rewrite', model: 'm', inputTokens: 15100, outputTokens: 250, costCents: 5.2, latencyMs: 7000 },
        ]);
    });
});
