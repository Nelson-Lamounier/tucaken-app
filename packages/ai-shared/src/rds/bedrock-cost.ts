import type { Pool } from 'pg';

import { bookUsage, computeCostCents, type CostRecord } from '@tucaken/ai';
import { PgUsageRepository } from '@tucaken/db';

import type { AgentInvocationLog } from '../types.js';

export { computeCostCents, type CostRecord };

/**
 * Book one model call into the usage ledger (`bookUsage` in `@tucaken/ai`,
 * SQL in `@tucaken/db` `PgUsageRepository`).
 *
 * @deprecated transitional — removed when the pipelines take an `IUsageSink`
 * (Phase 3) and the jobs are repointed (Phase 4).
 */
export async function recordBedrockCost(pool: Pool, record: CostRecord): Promise<void> {
  await bookUsage(new PgUsageRepository(pool), record);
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
