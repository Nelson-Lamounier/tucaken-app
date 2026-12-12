/**
 * @format
 * Read model for the projects-domain agents (case study, clustering,
 * component-kind grounding). One method per query; rows keep the column
 * names the SQL selects so callers' assembly logic is unchanged. All reads
 * are scoped by user and (where relevant) the project's repo names.
 */
import type { VerifiedStackEvidenceRow } from '../outputs/case-study';

export interface ContextProjectRow {
    id:                  string;
    user_id:             string;
    name:                string;
    tagline:             string | null;
    pitch:               string | null;
    product_description: string | null;
    user_overrides:      Record<string, unknown> | null;
    type:                string;
    shape:               string;
}

export interface CaseStudyHeaderRow {
    tagline:                 string | null;
    pitch:                   string | null;
    case_study_generated_at: Date | string | null;
}

export interface CaseStudySectionRows {
    decisions:  { title: string; context: string | null; decision: string | null; consequences: string | null; confidence: string | null; source_signals: unknown }[];
    highlights: { title: string; description: string | null; source_signals: unknown }[];
    challenges: { problem: string; solution: string | null; source_signals: unknown }[];
    stack:      { category: string; name: string; justification: string | null; source_signals: unknown }[];
}

export interface GithubRepoIdRow {
    full_name:      string;
    github_repo_id: string;
}

export interface ContextComponentRow {
    id:   string;
    name: string;
    kind: string;
}

export interface ContextRepoRow {
    id:               string;
    full_name:        string;
    description:      string | null;
    primary_language: string | null;
    topics:           string[] | null;
    tech_stack:       string[] | null;
    default_branch:   string | null;
}

export interface KbChunkRow {
    repo_full_name: string;
    file_path:      string | null;
    chunk_type:     string;
    content:        string;
}

export interface ReadmeChunkRow {
    repo_full_name: string;
    content:        string;
}

export interface ContextCommitRow {
    repo_full_name: string;
    sha:            string;
    author_name:    string;
    author_login:   string | null;
    authored_at:    Date | string;
    message:        string;
}

export interface ContextPullRow {
    repo_full_name: string;
    number:         number;
    title:          string;
    body:           string | null;
    state:          string;
    author_login:   string | null;
    merged_at:      Date | string | null;
    html_url:       string;
}

export interface FileClassCountRow {
    fc:  string;
    /** bigint count: arrives as a string. */
    cnt: string;
}

export interface ChangedFileRow {
    repo_full_name: string;
    file_path:      string;
    additions:      string;
    deletions:      string;
    changes:        string;
}

/** Per-area fix-commit density over the whole stored history. */
export interface DifficultyAreaRow {
    readonly area:          string;
    readonly fix_commits:   string | number;
    readonly total_commits: string | number;
    readonly first_at:      string | Date;
    readonly last_at:       string | Date;
}

/** Whole-repo span (min/max authored_at over ALL stored commits). */
export interface CommitSpanRow {
    readonly first_commit_at: string | Date;
    readonly last_commit_at:  string | Date;
    readonly total:           string | number;
}

export interface RollupDirection {
    seniority?: Array<{ area: string; level: string }>;
}

export interface RepoDigestRow {
    repository_id:    string;
    full_name:        string;
    primary_language: string | null;
    topics:           string[] | null;
    added_at:         Date | null;
    indexed_at:       Date | null;
    tech_stack:       string[] | null;
    classification:   string | null;
}

export interface DescriptionEmbeddingRow {
    repo_full_name: string;
    /** pgvector text form: "[0.1,0.2,...]". */
    embedding:      string;
}

/** Raw row shape returned by the role-signals query. */
export interface RoleSignalsRow {
    repository_id:     string;
    primary_language:  string | null;
    topics:            string[] | null;
    tech_stack:        string[] | null;
    archetype_signals: Record<string, unknown> | null;
    evidence_topology: Record<string, unknown> | null;
    file_class_counts: Record<string, number> | null;
}

export interface IProjectContextReader {
    getProject(projectId: string): Promise<ContextProjectRow | null>;
    /** In `order_index` order. */
    listComponents(projectId: string): Promise<ContextComponentRow[]>;
    /** The project's repos (via its components), by full name. */
    listProjectRepos(projectId: string): Promise<ContextRepoRow[]>;
    listArchetypeSignals(userId: string, repoNames: readonly string[]): Promise<Array<Record<string, boolean> | null>>;
    /**
     * Non-README chunks ranked by full-text relevance to `terms`
     * (to_tsquery syntax; '' = no relevance), then docs/history lanes, then
     * recency; at most 12 per repo and `cap` in total.
     */
    selectKbChunks(userId: string, repoNames: readonly string[], cap: number, terms: string): Promise<KbChunkRow[]>;
    /** Root-README chunks, by repo then chunk_index. */
    listReadmeChunks(userId: string, repoNames: readonly string[]): Promise<ReadmeChunkRow[]>;
    /** Newest-first within each repo, round-robin across repos. */
    listCommitsInterleaved(userId: string, repoNames: readonly string[]): Promise<ContextCommitRow[]>;
    /** Newest merged first; unmerged last. */
    listPullRequests(userId: string, repoNames: readonly string[]): Promise<ContextPullRow[]>;
    countFileClasses(userId: string, repoNames: readonly string[]): Promise<FileClassCountRow[]>;
    /** Most-changed files by additions + deletions. */
    topChangedFiles(userId: string, repoNames: readonly string[], limit: number): Promise<ChangedFileRow[]>;
    /** Areas with fix commits, at most 3 per repo, `limit` in total. */
    listDifficultyAreas(userId: string, repoNames: readonly string[], limit: number): Promise<DifficultyAreaRow[]>;
    /** Null when the repos have no stored commits. */
    getCommitSpan(userId: string, repoNames: readonly string[]): Promise<CommitSpanRow | null>;
    /** Code-declared dependencies (syft / treesitter / iac / dockerfile lanes). */
    listCodeStackEvidence(userId: string, repoNames: readonly string[]): Promise<VerifiedStackEvidenceRow[]>;
    getRollupDirection(userId: string): Promise<RollupDirection | null>;
    /** Every repo of the user with profile tech stack + classification, by full name. */
    listRepoDigests(userId: string): Promise<RepoDigestRow[]>;
    listDescriptionEmbeddings(userId: string): Promise<DescriptionEmbeddingRow[]>;
    listRoleSignalRows(userId: string): Promise<RoleSignalsRow[]>;
    /** The project's case-study header; null when the project does not exist. */
    getCaseStudyHeader(projectId: string): Promise<CaseStudyHeaderRow | null>;
    /** The project's stored case-study sections, each in `order_index` order. */
    listCaseStudySections(projectId: string): Promise<CaseStudySectionRows>;
    /** github_repo_id (as text) for the user's repos among `fullNames`; repos without one are omitted. */
    listGithubRepoIds(userId: string, fullNames: readonly string[]): Promise<GithubRepoIdRow[]>;
}
