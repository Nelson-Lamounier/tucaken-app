/**
 * @format
 * The model-usage ledger (`prompt_invocations`) and per-user budgets
 * (`user_token_budgets`). Pricing is computed by the caller: an entry
 * arrives with its costs already in cents. The ledger drives the monthly
 * spend cap, so `monthToDateCents` must equal SUM(total_cost_cents) for the
 * user since the start of the current calendar month.
 */

export interface UsageEntry {
    readonly pipeline: string;
    /** Converse agent name, or a sentinel for raw InvokeModel callers. */
    readonly agent: string;
    readonly modelId: string;
    readonly systemPromptHash: string;
    readonly inputCostCents: number;
    readonly outputCostCents: number;
    readonly totalCostCents: number;
    readonly latencyMs: number;
    readonly userId: string;
    readonly importId: string | null;
    readonly repoName: string | null;
    readonly applicationId: string | null;
    readonly projectId: string | null;
    readonly syncKind: string | null;
    readonly traceId: string | null;
    readonly userMessageTokens: number;
    readonly outputTokens: number;
    readonly githubRepoId: number | null;
    readonly promptId: string | null;
    readonly promptVersion: string | null;
}

export interface UserBudget {
    readonly monthlyLimitCents: number;
    readonly alertThresholdPct: number;
}

export interface IUsageSink {
    record(entry: UsageEntry): Promise<void>;
}

/** One model call booked against a job application, in call order. */
export interface SummaryCostPass {
    readonly agent: string;
    readonly model: string;
    readonly inputTokens: number;
    readonly outputTokens: number;
    readonly costCents: number;
    readonly latencyMs: number;
}

export interface IUsageReader {
    /** Spend since the start of the current calendar month; 0 when none. */
    monthToDateCents(userId: string): Promise<number>;
    /** The user's budget, creating the default row on first use. */
    getOrCreateBudget(userId: string): Promise<UserBudget>;
    /** The `strategist-summary*` calls for one application, oldest first. */
    listSummaryPasses(applicationId: string): Promise<SummaryCostPass[]>;
}
