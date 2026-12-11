import type { Pool } from 'pg';

import { PgUsageRepository } from '@tucaken/db';
import type { UsageEntry } from '@tucaken/db/contracts';

import type { AgentInvocationLog } from '../types.js';

// Pricing in USD cents per 1K tokens (eu-west-1, May 2026).
// NOTE: EU cross-region inference surcharge is not in AWS Pricing API; these
// are US base rates used as a conservative floor. Revisit when AWS/Anthropic
// publish EU-specific rates.
const PRICING: Record<string, { inputCentsPerK: number; outputCentsPerK: number }> = {
  'eu.anthropic.claude-haiku-4-5-20251001-v1:0': {
    inputCentsPerK:  0.080,   // $0.80/1M = $0.00080/1K = 0.080 cents/1K
    outputCentsPerK: 0.400,
  },
  // Bare (non-EU-profile) id — BedrockChunkEnricher's DEFAULT_MODEL_ID when
  // ENRICHMENT_MODEL_ID is unset. Same rates; without this it would fall back
  // to DEFAULT_PRICING (Sonnet) and over-bill Haiku ~3.75x.
  'anthropic.claude-haiku-4-5-20251001-v1:0': {
    inputCentsPerK:  0.08,
    outputCentsPerK: 0.4,
  },
  // Bare Sonnet id — the ModelId CloudWatch actually reports for Converse
  // calls (e.g. self-healing, chatbots, case-study, article-pipeline) is
  // `eu.anthropic.claude-sonnet-4-6` without a dated version suffix (the
  // versioned form is not a valid eu inference-profile id). Same rates;
  // mapping it explicitly avoids relying on DEFAULT_PRICING coincidentally
  // being Sonnet rates.
  'eu.anthropic.claude-sonnet-4-6': {
    inputCentsPerK:  0.300,
    outputCentsPerK: 1.500,
  },
  'amazon.titan-embed-text-v2:0': {
    inputCentsPerK:  0.0026004,  // $0.026004/1M confirmed eu-west-1
    outputCentsPerK: 0,
  },
};

const DEFAULT_PRICING = { inputCentsPerK: 0.300, outputCentsPerK: 1.500 };

export interface CostRecord {
  userId:       string;
  modelId:      string;
  pipeline:     'resume-import' | 'repo-sync' | 'profile-extraction' | 'retrieval-probe' | 'profile-synthesis' | 'profile-direction' | 'profile-reconciliation' | 'profile-diagnostic' | 'chatbot-public' | 'chatbot-authenticated' | 'job-strategist' | 'article-pipeline' | 'project-clustering' | 'project-case-study' | 'grounding-verify' | 'prose-lint';
  inputTokens:  number;
  outputTokens: number;
  importId?:    string;
  repoName?:    string;
  // Granular attribution (migration 082). Populated only where the id is in
  // scope at the call site: applicationId by the job-strategist pipeline,
  // projectId by the project-case-study pipeline, and syncKind by repo-sync
  // rows ('initial' | 'full_reindex' | 'incremental'). NULL otherwise.
  applicationId?: string;
  projectId?:     string;
  syncKind?:      string;
  // Converse agents (via recordInvocationToRds) supply their real agent name,
  // system-prompt hash, and measured latency. Raw InvokeModel callers
  // (embeddings, chunk enrichment) omit them and fall back to the
  // __direct_invoke__ sentinel / 0 below.
  agent?:            string;
  systemPromptHash?: string;
  latencyMs?:        number;
  traceId?:          string;
  // Immutable GitHub numeric repo id. Populated by chunk-enrich cost rows so
  // spend can be attributed to a specific repo in the prompt_invocations table.
  // NULL for all other pipelines that have no repo in scope.
  githubRepoId?: number | null;
  // Prompt-content identity (markdown frontmatter via the #402 loader) —
  // answers "which prompt version produced this output" in the ledger.
  promptId?:      string;
  promptVersion?: string;
}

export function computeCostCents(
  modelId: string,
  inputTokens: number,
  outputTokens: number,
): {
  inputCostCents:  number;
  outputCostCents: number;
  totalCostCents:  number;
} {
  const p = PRICING[modelId] ?? DEFAULT_PRICING;
  const inputCostCents  = Math.round((inputTokens  / 1000) * p.inputCentsPerK  * 1_000_000) / 1_000_000;
  const outputCostCents = Math.round((outputTokens / 1000) * p.outputCentsPerK * 1_000_000) / 1_000_000;
  return {
    inputCostCents,
    outputCostCents,
    totalCostCents: inputCostCents + outputCostCents,
  };
}

function orNull<T>(value: T | undefined): T | null {
  return value ?? null;
}

/** Price a cost record and resolve the sentinel defaults into a ledger entry. */
const toUsageEntry = (record: CostRecord): UsageEntry => {
  const { inputCostCents, outputCostCents, totalCostCents } = computeCostCents(
    record.modelId, record.inputTokens, record.outputTokens,
  );
  // agent / system_prompt_hash are NOT NULL. Converse agents pass their real
  // values; raw InvokeModel callers (embeddings, enrichment) fall back to the
  // __direct_invoke__ sentinel.
  return {
    pipeline:          record.pipeline,
    agent:             record.agent ?? '__direct_invoke__',
    modelId:           record.modelId,
    systemPromptHash:  record.systemPromptHash ?? '__direct_invoke__',
    inputCostCents,
    outputCostCents,
    totalCostCents,
    latencyMs:         record.latencyMs ?? 0,
    userId:            record.userId,
    importId:          orNull(record.importId),
    repoName:          orNull(record.repoName),
    applicationId:     orNull(record.applicationId),
    projectId:         orNull(record.projectId),
    syncKind:          orNull(record.syncKind),
    traceId:           orNull(record.traceId),
    userMessageTokens: record.inputTokens,
    outputTokens:      record.outputTokens,
    githubRepoId:      record.githubRepoId ?? null,
    promptId:          orNull(record.promptId),
    promptVersion:     orNull(record.promptVersion),
  };
};

/**
 * Book one model call into the usage ledger, then warn when the user's
 * month-to-date spend crosses the alert threshold or the limit. The SQL lives
 * in `@tucaken/db` `PgUsageRepository`.
 *
 * @deprecated transitional — removed when the pipelines take an `IUsageSink`
 * (Phase 3) and the jobs are repointed (Phase 4).
 */
export async function recordBedrockCost(pool: Pool, record: CostRecord): Promise<void> {
  const usage = new PgUsageRepository(pool);
  await usage.record(toUsageEntry(record));

  const spend  = await usage.monthToDateCents(record.userId);
  const budget = await usage.getOrCreateBudget(record.userId);
  const threshold = budget.monthlyLimitCents * (budget.alertThresholdPct / 100);

  if (spend >= budget.monthlyLimitCents) {
    console.warn('[bedrock-cost] user exceeded monthly budget', {
      userId:     record.userId,
      spendCents: spend,
      limitCents: budget.monthlyLimitCents,
    });
    // NOTE(production): throw BudgetExceededError here to reject job start
    // when spend >= monthlyLimitCents (pre-flight check, not post-call).
  } else if (spend >= threshold) {
    console.warn('[bedrock-cost] user approaching monthly budget', {
      userId:     record.userId,
      spendCents: spend,
      limitCents: budget.monthlyLimitCents,
      pct: Math.round((spend / budget.monthlyLimitCents) * 100),
    });
  }
}

/**
 * Adapt the shared agent runner's {@link AgentInvocationLog} to a
 * `recordBedrockCost` call. Returns a callback suitable for
 * `BasePipelineContext.onInvocationComplete`, so every Converse agent in a
 * pipeline books its spend into `prompt_invocations` — pricing is recomputed
 * from the model id (single source of truth) rather than trusting the runner's
 * coarse 60/40 cost split.
 *
 * Skips records with no userId: prompt_invocations.user_id is a NOT NULL uuid,
 * and an unattributed agent call should be surfaced via CloudWatch/CE, not a
 * fabricated user.
 */
export function recordInvocationToRds(
  pool: Pool,
  pipeline: CostRecord['pipeline'],
  context?: { applicationId?: string; projectId?: string; syncKind?: string; traceId?: string },
): (log: AgentInvocationLog) => Promise<void> {
  return async (log) => {
    if (!log.userId) {
      console.warn('[bedrock-cost] skipping invocation record — no userId', {
        pipeline, agent: log.agent, modelId: log.modelId,
      });
      return;
    }
    await recordBedrockCost(pool, {
      userId:       log.userId,
      modelId:      log.modelId,
      pipeline,
      agent:            log.agent,
      systemPromptHash: log.systemPromptHash,
      latencyMs:        log.latencyMs,
      promptId:         log.promptId,
      promptVersion:    log.promptVersion,
      applicationId:    context?.applicationId,
      projectId:        context?.projectId,
      syncKind:         context?.syncKind,
      traceId:          log.traceId ?? context?.traceId,
      // Converse reports a single input figure; the runner stores it under
      // systemPromptTokens with userMessageTokens = 0.
      inputTokens:  log.systemPromptTokens + log.userMessageTokens,
      outputTokens: log.outputTokens,
    });
  };
}
