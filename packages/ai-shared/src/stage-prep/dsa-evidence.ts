/**
 * @format
 * DSA stage-prep lane: the topic resolver (pure) stays here; the
 * RLS-scoped repository lives in `@tucaken/db`.
 */
export { RdsDsaEvidenceRepository } from '@tucaken/db';
export type { DsaEvidenceRow } from '@tucaken/db/contracts';

export class DsaTopicResolver {
  constructor(private readonly valid: ReadonlySet<string>) {}
  /** @returns the canonical name if seeded in dsa_topics, else null (never invents). */
  resolve(topicHint: string): string | null { return this.valid.has(topicHint) ? topicHint : null; }
}
