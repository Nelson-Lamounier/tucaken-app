/**
 * @format
 * Evidence the stage-prep lanes read and write: per-commit AI / DSA pattern
 * matches (RLS-scoped, with a scanned-commit marker so a commit is scanned
 * once), and the curated project evidence a JD analysis draws on.
 */

export interface AiEvidenceRow {
  readonly repoFullName: string; readonly commitSha: string; readonly aiTopic: string;
  readonly signal: string; readonly rawName: string; readonly filePath: string;
  readonly lineStart: number; readonly confidence: number;
}

export interface DsaEvidenceRow {
  readonly repoFullName: string; readonly commitSha: string; readonly dsaTopic: string;
  readonly signal: string; readonly rawName: string; readonly filePath: string;
  readonly lineStart: number; readonly confidence: number;
}

export interface IAiEvidenceRepository {
  hasAiScanForCommit(userId: string, repoFullName: string, commitSha: string): Promise<boolean>;
  recordAiScan(userId: string, repoFullName: string, commitSha: string, matchCount: number): Promise<void>;
  insertMany(userId: string, rows: AiEvidenceRow[]): Promise<void>;
  listForRepo(userId: string, repoFullName: string): Promise<AiEvidenceRow[]>;
}

export interface IDsaEvidenceRepository {
  hasDsaScanForCommit(userId: string, repoFullName: string, commitSha: string): Promise<boolean>;
  recordDsaScan(userId: string, repoFullName: string, commitSha: string, matchCount: number): Promise<void>;
  insertMany(userId: string, rows: DsaEvidenceRow[]): Promise<void>;
  listForRepo(userId: string, repoFullName: string): Promise<DsaEvidenceRow[]>;
}

/** A user's non-archived projects with their case-study rows and repo evidence. */
export interface ProjectEvidenceInput {
  readonly projects:    readonly { id: string; name: string; tagline?: string | null; pitch?: string | null; repos?: readonly string[] }[];
  readonly components:  readonly { id: string; projectId: string; name: string; kind: string }[];
  readonly decisions:   readonly {
    id: string; projectId: string; title: string; decision: string | null;
    context?: string | null; consequences?: string | null;
  }[];
  readonly stackItems:  readonly {
    id: string; projectId: string; name: string; category: string;
    justification?: string | null;
  }[];
  readonly tags:        readonly { projectId: string; tag: string }[];
  /** Achievement highlights mined from the case study — the richest resume-grade
   *  signal (e.g. "recall 0.25→0.67 over 6 iterations"). */
  readonly highlights:  readonly { projectId: string; title: string; description: string | null }[];
  /** Problem/solution pairs — concrete technical depth for the JD narrative. */
  readonly challenges:  readonly { projectId: string; problem: string; solution: string | null }[];
  readonly repoEvidence: readonly {
    projectId: string; source: 'tech_evidence' | 'dsa_evidence';
    id: string; rawName: string; fileLine: string;
  }[];
}

export interface IProjectEvidenceReader {
  load(userId: string): Promise<ProjectEvidenceInput>;
}
