/**
 * @format
 * Composition root for the one-shot prose-safe tagging Job: tag every
 * NULL-prose_safe row in technology_aliases via Bedrock Converse (Haiku 4.5
 * inference profile). Idempotent: only untagged rows are read, so a re-run
 * labels the remaining gaps.
 */
import { bootstrapK8sObservability, pushFinalMetrics } from '@tucaken/platform';
import { createBedrockConverse } from '@tucaken/ai';
import { PgAliasProseSafeRepository } from '@tucaken/db';

import { parseEnv } from './env.js';
import { createJobPool, withTimeout } from './composition.js';
import { ProseSafeTagger, PROSE_SAFE_MODEL_DEFAULT } from './ai/outputs/agents/ProseSafeTagger.js';
import { runProseSafeTagging } from './controllers/tag-prose-safe.controller.js';

const obs = bootstrapK8sObservability({ serviceName: 'ontology-importer-prose-tagger' });
const log = obs.logger;

const CONCURRENCY = Number.parseInt(process.env['PROSE_TAG_CONCURRENCY'] ?? '8', 10);
const BATCH_SIZE  = Number.parseInt(process.env['PROSE_TAG_BATCH_SIZE']  ?? '500', 10);

const main = async (): Promise<void> => {
    const env = parseEnv();
    const pool = createJobPool(env.pg, 'ontology-importer-prose-tagger', CONCURRENCY + 2);
    const tagger = new ProseSafeTagger(
        { modelId: env.bedrock.modelId || PROSE_SAFE_MODEL_DEFAULT },
        createBedrockConverse(env.bedrock.region),
    );

    try {
        await runProseSafeTagging(
            { aliases: new PgAliasProseSafeRepository(pool), tagger, log },
            { concurrency: CONCURRENCY, batchSize: BATCH_SIZE },
        );
    } finally {
        await withTimeout(pool.end(), 10_000, 'pg-pool', log);
        // Bounded key: constant "global", never a per-run timestamp — prose-tagger variant (see pushgateway.ts).
        await withTimeout(pushFinalMetrics(obs.registry, 'ontology-importer-prose-tagger', 'global'), 8_000, 'pushgateway', log);
        await withTimeout(obs.shutdown(), 10_000, 'otel-shutdown', log);
    }
};

main().then(() => process.exit(0)).catch((err) => { log.error({ err: String(err) }, 'failed'); process.exit(1); });
