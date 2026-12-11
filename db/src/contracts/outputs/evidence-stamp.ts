/**
 * @format
 * Reads and writes behind the evidence-metadata stamp: per-repo signals
 * are read from already-populated tables, and the computed stamp is merged
 * (`||`, never replaced) into document_embeddings.metadata.
 */

export interface RepoProfileSignal {
    readonly classification: string | null;
    readonly qualityScore: number | null;
}

export interface IEvidenceStampRepository {
    /** The user's active GitHub login, or '' when not connected. */
    githubLogin(userId: string): Promise<string>;
    /** Every repo with at least one embedded chunk. */
    ingestedRepos(userId: string): Promise<string[]>;
    repoProfiles(userId: string): Promise<Map<string, RepoProfileSignal>>;
    /** Repos with a commit by `login` (case-insensitive); empty for ''. */
    authoredRepos(userId: string, login: string): Promise<Set<string>>;
    /** Lower-cased canonical tech per repo, code-declared layers only. */
    codeTechByRepo(userId: string): Promise<Map<string, string[]>>;
    /** Merge `stamp` into the metadata of every chunk of the repo. */
    mergeRepoStamp(userId: string, repo: string, stamp: object): Promise<void>;
    /** Merge `file_tech_stack` into each chunk whose file has code-layer evidence. */
    stampFileTechStack(userId: string, repo: string): Promise<void>;
}
