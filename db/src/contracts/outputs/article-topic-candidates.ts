/**
 * @format
 * Article topic candidates mined from case-study evidence, keyed by
 * github_repo_id (BIGINT, carried as a string) and scoped by user.
 */

/** A measured number extracted from repo evidence, safe for the Writer to cite. */
export interface VerifiedMetric {
    readonly label: string;
    readonly value: string;
    readonly unit?: string;
    readonly source?: string;
}

/** A citation to the repo evidence a candidate was derived from. */
export interface EvidenceRef {
    readonly type: 'commit' | 'pr' | 'file' | 'readme';
    readonly ref: string;
    readonly url?: string;
}

/** Input to create a topic candidate (github_repo_id is BIGINT — pass as string). */
export interface ArticleTopicCandidateInput {
    readonly userId:               string;
    readonly githubRepoId:         string;
    readonly repoFullName?:        string;
    readonly projectId?:           string;
    readonly sourcePipelineRunId?: string;
    readonly title:                string;
    readonly problem:              string;
    readonly angle?:               string;
    readonly primaryKeyword?:      string;
    readonly evidenceRefs?:        readonly EvidenceRef[];
    readonly verifiedMetrics?:     readonly VerifiedMetric[];
    readonly skills?:              readonly string[];
}

export type ArticleTopicCandidateStatus = 'suggested' | 'used' | 'dismissed';

export interface ArticleTopicCandidate {
    readonly id:               string;
    readonly userId:           string;
    readonly githubRepoId:     string;
    readonly repoFullName:     string | null;
    readonly title:            string;
    readonly problem:          string;
    readonly angle:            string | null;
    readonly primaryKeyword:   string | null;
    readonly evidenceRefs:     EvidenceRef[];
    readonly verifiedMetrics:  VerifiedMetric[];
    readonly skills:           string[];
    readonly status:           ArticleTopicCandidateStatus;
    readonly usedArticleSlug:  string | null;
    readonly createdAt:        Date;
    readonly updatedAt:        Date;
}

export interface IArticleTopicCandidateWriter {
    /** Replaces the repo's 'suggested' candidates with `candidates`; used/dismissed rows stay. */
    replaceSuggestedForRepo(
        userId: string,
        githubRepoId: string,
        candidates: readonly ArticleTopicCandidateInput[],
    ): Promise<void>;
}
