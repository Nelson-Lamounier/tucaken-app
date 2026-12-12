/**
 * @format
 * Composition root for the ontology import Job (Dockerfile CMD): env → pool →
 * repositories → controller, then bounded teardown.
 */
import { bootstrapK8sObservability, pushFinalMetrics } from '@tucaken/platform';
import { createBedrockBatchJobs } from '@tucaken/ai';
import {
    OntologyImportRunRepository, OntologyImportSourceRepository, OntologyWriteRepository,
    OntologyReviewQueueRepository,
} from '@tucaken/db';

import { parseEnv } from './env.js';
import { createJobPool, withTimeout } from './composition.js';
import { ALL_SOURCES } from './sources/index.js';
import { Categorizer } from './categorization/Categorizer.js';
import { OntologyImporter } from './importer/OntologyImporter.js';
import { BedrockBatchClassifier } from './ai/outputs/agents/BedrockBatchClassifier.js';
import { runOntologyImport } from './controllers/import-ontology.controller.js';
import { buildMetrics } from './metrics.js';

const obs = bootstrapK8sObservability({ serviceName: 'ontology-importer' });
const log = obs.logger;
const metrics = buildMetrics(obs.registry);

const main = async (): Promise<void> => {
    const env = parseEnv();
    const pool = createJobPool(env.pg, 'ontology-importer', 3);
    const ontology = new OntologyWriteRepository(pool);
    const importSources = new OntologyImportSourceRepository(pool);
    const classifier = new BedrockBatchClassifier(
        { region: env.bedrock.region, bucket: env.bedrock.bucket, prefix: env.bedrock.prefix, roleArn: env.bedrock.roleArn, modelId: env.bedrock.modelId },
        createBedrockBatchJobs(env.bedrock.region),
    );

    try {
        await runOntologyImport(
            {
                runs: new OntologyImportRunRepository(pool),
                importSources,
                reviewQueue: new OntologyReviewQueueRepository(pool),
                importer: new OntologyImporter(new Categorizer(), ontology, importSources),
                classifier,
                metrics,
                log,
            },
            {
                sources: ALL_SOURCES(),
                enabled: env.sources,
                triggeredBy: env.triggeredBy,
                deactivationThreshold: env.deactivationThreshold,
                minBatchRecords: env.bedrock.minRecords,
            },
        );
    } finally {
        await withTimeout(pool.end(), 10_000, 'pg-pool', log);
        // Bounded key: constant "global", never a per-run timestamp (see pushgateway.ts).
        await withTimeout(pushFinalMetrics(obs.registry, 'ontology-importer', 'global'), 8_000, 'pushgateway', log);
        await withTimeout(obs.shutdown(), 10_000, 'otel-shutdown', log);
    }
};

main().then(() => process.exit(0)).catch((err) => { log.error({ err: String(err) }, 'failed'); process.exit(1); });
