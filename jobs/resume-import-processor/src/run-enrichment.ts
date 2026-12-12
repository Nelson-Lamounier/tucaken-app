/**
 * @format
 * Resume enrichment K8s Job entrypoint — runs as a one-shot pod.
 *
 * Dispatched by admin-api ONLY after the user reviews and confirms their
 * extracted career history (resume_imports.status = 'confirmed'). Running
 * after confirmation means enrichment + embeddings are built from corrected
 * data, not the raw extraction the user is about to edit.
 *
 * Pipeline:
 *   Step 1 — Load confirmed experience entries for the import
 *   Step 2 — Per entry: free-tier gate → Tavily → Bedrock → Titan embed
 *            (shared enrichAndEmbedRole — identical logic the import Job
 *             used to run inline)
 *   Step 3 — Mark import 'completed'
 *
 * Exit codes:
 *   0 — completed (enrichment ran; per-role failures are non-fatal)
 *   1 — fatal error before completion (status set to 'failed')
 *
 * Partial failure (enrichment fails for one role) does not fail the Job —
 * the entry is marked enrichment_status='failed' and the rest continue.
 *
 * This file is the composition root: env, pool, repositories, observability.
 * The use case itself is `runEnrichImport` (controllers/enrich-import.controller.ts).
 */
import { Counter, Histogram } from 'prom-client';
import { bootstrapK8sObservability, pushFinalMetrics, PiiScrubber } from '@tucaken/platform';
import { seedZeroSeries as seedSubStepSeries } from './metrics.js';
import { trace, context, SpanStatusCode } from '@opentelemetry/api';
import { parseEnrichmentEnv } from './env.js';
import { buildJobDeps, createJobPool } from './composition.js';
import { runEnrichImport } from './controllers/enrich-import.controller.js';

const piiScrubber = new PiiScrubber();

const obs = bootstrapK8sObservability({ serviceName: 'resume-enrichment-processor' });
const log = obs.logger;

const enrichmentRunsTotal = new Counter({
  name:       'resume_enrichment_runs_total',
  help:       'Resume enrichment Job runs by terminal outcome.',
  labelNames: ['outcome', 'error_code'] as const,
  registers:  [obs.registry],
});

const enrichmentDurationSeconds = new Histogram({
  name:       'resume_enrichment_duration_seconds',
  help:       'End-to-end enrichment Job duration in seconds.',
  labelNames: ['outcome'] as const,
  buckets:    [1, 5, 15, 30, 60, 120, 300, 600],
  registers:  [obs.registry],
});

const enrichmentEntriesTotal = new Counter({
  name:       'resume_import_enrichment_entries_total',
  help:       'Career entries processed by enrichment outcome.',
  labelNames: ['outcome'] as const,
  registers:  [obs.registry],
});

for (const outcome of ['success', 'failed'] as const) {
  enrichmentRunsTotal.inc({ outcome, error_code: '' }, 0);
  enrichmentDurationSeconds.observe({ outcome }, 0);
}
for (const outcome of ['success', 'skipped', 'failed'] as const) {
  enrichmentEntriesTotal.inc({ outcome }, 0);
}
seedSubStepSeries();

const tracer = trace.getTracer('resume-import-processor');

async function main(): Promise<void> {
  const env = parseEnrichmentEnv();
  const jobStart = process.hrtime.bigint();
  let outcome = 'failed';
  let errorCode = '';

  log.info({ importId: env.importId, userId: env.userId }, 'starting enrichment');

  const pool = createJobPool(env.pg, 'resume-enrichment-processor');
  const deps = buildJobDeps(pool, { embedRegion: env.awsRegion, tavilyApiKey: env.tavilyApiKey });

  if (!env.tavilyApiKey) {
    log.info({}, 'TAVILY_API_KEY absent — roles will be embedded without enrichment');
  }

  const rootSpan = tracer.startSpan('resume_enrichment.pipeline', {
    attributes: { 'user.id': env.userId, 'import.id': env.importId },
  }, obs.parentContext);

  try {
    await context.with(trace.setSpan(obs.parentContext, rootSpan), async () => {
      await runEnrichImport({
        ...deps,
        log,
        onRoleOutcome: (roleOutcome) => enrichmentEntriesTotal.inc({ outcome: roleOutcome }),
      }, {
        importId:  env.importId,
        userId:    env.userId,
        awsRegion: env.awsRegion,
      }, rootSpan);
      outcome = 'success';
      await pool.end();
    });
  } catch (err) {
    errorCode = 'ENRICHMENT_ERROR';
    rootSpan.recordException(err instanceof Error ? err : new Error(String(err)));
    rootSpan.setStatus({ code: SpanStatusCode.ERROR, message: String(err) });
    log.error({ err }, 'fatal error');
    await deps.imports
      .markFailed(
        env.importId,
        'ENRICHMENT_ERROR',
        JSON.stringify({ message: piiScrubber.scrub((err as Error).message).redacted }),
      )
      .catch(() => {});
    await pool.end().catch(() => {});
  } finally {
    rootSpan.end();
    const { traceId } = rootSpan.spanContext();
    const duration = Number(process.hrtime.bigint() - jobStart) / 1e9;
    enrichmentRunsTotal.inc({ outcome, error_code: errorCode });
    enrichmentDurationSeconds.observe({ outcome }, duration);
    log.info({
      event:      'resume_enrichment.complete',
      status:     outcome === 'success' ? 'complete' : 'error',
      trace_id:   traceId,
      user_id:    env.userId,
      import_id:  env.importId,
      duration_s: duration,
    }, outcome === 'success' ? 'complete' : 'error');
    // Bounded key: userId, never per-import importId — enrichment variant (see pushgateway.ts).
    await pushFinalMetrics(obs.registry, 'resume-enrichment-processor', env.userId);
    await obs.shutdown();
    process.exit(outcome === 'success' ? 0 : 1);
  }
}

main();
