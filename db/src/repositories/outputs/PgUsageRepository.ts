/**
 * @format
 * Postgres implementation of `IUsageSink` + `IUsageReader` (SQL moved
 * verbatim from ai-shared `rds/bedrock-cost.ts` and `rds/summary-cost.ts`). Pricing and the
 * budget-alert decision stay with the caller.
 */
import type { Pool } from 'pg';

import type { IUsageReader, IUsageSink, SummaryCostPass, UsageEntry, UserBudget } from '../../contracts/outputs/usage';

/** Fallbacks when a budget row is missing (match the column defaults). */
const DEFAULT_MONTHLY_LIMIT_CENTS = 500;
const DEFAULT_ALERT_THRESHOLD_PCT = 80;

export class PgUsageRepository implements IUsageSink, IUsageReader {
    constructor(private readonly pool: Pool) {}

    async record(e: UsageEntry): Promise<void> {
        // system_prompt_tokens is written as 0: Converse reports one input
        // figure, carried in user_message_tokens.
        await this.pool.query(
            `INSERT INTO prompt_invocations
               (pipeline, agent, model_id, system_prompt_hash, input_cost_cents, output_cost_cents,
               total_cost_cents, latency_ms, user_id, import_id, repo_name,
                application_id, project_id, sync_kind, trace_id,
                system_prompt_tokens, user_message_tokens, output_tokens, github_repo_id, prompt_id, prompt_version)
             VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9::uuid, $10, $11, $12::uuid, $13::uuid, $14, $15, 0, $16, $17, $18, $19, $20)`,
            [
                e.pipeline,           // $1  pipeline
                e.agent,              // $2  agent
                e.modelId,            // $3  model_id
                e.systemPromptHash,   // $4  system_prompt_hash
                e.inputCostCents,     // $5  input_cost_cents
                e.outputCostCents,    // $6  output_cost_cents
                e.totalCostCents,     // $7  total_cost_cents
                e.latencyMs,          // $8  latency_ms
                e.userId,             // $9  user_id
                e.importId,           // $10 import_id
                e.repoName,           // $11 repo_name
                e.applicationId,      // $12 application_id
                e.projectId,          // $13 project_id
                e.syncKind,           // $14 sync_kind
                e.traceId,            // $15 trace_id
                e.userMessageTokens,  // $16 user_message_tokens
                e.outputTokens,       // $17 output_tokens
                e.githubRepoId,       // $18 github_repo_id
                e.promptId,           // $19 prompt_id
                e.promptVersion,      // $20 prompt_version
            ],
        );
    }

    async monthToDateCents(userId: string): Promise<number> {
        const result = await this.pool.query<{ total: string }>(
            `SELECT COALESCE(SUM(total_cost_cents), 0) AS total
               FROM prompt_invocations
              WHERE user_id = $1::uuid
                AND invoked_at >= date_trunc('month', NOW())`,
            [userId],
        );
        return Number.parseFloat(result.rows[0]?.total ?? '0');
    }

    async getOrCreateBudget(userId: string): Promise<UserBudget> {
        await this.pool.query(
            `INSERT INTO user_token_budgets (user_id) VALUES ($1::uuid)
             ON CONFLICT (user_id) DO NOTHING`,
            [userId],
        );
        const result = await this.pool.query<{ monthly_limit_cents: number; alert_threshold_pct: number }>(
            `SELECT monthly_limit_cents, alert_threshold_pct FROM user_token_budgets WHERE user_id = $1::uuid`,
            [userId],
        );
        const row = result.rows[0];
        return {
            monthlyLimitCents: row?.monthly_limit_cents ?? DEFAULT_MONTHLY_LIMIT_CENTS,
            alertThresholdPct: row?.alert_threshold_pct ?? DEFAULT_ALERT_THRESHOLD_PCT,
        };
    }

    async listSummaryPasses(applicationId: string): Promise<SummaryCostPass[]> {
        const res = await this.pool.query<{
            agent: string; model_id: string; input_tokens: string;
            output_tokens: string; total_cost_cents: string; latency_ms: string;
        }>(
            `SELECT agent, model_id,
                    (system_prompt_tokens + user_message_tokens) AS input_tokens,
                    output_tokens, total_cost_cents, latency_ms
               FROM prompt_invocations
              WHERE application_id = $1::uuid
                AND agent LIKE 'strategist-summary%'
              ORDER BY invoked_at`,
            [applicationId],
        );
        return res.rows.map((r) => ({
            agent: r.agent,
            model: r.model_id,
            inputTokens: Number(r.input_tokens),
            outputTokens: Number(r.output_tokens),
            costCents: Number(r.total_cost_cents),
            latencyMs: Number(r.latency_ms),
        }));
    }
}
