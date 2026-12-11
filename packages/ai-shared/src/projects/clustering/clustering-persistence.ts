/**
 * @format
 * Persist clustering proposals into the projects domain. The SQL and its
 * rules (confirmed groupings win, prior unconfirmed AI proposals cleared,
 * fewer-than-two-repo proposals skipped, slug collisions suffixed, one
 * transaction) live in `@tucaken/db` `PgClusteringRepository`.
 */
import type { PoolClient } from 'pg';

import { PgClusteringRepository } from '@tucaken/db';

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
 *
 * @deprecated transitional — removed when the clustering job is repointed
 * to `PgClusteringRepository` (Phase 4).
 */
export async function persistClusteringResult(
    client: PoolClient,
    input: PersistClusteringInput,
): Promise<PersistClusteringSummary> {
    return new PgClusteringRepository(client).persistProposals({
        userId:        input.userId,
        pipelineRunId: input.pipelineRunId,
        proposals:     input.result.proposals,
    });
}
