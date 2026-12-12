/**
 * @format
 * Embedding writer — generates Titan embeddings and inserts into
 * experience_embeddings for a single career entry.
 *
 * Called once per career entry after enrichment completes (or is skipped).
 * Chunks the entry into typed semantic slices so retrieval can weight
 * different aspects differently when composing resume sections.
 *
 * Chunk types produced:
 *   role_description         — what the role was (title + company + period)
 *   enriched_responsibilities — Tavily-enriched typical duties (if enriched)
 *   transferable_skills      — soft/transferable skills (if enriched)
 *   industry_context         — sector/company context (if enriched)
 *   achievement              — one chunk per highlights[] bullet
 */
import crypto from 'node:crypto';
import { bookUsage, TITAN_TEXT_EMBED_MODEL_ID, type TextEmbedder, type UsageLedger } from '@tucaken/ai';
import type { IExperienceEmbeddingRepository } from '@tucaken/db/contracts';
import { PiiScrubber, jobLogger } from '@tucaken/platform';
import type { ResumeExperience } from '../outputs/agents/extract-career.js';
import type { EnrichedRoleData } from '../outputs/agents/enrich-role.js';

const piiScrubber = new PiiScrubber();
const log = jobLogger();

/** What writing an entry's embeddings needs: the store, the usage ledger, the embedder. */
export interface EmbedDeps {
  readonly embeddings: IExperienceEmbeddingRepository;
  readonly usage:      UsageLedger;
  readonly embedText:  TextEmbedder;
}

interface EmbedChunk {
  chunkType: string;
  content:   string;
  metadata:  Record<string, unknown>;
}

function buildChunks(
  experience: ResumeExperience,
  enriched: EnrichedRoleData | null,
): EmbedChunk[] {
  const sTitle   = piiScrubber.scrub(experience.title).redacted;
  const sCompany = piiScrubber.scrub(experience.company).redacted;
  const sPeriod  = piiScrubber.scrub(experience.period).redacted;
  const base = { company: sCompany, title: sTitle, period: sPeriod };
  const chunks: EmbedChunk[] = [];

  // Always embed a role description chunk
  chunks.push({
    chunkType: 'role_description',
    content:   `${sTitle} at ${sCompany} (${sPeriod})`,
    metadata:  base,
  });

  // One chunk per achievement bullet
  for (const highlight of experience.highlights) {
    chunks.push({
      chunkType: 'achievement',
      content:   piiScrubber.scrub(highlight).redacted,
      metadata:  base,
    });
  }

  if (!enriched) return chunks;

  if (enriched.responsibilities.length > 0) {
    chunks.push({
      chunkType: 'enriched_responsibilities',
      content:   enriched.responsibilities.join('\n'),
      metadata:  { ...base, careerLevel: enriched.careerLevel },
    });
  }

  if (enriched.transferableSkills.length > 0) {
    chunks.push({
      chunkType: 'transferable_skills',
      content:   enriched.transferableSkills.join(', '),
      metadata:  base,
    });
  }

  if (enriched.industryContext) {
    chunks.push({
      chunkType: 'industry_context',
      content:   enriched.industryContext,
      metadata:  { ...base, typicalTechStack: enriched.typicalTechStack },
    });
  }

  return chunks;
}

/**
 * Embeds all chunks for an experience entry and inserts into experience_embeddings.
 * Returns the number of rows inserted.
 */
export async function embedAndPersistEntry(
  deps: EmbedDeps,
  userId: string,
  careerEntryId: string,
  experience: ResumeExperience,
  enriched: EnrichedRoleData | null,
  importId: string,
): Promise<number> {
  const { embedDurationSeconds, persistDurationSeconds } = await import('../../metrics.js');
  const chunks = buildChunks(experience, enriched);
  let inserted = 0;

  for (const chunk of chunks) {
    const contentHash = crypto.createHash('sha256').update(chunk.content).digest('hex');

    // Skip if identical chunk already exists (idempotent re-runs)
    if (await deps.embeddings.hasChunk(careerEntryId, contentHash)) continue;

    const stopEmbed = embedDurationSeconds().startTimer();
    const { embedding, inputTokens } = await deps.embedText(chunk.content);
    stopEmbed();

    await bookUsage(deps.usage, {
      userId,
      modelId:      TITAN_TEXT_EMBED_MODEL_ID,
      pipeline:     'resume-import',
      inputTokens,
      outputTokens: 0,
      importId,
    }).catch((err) => log.warn({ event: 'embed.cost_record_failed', err: (err as Error).message },
      'cost record failed (non-fatal)'));

    const stopInsert = persistDurationSeconds().startTimer({ op: 'insert_embedding' });
    await deps.embeddings.insert({
      userId,
      careerEntryId,
      chunkType: chunk.chunkType,
      content:   chunk.content,
      contentHash,
      embedding,
      metadata:  chunk.metadata,
    });
    stopInsert();
    inserted++;
  }

  return inserted;
}
