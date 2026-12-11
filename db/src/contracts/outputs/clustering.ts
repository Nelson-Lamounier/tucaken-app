/**
 * @format
 * Write contract for a clustering run: multi-repo project proposals are
 * applied to `projects` / `project_components` / `project_repositories`.
 * Structural types, so the agent's Zod-inferred `ClusteringResult` is
 * assignable without a conversion.
 */

export interface ClusteringComponentWrite {
    readonly name: string;
    readonly kind: string;
    readonly repositoryIds: readonly string[];
}

export interface ClusteringProposalWrite {
    readonly name: string;
    readonly confidence: string;
    readonly reasoning: string;
    readonly components: readonly ClusteringComponentWrite[];
}

export interface ClusteringWrite {
    readonly userId: string;
    readonly pipelineRunId: string;
    readonly proposals: readonly ClusteringProposalWrite[];
}

export interface ClusteringWriteSummary {
    readonly proposalsInserted: number;
    readonly componentsInserted: number;
    readonly linksInserted: number;
    readonly proposalsSkipped: number;
    readonly priorProposalsCleared: number;
}

export interface IClusteringRepository {
    /**
     * Apply a clustering result in one transaction. Repos already in a
     * user-confirmed project are left out; prior unconfirmed multi-repo AI
     * proposals are deleted; a proposal left with fewer than two repos is
     * skipped.
     */
    persistProposals(write: ClusteringWrite): Promise<ClusteringWriteSummary>;
}
