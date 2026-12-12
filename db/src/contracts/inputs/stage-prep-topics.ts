/**
 * @format
 * Read-only constraint tables for the stage-prep lanes: `ai_topics`
 * (migration 057) and `dsa_topics` (migration 051). The AI lanes may only
 * emit evidence for a topic seeded here (never invented).
 */

export interface AiTopic {
  readonly canonicalName: string;
  readonly displayName: string;
  readonly category: string;
  readonly jdSignalKeywords: string[];
}

export interface DsaTopic {
  readonly canonicalName: string;
  readonly displayName: string;
  readonly category: string;
  readonly jdSignalKeywords: string[];
  readonly prerequisites: string[];
  readonly practicePointer: string | null;
}

export interface IAiTopicRepository {
  /** All canonical names, alphabetical. */
  listCanonicalNames(): Promise<string[]>;
  listTopics(): Promise<AiTopic[]>;
  listByCategory(category: string): Promise<AiTopic[]>;
}

export interface IDsaTopicRepository {
  listTopics(): Promise<DsaTopic[]>;
  listByCategory(category: string): Promise<DsaTopic[]>;
}
