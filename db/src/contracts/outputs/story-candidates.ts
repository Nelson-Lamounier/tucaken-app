/**
 * @format
 * Story-mining persistence: reads the user's ingested commits / pull
 * requests and upserts mined interview-story candidates (`story_candidates`,
 * migration 064). Generic over the candidate shape, which the AI layer owns.
 */

export interface CommitMessageRow {
  readonly sha: string;
  readonly message: string;
}

export interface PullRequestRow {
  readonly number: number;
  readonly body: string;
  readonly state: string;
  readonly htmlUrl: string;
}

export interface StoryCandidateRecord {
  readonly storyType: string;
  /** Dedup key within (user, repo, story type). */
  readonly anchorKey: string;
  readonly anchors: Record<string, unknown>;
  readonly confidence: number;
}

export interface IStoryCandidateRepository<TCandidate extends StoryCandidateRecord = StoryCandidateRecord> {
  readCommits(userId: string, repoFullName: string): Promise<CommitMessageRow[]>;
  readPulls(userId: string, repoFullName: string): Promise<PullRequestRow[]>;
  /** Idempotent on (user, repo, story type, anchor key). */
  upsertMany(userId: string, repoFullName: string, candidates: readonly TCandidate[]): Promise<void>;
  listForRepo(userId: string, repoFullName: string): Promise<TCandidate[]>;
}
