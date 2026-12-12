/**
 * @format
 * Builds the repositories and AI dependencies both job entrypoints share from
 * one pool. Called only from the run-*.ts composition roots.
 */
import { createTitanTextEmbedder } from '@tucaken/ai';
import {
  PgCareerEntryRepository,
  PgExperienceEmbeddingRepository,
  PgResumeImportRepository,
  PgSearchCacheStore,
  PgUsageRepository,
  createPool,
} from '@tucaken/db';
import type { EmbedDeps } from './ai/inputs/embed.js';
import { TavilySearchTool, NoOpSearchTool, type SearchResult, type WebSearchTool } from './tools/tavily.js';
import { CachedSearchTool } from './tools/tavily-cache.js';

type JobPool = ReturnType<typeof createPool>;

export interface PgEnv {
  readonly host:     string;
  readonly port:     number;
  readonly database: string;
  readonly user:     string;
  readonly password: string;
}

/** The job's one pool: PgBouncer leg, so TLS stays off as before. */
export const createJobPool = (pg: PgEnv, applicationName: string): JobPool =>
  createPool({ ...pg, ssl: false, max: 5, applicationName });

export interface JobDeps {
  readonly imports:    PgResumeImportRepository;
  readonly careers:    PgCareerEntryRepository;
  readonly usage:      PgUsageRepository;
  readonly embed:      EmbedDeps;
  readonly searchTool: WebSearchTool;
}

const EMBEDDING_DIM = Number.parseInt(process.env['EMBEDDING_DIMENSION'] ?? '1024', 10);

export const buildJobDeps = (
  pool: JobPool,
  opts: { readonly embedRegion: string; readonly tavilyApiKey: string | undefined },
): JobDeps => {
  const usage = new PgUsageRepository(pool);
  // NoOp returns [] (never cached) so wrapping it adds nothing; only wrap
  // the live Tavily tool in the Postgres cache (migration 017).
  const searchTool = opts.tavilyApiKey
    ? new CachedSearchTool(new TavilySearchTool(opts.tavilyApiKey), new PgSearchCacheStore<SearchResult>(pool))
    : new NoOpSearchTool();
  return {
    imports: new PgResumeImportRepository(pool),
    careers: new PgCareerEntryRepository(pool),
    usage,
    embed: {
      embeddings: new PgExperienceEmbeddingRepository(pool),
      usage,
      embedText:  createTitanTextEmbedder(opts.embedRegion, EMBEDDING_DIM),
    },
    searchTool,
  };
};
