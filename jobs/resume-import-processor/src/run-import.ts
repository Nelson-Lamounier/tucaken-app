/**
 * @format
 * Resume import K8s Job entrypoint — runs as a one-shot pod.
 *
 * This Job covers extraction only. Enrichment + embeddings were split into
 * the resume-enrichment Job (run-enrichment.ts), dispatched by admin-api
 * after the user confirms their reviewed career history.
 *
 * Pipeline:
 *   Step 1 — Fetch PDF/DOCX from S3
 *   Step 2 — Parse text (pdf-parse or mammoth)
 *   Step 3 — Bedrock structured extraction → ExtractedCareerData
 *   Step 4 — Persist career entries → mark import 'ready_for_review'
 *             (admin-api status polling returns success here; the pod exits)
 *
 * This file is the composition root: env, pool, repositories, observability.
 * The pipeline itself is `runImportResume` (controllers/import-resume.controller.ts).
 *
 * Exit codes:
 *   0 — extraction succeeded, status is ready_for_review
 *   1 — fatal error before any data was written
 */
import { S3Client, GetObjectCommand } from '@aws-sdk/client-s3';
import { Counter, Histogram } from 'prom-client';
import { bootstrapK8sObservability, pushFinalMetrics, PiiScrubber } from '@tucaken/platform';
import { seedZeroSeries as seedSubStepSeries } from './metrics.js';
import { trace, context, SpanStatusCode } from '@opentelemetry/api';
import { parseEnv } from './env.js';
import { buildJobDeps, createJobPool } from './composition.js';
import { runImportResume } from './controllers/import-resume.controller.js';

const piiScrubber = new PiiScrubber();

// One-shot K8s Job — bootstrap observability before any AWS / pg client
// loads so OTel auto-instrumentation picks them up. Metrics push to
// Pushgateway in `finally` because the pod dies before scrape.
const obs = bootstrapK8sObservability({ serviceName: 'resume-import-processor' });
const log = obs.logger;

const importsTotal = new Counter({
  name:       'resume_import_runs_total',
  help:       'Resume import Job runs by terminal outcome.',
  labelNames: ['outcome', 'error_code'] as const,
  registers:  [obs.registry],
});

const importDurationSeconds = new Histogram({
  name:       'resume_import_duration_seconds',
  help:       'End-to-end Job duration in seconds.',
  labelNames: ['outcome'] as const,
  buckets:    [1, 5, 15, 30, 60, 120, 300, 600],
  registers:  [obs.registry],
});

const stepDurationSeconds = new Histogram({
  name:       'resume_import_step_duration_seconds',
  help:       'Per-pipeline-step duration in seconds.',
  labelNames: ['step'] as const,
  buckets:    [0.1, 0.5, 1, 5, 15, 30, 60, 120],
  registers:  [obs.registry],
});

// Seed zero-valued series so Grafana panels render "0" instead of "No data"
// when Pushgateway is fresh (it has no on-disk persistence) or when no Job has
// pushed yet in the dashboard's [24h] window. inc(…, 0) / observe(…, 0)
// register the TimeSeries without changing the count.
for (const outcome of ['success', 'failed'] as const) {
  importsTotal.inc({ outcome, error_code: '' }, 0);
  importDurationSeconds.observe({ outcome }, 0);
}
for (const step of ['extract', 'parse', 'persist'] as const) {
  stepDurationSeconds.observe({ step }, 0);
}
// Seed the new sub-step series (textract, tavily, bedrock, embed, persist, …).
seedSubStepSeries();

const tracer = trace.getTracer('resume-import-processor');

async function fetchFileFromS3(
  s3: S3Client,
  bucket: string,
  key: string,
): Promise<Buffer> {
  const response = await s3.send(new GetObjectCommand({ Bucket: bucket, Key: key }));
  const stream = response.Body as NodeJS.ReadableStream;
  const chunks: Uint8Array[] = [];
  for await (const chunk of stream) {
    chunks.push(typeof chunk === 'string' ? Buffer.from(chunk) : chunk);
  }
  return Buffer.concat(chunks);
}

async function main(): Promise<void> {
  const env = parseEnv();
  const jobStart = process.hrtime.bigint();
  let outcome: string = 'failed';
  let errorCode = '';

  log.info({
    importId:    env.importId,
    userId:      env.userId,
    s3Key:       env.s3Key,
    contentType: env.contentType,
  }, 'starting');

  const pool = createJobPool(env.pg, 'resume-import-processor');
  const deps = buildJobDeps(pool, {
    // Baseline embeddings use the job's Bedrock region, as before.
    embedRegion:  process.env['AWS_REGION'] ?? process.env['BEDROCK_REGION'] ?? 'eu-west-1',
    tavilyApiKey: env.tavilyApiKey,
  });
  const s3 = new S3Client({ region: env.awsRegion });

  const rootSpan = tracer.startSpan('resume_import.pipeline', {
    attributes: {
      'user.id':   env.userId,
      'import.id': env.importId,
    },
  }, obs.parentContext);

  try {
    await context.with(trace.setSpan(obs.parentContext, rootSpan), async () => {
      await runImportResume({
        ...deps,
        fetchResume: () => fetchFileFromS3(s3, env.assetsBucketName, env.s3Key),
        stepTimer:   (step) => stepDurationSeconds.startTimer({ step }),
        log,
      }, {
        importId:         env.importId,
        userId:           env.userId,
        s3Key:            env.s3Key,
        contentType:      env.contentType,
        assetsBucketName: env.assetsBucketName,
        awsRegion:        env.awsRegion,
      });
      outcome = 'success';

      await pool.end();
    });

  } catch (err) {
    errorCode = 'PIPELINE_ERROR';
    rootSpan.recordException(err instanceof Error ? err : new Error(String(err)));
    rootSpan.setStatus({ code: SpanStatusCode.ERROR, message: String(err) });
    log.error({ err }, 'fatal error');
    await deps.imports.markFailed(
      env.importId,
      'PIPELINE_ERROR',
      JSON.stringify({ message: piiScrubber.scrub((err as Error).message).redacted }),
    ).catch(() => {}); // best-effort — don't mask the original error
    await pool.end().catch(() => {});
  } finally {
    rootSpan.end();
    const { traceId } = rootSpan.spanContext();

    // Record terminal counters BEFORE pushing — these are the ones that
    // matter for Prometheus alerting and dashboards.
    const duration = Number(process.hrtime.bigint() - jobStart) / 1e9;
    importsTotal.inc({ outcome, error_code: errorCode });
    importDurationSeconds.observe({ outcome }, duration);

    // Structured completion log — Loki filters on trace_id to join log stream with Tempo.
    log.info({
      event:      'resume_import.complete',
      status:     outcome === 'success' ? 'complete' : 'error',
      trace_id:   traceId,
      user_id:    env.userId,
      import_id:  env.importId,
      duration_s: duration,
    }, outcome === 'success' ? 'complete' : 'error');

    // Bounded key: userId ("last import per user"), never per-import importId (see pushgateway.ts).
    await pushFinalMetrics(obs.registry, 'resume-import-processor', env.userId);
    await obs.shutdown();
    process.exit(outcome === 'success' ? 0 : 1);
  }
}

main();
