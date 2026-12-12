/** @format */
// Repo-activity record types read by the change-impact feature in @tucaken/ai.

/** A measured performance metric recorded at a commit SHA (never LLM-produced). */
export interface PerfMetric {
    readonly commitSha:  string;
    readonly metricName: string;
    readonly value:      number;
    readonly unit:       string;
    readonly source:     string;
    readonly measuredAt: string;
}

/** One stored per-file change, joined with its commit — the "diffs touching file X" row. */
export interface FileChange {
    readonly commitSha:      string;
    readonly status:         string;
    readonly additions:      number;
    readonly deletions:      number;
    readonly changes:        number;
    readonly patch:          string | null;
    readonly patchTruncated: boolean;
    readonly authoredAt:     string;
    readonly message:        string;
}
