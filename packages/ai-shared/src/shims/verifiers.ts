/** @format */
import type { Pool } from 'pg';

import {
    BedrockGroundingVerifier as AiBedrockGroundingVerifier,
    BedrockProseLinter as AiBedrockProseLinter,
    type BedrockGroundingVerifierConfig as AiBedrockGroundingVerifierConfig,
    type GroundingCostContext as AiGroundingCostContext,
    type GroundingInput,
    type GroundingResult,
    type ProseLinterCostContext as AiProseLinterCostContext,
    type ProseQualityInput,
    type ProseQualityResult,
} from '@tucaken/ai';

import { withUsageLedger } from './usage-ledger.js';

/** The pre-@tucaken/ai cost contexts: a pool instead of a usage ledger. */
export type GroundingCostContext = Omit<AiGroundingCostContext, 'usage'> & { pool: Pool };
export type ProseLinterCostContext = Omit<AiProseLinterCostContext, 'usage'> & { pool: Pool };

export type BedrockGroundingVerifierConfig = Omit<AiBedrockGroundingVerifierConfig, 'costContext'> & {
    readonly costContext?: GroundingCostContext | AiGroundingCostContext;
};

const groundingCtx = (
    ctx?: GroundingCostContext | AiGroundingCostContext,
): AiGroundingCostContext | undefined => {
    if (!ctx) return undefined;
    return 'pool' in ctx ? withUsageLedger(ctx) : ctx;
};

const proseCtx = (
    ctx?: ProseLinterCostContext | AiProseLinterCostContext,
): AiProseLinterCostContext | undefined => {
    if (!ctx) return undefined;
    return 'pool' in ctx ? withUsageLedger(ctx) : ctx;
};

/**
 * @deprecated transitional — removed when the jobs are repointed (Phase 4):
 * pass `{ usage: new PgUsageRepository(pool), … }` to the `@tucaken/ai` class.
 */
export class BedrockGroundingVerifier extends AiBedrockGroundingVerifier {
    constructor(config: BedrockGroundingVerifierConfig) {
        super({ ...config, costContext: groundingCtx(config.costContext) });
    }

    override verify(input: GroundingInput, costCtx?: GroundingCostContext | AiGroundingCostContext): Promise<GroundingResult> {
        return super.verify(input, groundingCtx(costCtx));
    }
}

/**
 * @deprecated transitional — removed when the jobs are repointed (Phase 4):
 * pass `{ usage: new PgUsageRepository(pool), … }` to the `@tucaken/ai` class.
 */
export class BedrockProseLinter extends AiBedrockProseLinter {
    override lint(input: ProseQualityInput, costCtx?: ProseLinterCostContext | AiProseLinterCostContext): Promise<ProseQualityResult> {
        return super.lint(input, proseCtx(costCtx));
    }
}
