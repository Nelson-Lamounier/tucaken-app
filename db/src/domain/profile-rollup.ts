/** @format */

export interface ProfileAggInput {
    readonly repoFullName:     string;
    readonly classification:   string;
    readonly isHidden:         boolean;
    readonly extractionStatus: string;
    readonly primaryLanguage:  string | null;
    readonly commitCount:      number;
    readonly lastActiveAt:     string | null;
    readonly domain:           string;
    readonly complexity:       string;
    readonly roleInferred:     string;
    readonly techStack:        readonly string[];
}

export interface LanguageStat {
    readonly language:          string;
    readonly repoCount:         number;
    readonly commitVolumeProxy: number;
    readonly sharePct:          number;
}
export interface TechStat { readonly tech: string; readonly repoCount: number; }
export interface ActivityArcEntry {
    readonly repoFullName:    string;
    readonly lastActiveAt:    string;
    readonly primaryLanguage: string | null;
    readonly domain:          string;
}

export interface UserProfileRollup {
    readonly version: 1;
    readonly languages: LanguageStat[];
    readonly domains: { readonly counts: Record<string, number>; readonly dominant: string | null };
    readonly complexity: { readonly simple: number; readonly moderate: number; readonly complex: number };
    readonly roles: { readonly creator: number; readonly maintainer: number; readonly contributor: number };
    readonly techStackTop: TechStat[];
    readonly activityArc: ActivityArcEntry[];
    readonly totals: {
        readonly projectRepoCount:       number;
        readonly totalCommitVolumeProxy: number;
        readonly earliestActivity:       string | null;
        readonly latestActivity:         string | null;
        readonly activeYearsApprox:      number;
    };
    readonly classificationCounts: Record<string, number> & { readonly hiddenCount: number };
    readonly methodology: {
        readonly version: 1;
        readonly commitVolume: string;
        readonly domainMix: string;
        readonly scope: string;
        readonly confidence: string;
    };
}

export interface UserProfileRollupResult {
    readonly projectRepoCount:   number;
    readonly totalRepoCount:     number;
    readonly methodologyVersion: number;
    readonly rollup:             UserProfileRollup;
}
