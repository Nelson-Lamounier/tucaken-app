/**
 * @format
 * Usage pricing: the per-model cents-per-1K table, `computeCostCents`, and
 * `toUsageEntry`, which prices a `CostRecord` into a ledger `UsageEntry`.
 * Moved unchanged from ai-shared `rds/bedrock-cost.ts`; this table is kept
 * separate from `MODEL_PRICING` in `metrics.ts` on purpose (the owner merges
 * them when porting off Bedrock).
 */
import type { UsageEntry } from '@tucaken/db/contracts';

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

export const computeCostCents = (
  modelId: string,
  inputTokens: number,
  outputTokens: number,
): {
  inputCostCents:  number;
  outputCostCents: number;
  totalCostCents:  number;
} => {
  const p = PRICING[modelId] ?? DEFAULT_PRICING;
  const inputCostCents  = Math.round((inputTokens  / 1000) * p.inputCentsPerK  * 1_000_000) / 1_000_000;
  const outputCostCents = Math.round((outputTokens / 1000) * p.outputCentsPerK * 1_000_000) / 1_000_000;
  return {
    inputCostCents,
    outputCostCents,
    totalCostCents: inputCostCents + outputCostCents,
  };
};

const orNull = <T>(value: T | undefined): T | null => value ?? null;

/** Price a cost record and resolve the sentinel defaults into a ledger entry. */
export const toUsageEntry = (record: CostRecord): UsageEntry => {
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
