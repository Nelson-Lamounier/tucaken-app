import { describe, it, expect, jest, beforeEach } from '@jest/globals';
import type { ISearchCacheStore } from '@tucaken/db/contracts';
import { CachedSearchTool, normaliseQuery } from '../tavily-cache.js';
import type { SearchResult, WebSearchTool } from '../tavily.js';

const SAMPLE: SearchResult[] = [
  { title: 'Role guide', url: 'https://x', content: 'context', score: 0.9 },
];

function makeStore(fresh: SearchResult[] | null = null) {
  const getFresh = jest.fn<ISearchCacheStore<SearchResult>['getFresh']>().mockResolvedValue(fresh);
  const recordHit = jest.fn<ISearchCacheStore<SearchResult>['recordHit']>().mockResolvedValue(undefined);
  const upsert = jest.fn<ISearchCacheStore<SearchResult>['upsert']>().mockResolvedValue(undefined);
  return { store: { getFresh, recordHit, upsert }, getFresh, recordHit, upsert };
}

function makeInner(results: SearchResult[]) {
  const search = jest.fn<() => Promise<SearchResult[]>>().mockResolvedValue(results);
  return { tool: { search } as unknown as WebSearchTool, search };
}

describe('normaliseQuery', () => {
  it('lowercases, collapses whitespace, trims', () => {
    expect(normaliseQuery('  Senior   Engineer  AT Google ')).toBe('senior engineer at google');
  });
});

describe('CachedSearchTool', () => {
  beforeEach(() => { jest.clearAllMocks(); });

  it('returns cached results without calling the inner tool on a hit', async () => {
    const { store, getFresh, recordHit } = makeStore(SAMPLE);
    const { tool: inner, search } = makeInner([]);

    const out = await new CachedSearchTool(inner, store).search('q', 4);

    expect(out).toEqual(SAMPLE);
    expect(search).not.toHaveBeenCalled();
    expect(getFresh).toHaveBeenCalledWith(expect.any(String), 7);
    // fire-and-forget hit accounting
    expect(recordHit).toHaveBeenCalledWith(getFresh.mock.calls[0][0]);
  });

  it('calls the inner tool and upserts on a miss with non-empty results', async () => {
    const { store, upsert } = makeStore();
    const { tool: inner, search } = makeInner(SAMPLE);

    const out = await new CachedSearchTool(inner, store).search('Software Engineer', 4);

    expect(out).toEqual(SAMPLE);
    expect(search).toHaveBeenCalledWith('Software Engineer', 4, undefined);
    expect(upsert).toHaveBeenCalledWith(expect.any(String), 'software engineer', 4, SAMPLE);
  });

  it('does NOT cache empty results from the inner tool', async () => {
    const { store, upsert } = makeStore();
    const { tool: inner } = makeInner([]);

    const out = await new CachedSearchTool(inner, store).search('obscure co', 4);

    expect(out).toEqual([]);
    expect(upsert).not.toHaveBeenCalled();
  });

  it('keys differ by maxResults so a different N is a miss', async () => {
    const { store, getFresh } = makeStore();
    const { tool: inner } = makeInner(SAMPLE);
    const cache = new CachedSearchTool(inner, store);

    await cache.search('same query', 4);
    await cache.search('same query', 8);

    expect(getFresh.mock.calls[0][0]).not.toEqual(getFresh.mock.calls[1][0]); // different sha256 keys
  });

  it('propagates inner tool errors without caching', async () => {
    const { store, upsert } = makeStore();
    const search = jest.fn(async () => { throw new Error('tavily 500'); });
    const inner = { search } as unknown as WebSearchTool;

    await expect(new CachedSearchTool(inner, store).search('q', 4)).rejects.toThrow('tavily 500');
    expect(upsert).not.toHaveBeenCalled();
  });
});
