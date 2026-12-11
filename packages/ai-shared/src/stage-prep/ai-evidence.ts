/**
 * @format
 * AI stage-prep lane: the topic resolver (pure) stays here; the
 * RLS-scoped repository lives in `@tucaken/db`.
 */
export { RdsAiEvidenceRepository } from '@tucaken/db';
export type { AiEvidenceRow } from '@tucaken/db/contracts';

export class AiTopicResolver {
  constructor(private readonly valid: ReadonlySet<string>) {}
  /** @returns the canonical name if seeded in ai_topics, else null (never invents). */
  resolve(topicHint: string): string | null { return this.valid.has(topicHint) ? topicHint : null; }
}
