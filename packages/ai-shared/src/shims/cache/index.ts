/**
 * @format
 * Cache hub for the ai-shared facade. The Redis caches (RedisExactCache,
 * RedisReadCache, shared client/config) live in @tucaken/platform;
 * PgSemanticCache keeps the embedding and fail-open policy here; its SQL
 * lives in @tucaken/db (PgSemanticCacheStore).
 */

export { PgSemanticCache } from './pg-semantic-cache.js';
export type { SemanticCacheConfig } from './pg-semantic-cache.js';
export {
    resolveRedisCacheConfig,
    createRedisCacheClient,
    RedisExactCache,
    RedisReadCache,
    projectCaseStudyKey,
    projectOwnerPublicListKey,
    type ISemanticCache,
    type SemanticCacheGetInput,
    type SemanticCacheGetResult,
    type SemanticCachePutInput,
    type SemanticCacheInvalidateInput,
    type CacheMetrics,
    type RedisCacheConfig,
    type RedisLike,
    type RedisExactCacheOptions,
} from '@tucaken/platform';
