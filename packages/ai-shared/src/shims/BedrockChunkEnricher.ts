/** @format */
import type { Pool } from 'pg';

import {
    BedrockChunkEnricher as AiBedrockChunkEnricher,
    type ChunkEnricherCostContext as AiChunkEnricherCostContext,
} from '@tucaken/ai';
import type { IOntologyGapRecorder } from '@tucaken/db/contracts';

import { withUsageLedger } from './usage-ledger.js';

/** The pre-@tucaken/ai cost context: a pool instead of a usage ledger. */
export type ChunkEnricherCostContext = Omit<AiChunkEnricherCostContext, 'usage'> & { pool: Pool };

const toAiContext = (
    costCtx?: ChunkEnricherCostContext | AiChunkEnricherCostContext,
): AiChunkEnricherCostContext | undefined => {
    if (!costCtx) return undefined;
    return 'pool' in costCtx ? withUsageLedger(costCtx) : costCtx;
};

/**
 * @deprecated transitional — removed when ingestion is repointed (Phase 4):
 * pass `{ usage: new PgUsageRepository(pool), … }` to the `@tucaken/ai` class.
 */
export class BedrockChunkEnricher extends AiBedrockChunkEnricher {
    static override fromEnvironment(
        costCtx?: ChunkEnricherCostContext | AiChunkEnricherCostContext,
        aliasToCanonical?: ReadonlyMap<string, string>,
        resolveSkill?: (phrase: string) => Promise<string | null>,
        recorder?: IOntologyGapRecorder,
    ): AiBedrockChunkEnricher {
        return AiBedrockChunkEnricher.fromEnvironment(toAiContext(costCtx), aliasToCanonical, resolveSkill, recorder);
    }
}
