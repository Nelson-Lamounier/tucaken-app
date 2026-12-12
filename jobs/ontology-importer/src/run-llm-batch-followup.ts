/**
 * @format
 * Composition root for the batch follow-up Job: env → pool → repositories →
 * controller, then bounded teardown.
 */
import { bootstrapK8sObservability, pushFinalMetrics } from '@tucaken/platform';
import { createBedrockBatchJobs } from '@tucaken/ai';
import {
    OntologyImportRunRepository, OntologyImportSourceRepository, OntologyWriteRepository,
    OntologyReviewQueueRepository, OntologySkippedImportRepository,
} from '@tucaken/db';

import { parseEnv } from './env.js';
import { createJobPool, withTimeout } from './composition.js';
import { BedrockBatchClassifier } from './ai/outputs/agents/BedrockBatchClassifier.js';
import { runBatchFollowup } from './controllers/batch-followup.controller.js';

const obs = bootstrapK8sObservability({ serviceName: 'ontology-importer-followup' });
const log = obs.logger;

const main = async (): Promise<void> => {
    const env = parseEnv();
    const pool = createJobPool(env.pg, 'ontology-importer-followup', 3);
    const classifier = new BedrockBatchClassifier(
        { region: env.bedrock.region, bucket: env.bedrock.bucket, prefix: env.bedrock.prefix, roleArn: env.bedrock.roleArn, modelId: env.bedrock.modelId },
        createBedrockBatchJobs(env.bedrock.region),
    );

    try {
        await runBatchFollowup({
            runs: new OntologyImportRunRepository(pool),
            ontology: new OntologyWriteRepository(pool),
            importSources: new OntologyImportSourceRepository(pool),
            skipped: new OntologySkippedImportRepository(pool),
            reviewQueue: new OntologyReviewQueueRepository(pool),
            classifier,
            log,
        });
    } finally {
        await withTimeout(pool.end(), 10_000, 'pg-pool', log);
        // Bounded key: constant "global" for this singleton job, never a per-run
        // timestamp. `followup_${Date.now()}` leaked 1,132 groups and OOMed the
        // gateway — the original root cause. See pushgateway.ts.
        await withTimeout(pushFinalMetrics(obs.registry, 'ontology-importer-followup', 'global'), 8_000, 'pushgateway', log);
        await withTimeout(obs.shutdown(), 10_000, 'otel-shutdown', log);
    }
};

main().then(() => process.exit(0)).catch((err) => { log.error({ err: String(err) }, 'failed'); process.exit(1); });
