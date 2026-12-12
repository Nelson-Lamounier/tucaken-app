/**
 * @format
 * Persist clustering proposals into the projects domain. The SQL and its
 * rules (confirmed groupings win, prior unconfirmed AI proposals cleared,
 * fewer-than-two-repo proposals skipped, slug collisions suffixed, one
 * transaction) live behind `IClusteringRepository` (`@tucaken/db`).
 */
import type { IClusteringRepository } from '@tucaken/db/contracts';

import type { ClusteringResult } from '../types.js';

export interface PersistClusteringInput {
    readonly userId:            string;
    readonly pipelineRunId:     string;
    readonly result:            ClusteringResult;
}

export interface PersistClusteringSummary {
    readonly proposalsInserted:    number;
    readonly componentsInserted:   number;
    readonly linksInserted:        number;
    readonly proposalsSkipped:     number;
    readonly priorProposalsCleared: number;
}

/**
 * Apply a clustering result to the projects schema. Returns counts useful
 * for the pipeline metadata + structured logs.
 */
export async function persistClusteringResult(
    repo: IClusteringRepository,
    input: PersistClusteringInput,
): Promise<PersistClusteringSummary> {
    return repo.persistProposals({
        userId:        input.userId,
        pipelineRunId: input.pipelineRunId,
        proposals:     input.result.proposals,
    });
}
