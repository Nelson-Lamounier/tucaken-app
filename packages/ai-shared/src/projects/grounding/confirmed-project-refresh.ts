/**
 * @format
 * confirmed-project-refresh — fix a confirmed project's components in place.
 *
 * Confirmed projects are protected from the full-replace re-cluster, so their
 * (possibly wrong, md-derived) component kinds/names never improve. This rebuilds
 * each confirmed project's components from the current grounded signals — same
 * repos, same project, but regrouped into role-correct, well-named components —
 * so a downstream case-study / resume regeneration reads accurate structure.
 *
 * The grouping (which repos belong to the project) is preserved; only the
 * component layer is rewritten, inside the caller's transaction. The SQL lives
 * in `@tucaken/db` `PgConfirmedProjectRepository`.
 */
import type { PoolClient } from 'pg';

import { PgConfirmedProjectRepository } from '@tucaken/db';

import type { RepoRoleSignals } from './component-kind.js';
import { regroupComponentsByKind } from './grounded-components.js';

export interface ConfirmedRefreshSummary {
    readonly projectsRefreshed: number;
    readonly componentsWritten: number;
}

/**
 * Rebuild components for every confirmed project of `userId` from `signalsById`
 * (see loadRepoRoleSignals). Runs inside the caller's transaction.
 *
 * @deprecated transitional — removed when the case-study job is repointed
 * to `PgConfirmedProjectRepository` (Phase 4).
 */
export async function recomputeConfirmedProjectComponents(
    client: PoolClient,
    userId: string,
    signalsById: ReadonlyMap<string, RepoRoleSignals>,
    opts: { projectId?: string } = {},
): Promise<ConfirmedRefreshSummary> {
    const repo = new PgConfirmedProjectRepository(client);
    const repoIdsByProject = await repo.loadConfirmedProjectRepoIds(userId, opts.projectId);

    let projectsRefreshed = 0;
    let componentsWritten = 0;
    for (const [projectId, repoIds] of repoIdsByProject) {
        const components = regroupComponentsByKind([...new Set(repoIds)], signalsById);
        componentsWritten += await repo.replaceComponents(userId, projectId, components);
        projectsRefreshed++;
    }
    return { projectsRefreshed, componentsWritten };
}
