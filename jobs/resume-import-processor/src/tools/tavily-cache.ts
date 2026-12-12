/**
 * @format
 * Postgres-backed cache layer for any WebSearchTool.
 *
 * Role-research queries repeat heavily across users and Tavily bills per
 * search, so non-empty result sets are memoised in the tavily_cache table
 * (migration 017) keyed on a normalised query + maxResults, with a 7-day TTL
 * enforced at read time.
 *
 * Only non-empty results are cached: an empty/failed search may be a transient
 * Tavily issue or an obscure-company miss that a later query-fallback resolves,
 * so caching "no results" would poison recovery.
 *
 * Decorator pattern — wraps an inner WebSearchTool and is itself a
 * WebSearchTool, so callers swap `new TavilySearchTool(key)` for
 * `new CachedSearchTool(new TavilySearchTool(key), store)` with no other change.
 * The SQL lives in `@tucaken/db` `PgSearchCacheStore`.
 */
import crypto from 'node:crypto';
import type { ISearchCacheStore } from '@tucaken/db/contracts';
import { PiiScrubber } from '@tucaken/platform';
import type { SearchResult, WebSearchTool } from './tavily.js';

const piiScrubber = new PiiScrubber();

const TTL_DAYS = 7;

/** Lowercase, collapse internal whitespace, trim. Keeps the cache key stable
 *  across cosmetic query differences ("  Senior  Engineer " vs "senior engineer"). */
export function normaliseQuery(query: string): string {
  return query.toLowerCase().replace(/\s+/g, ' ').trim();
}

function cacheKey(query: string, maxResults: number): string {
  return crypto
    .createHash('sha256')
    .update(`${normaliseQuery(query)}::${maxResults}`)
    .digest('hex');
}

export class CachedSearchTool implements WebSearchTool {
  constructor(
    private readonly inner: WebSearchTool,
    private readonly store: ISearchCacheStore<SearchResult>,
  ) {}

  async search(query: string, maxResults = 5, signal?: AbortSignal): Promise<SearchResult[]> {
    const { tavilyCacheTotal } = await import('../metrics.js');
    const q = piiScrubber.scrub(query).redacted;
    const key = cacheKey(q, maxResults);

    const cached = await this.store.getFresh(key, TTL_DAYS);

    if (cached) {
      tavilyCacheTotal().inc({ result: 'hit' });
      // Fire-and-forget hit accounting — must not add latency or fail the search.
      this.store.recordHit(key).catch(() => {});
      return cached;
    }

    tavilyCacheTotal().inc({ result: 'miss' });
    const results = await this.inner.search(q, maxResults, signal);

    // Only cache non-empty result sets. Empty stays uncached so a retry or
    // future query-fallback can recover. UPSERT refreshes a stale row in place.
    if (results.length > 0) {
      await this.store.upsert(key, normaliseQuery(q), maxResults, results);
    }

    return results;
  }
}
