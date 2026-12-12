/**
 * @format
 * Resume enrichment use case — runs after the user confirms their reviewed
 * career history, so enrichment + embeddings are built from corrected data.
 *
 *   Step 1 — load the import's confirmed experience entries
 *   Step 2 — per entry: free-tier gate → Tavily → Bedrock → Titan embed
 *   Step 3 — mark the import 'completed'
 *
 * A per-role failure is non-fatal (the entry is marked failed and the rest
 * continue); any other throw propagates so the composition root marks the
 * import failed.
 */
import type { Logger } from 'pino';
import type { Span } from '@opentelemetry/api';
import type { UsageLedger } from '@tucaken/ai';
import type { ICareerEntryRepository, IResumeImportRepository } from '@tucaken/db/contracts';
import type { ResumeExperience } from '../ai/outputs/agents/extract-career.js';
import type { EmbedDeps } from '../ai/inputs/embed.js';
import type { WebSearchTool } from '../tools/tavily.js';
import { embeddingsCreatedTotal } from '../metrics.js';
import { enrichAndEmbedRole, type RoleEnrichmentOutcome } from './enrich-role.controller.js';

export interface EnrichImportDeps {
  readonly imports:    IResumeImportRepository;
  readonly careers:    ICareerEntryRepository;
  readonly usage:      UsageLedger;
  readonly embed:      EmbedDeps;
  readonly searchTool: WebSearchTool;
  readonly log:        Logger;
  /** Counts each role's enrichment outcome. */
  readonly onRoleOutcome: (outcome: RoleEnrichmentOutcome) => void;
}

export interface EnrichImportInput {
  readonly importId:  string;
  readonly userId:    string;
  readonly awsRegion: string;
}

/** Enrich + embed every experience entry of the import, then mark it completed. */
export const runEnrichImport = async (
  deps: EnrichImportDeps,
  input: EnrichImportInput,
  rootSpan: Span,
): Promise<void> => {
  await deps.imports.updateStatus(input.importId, 'enriching', 'Researching roles');

  const entries = await deps.careers.listExperienceEntries<ResumeExperience>(input.importId, input.userId);
  rootSpan.setAttribute('entries.count', entries.length);

  let totalEmbeddings = 0;
  for (let i = 0; i < entries.length; i++) {
    const row = entries[i];
    if (!row) continue;
    const { embeddings, outcome } = await enrichAndEmbedRole({
      careers:       deps.careers,
      usage:         deps.usage,
      embed:         deps.embed,
      region:        input.awsRegion,
      userId:        input.userId,
      importId:      input.importId,
      searchTool:    deps.searchTool,
      log:           deps.log,
      exp:           row.raw_data,
      careerEntryId: row.id,
      roleIndex:     i,
    });
    totalEmbeddings += embeddings;
    deps.onRoleOutcome(outcome);
  }

  await deps.imports.updateStatus(input.importId, 'completed', 'Enrichment complete', {
    embeddingsCreatedCount: totalEmbeddings,
    completedAt:            new Date(),
  });
  embeddingsCreatedTotal().inc(totalEmbeddings);
  deps.log.info({ totalEmbeddings, entries: entries.length }, 'completed');
};
