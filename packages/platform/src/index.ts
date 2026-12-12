/**
 * @format
 * Public API of @tucaken/platform — the dependency leaf shared by every
 * workspace: logging, metrics (EMF, Pushgateway), tracing/OTel bootstrap,
 * KMS envelope crypto, GitHub App helpers, PII/security sanitisers, SBOM
 * parsing, the MCP client and the Redis caches.
 *
 * Rule: no `pg`, and no imports from @tucaken/{db,ai,ai-shared}. Database
 * code goes to @tucaken/db, AI code to @tucaken/ai.
 */

// ─── Logging & metrics ───────────────────────────────────────────────────────
export { log, createLogger } from './logger.js';
export type { LogLevel, LogFunction } from './logger.js';
export { emitEmfMetric } from './emf.js';
export type { EmfMetricEntry } from './emf.js';

// ─── Observability (K8s/OTel bootstrap, Pushgateway, tracing) ────────────────
export { bootstrapK8sObservability, type ObservabilityHandle, type BootstrapOptions } from './observability/k8s.js';
export { pushFinalMetrics } from './observability/pushgateway.js';
export { jobLogger, type JobLogger } from './observability/logger.js';
export { activeTraceContext, withSpan, captureAwsClient } from './observability/lambda.js';
export { currentTraceContext, withWorkflowTrace, type WorkflowTrace } from './observability/workflow-trace.js';

// ─── Crypto, GitHub, MCP ─────────────────────────────────────────────────────
export { createKmsEnvelope, KmsEnvelopeError, IntegrityError } from './crypto/index.js';
export type { KmsEnvelope, EncryptedPayload } from './crypto/index.js';
export { signGitHubAppJwt, GitHubAppJwtError, verifyWebhookSignature } from './github/index.js';
export type { AppJwtOptions } from './github/index.js';
export { RepoNotFoundError, GitHubResponseShapeError } from './github-errors.js';
export { callMcpTool } from './mcp-client.js';

// ─── Security (PII detection, input/output sanitisers) ───────────────────────
export * from './security/index.js';

// ─── Redis caches ────────────────────────────────────────────────────────────
export type {
    ISemanticCache,
    SemanticCacheGetInput,
    SemanticCacheGetResult,
    SemanticCachePutInput,
    SemanticCacheInvalidateInput,
    CacheMetrics,
} from './cache/cache-types.js';
export { resolveRedisCacheConfig, createRedisCacheClient } from './cache/redis-client.js';
export type { RedisCacheConfig, RedisLike } from './cache/redis-client.js';
export { RedisExactCache } from './cache/redis-exact-cache.js';
export type { RedisExactCacheOptions } from './cache/redis-exact-cache.js';
export { RedisReadCache, projectCaseStudyKey, projectOwnerPublicListKey } from './cache/redis-read-cache.js';

// ─── SBOM (CycloneDX / purl) ─────────────────────────────────────────────────
export { toPurl } from './sbom/purl.js';
export type { PurlInput } from './sbom/purl.js';
export { buildCycloneDxBom, technologyEvidenceToComponents, preferSpecificPurls } from './sbom/cyclonedx.js';
export type { SbomComponent, CycloneDxBom, BomMeta, EvidenceComponentInput } from './sbom/cyclonedx.js';

// ─── Metrics registry hand-off (bootstrap → listeners) ───────────────────────
export { onMetricsRegistry, publishMetricsRegistry, type MetricsRegistryListener } from './observability/metrics-registry.js';
