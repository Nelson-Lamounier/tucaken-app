/**
 * @format
 * Postgres implementation of `IClusteringRepository` (moved verbatim from
 * ai-shared `projects/clustering/clustering-persistence.ts`).
 *
 * Rules enforced here:
 *
 *   - Never overwrite confirmed projects. Any repository already linked to
 *     a `projects` row with `is_user_confirmed=true` is skipped — that
 *     repo's confirmed grouping wins until the user dismisses it.
 *   - This user's unconfirmed multi-repo AI proposals from a prior run are
 *     deleted first (components + links cascade), so the review UI only
 *     sees current suggestions.
 *   - Per-user slugs come from the proposal name; on collision we append
 *     a short hex suffix from the new project id so the unique constraint
 *     never trips.
 *
 * All writes happen inside a single transaction. RLS is bypassed by the
 * connecting role; the worker is trusted because it runs as a job, not
 * from a user request.
 */
import type { PoolClient } from 'pg';

import type {
    ClusteringComponentWrite,
    ClusteringProposalWrite,
    ClusteringWrite,
    ClusteringWriteSummary,
    IClusteringRepository,
} from '../../contracts/outputs/clustering';

interface ProposalCounts {
    readonly components: number;
    readonly links: number;
}

const slugify = (input: string): string =>
    input
        .toLowerCase()
        .replace(/[^a-z0-9]+/g, '-')
        .replace(/^-+|-+$/g, '')
        .slice(0, 80) || 'project';

/** Drop repos already in a confirmed project, then components left empty. */
const withoutConfirmedRepos = (
    proposal: ClusteringProposalWrite,
    confirmedRepoIds: ReadonlySet<string>,
): ClusteringComponentWrite[] =>
    proposal.components
        .map((c) => ({ ...c, repositoryIds: c.repositoryIds.filter((id) => !confirmedRepoIds.has(id)) }))
        .filter((c) => c.repositoryIds.length > 0);

export class PgClusteringRepository implements IClusteringRepository {
    constructor(private readonly client: PoolClient) {}

    async persistProposals(write: ClusteringWrite): Promise<ClusteringWriteSummary> {
        await this.client.query('BEGIN');
        try {
            const summary = await this.applyProposals(write);
            await this.client.query('COMMIT');
            return summary;
        } catch (err) {
            await this.client.query('ROLLBACK');
            throw err;
        }
    }

    private async applyProposals(write: ClusteringWrite): Promise<ClusteringWriteSummary> {
        const confirmedRepoIds = await this.fetchConfirmedRepoIds(write.userId);
        const priorProposalsCleared = await this.clearPriorProposals(write.userId);

        let proposalsInserted  = 0;
        let proposalsSkipped   = 0;
        let componentsInserted = 0;
        let linksInserted      = 0;

        for (const proposal of write.proposals) {
            const components = withoutConfirmedRepos(proposal, confirmedRepoIds);
            const remainingRepoCount = components.reduce((n, c) => n + c.repositoryIds.length, 0);
            if (remainingRepoCount < 2) {
                proposalsSkipped++;
                continue;
            }
            const counts = await this.insertProposal(write, { ...proposal, components });
            proposalsInserted++;
            componentsInserted += counts.components;
            linksInserted += counts.links;
        }

        return { proposalsInserted, componentsInserted, linksInserted, proposalsSkipped, priorProposalsCleared };
    }

    private async fetchConfirmedRepoIds(userId: string): Promise<Set<string>> {
        const r = await this.client.query<{ repository_id: string }>(
            `SELECT DISTINCT pr.repository_id
             FROM project_repositories pr
             JOIN projects p ON p.id = (
                 SELECT project_id FROM project_components WHERE id = pr.project_component_id
             )
             WHERE p.user_id = $1 AND p.is_user_confirmed = TRUE`,
            [userId],
        );
        return new Set(r.rows.map((row) => row.repository_id));
    }

    /** Returns the number of prior proposals cleared. */
    private async clearPriorProposals(userId: string): Promise<number> {
        const r = await this.client.query(
            `DELETE FROM projects
             WHERE user_id = $1
               AND is_ai_suggested = TRUE
               AND is_user_confirmed = FALSE
               AND shape <> 'single_repo'`,
            [userId],
        );
        return r.rowCount ?? 0;
    }

    private async uniqueSlugForUser(userId: string, candidate: string, fallbackProjectId: string): Promise<string> {
        const r = await this.client.query<{ exists: boolean }>(
            `SELECT EXISTS (SELECT 1 FROM projects WHERE user_id = $1 AND slug = $2) AS exists`,
            [userId, candidate],
        );
        if (!r.rows[0].exists) return candidate;
        const suffix = fallbackProjectId.replace(/-/g, '').slice(0, 6);
        return `${candidate}-${suffix}`.slice(0, 90);
    }

    private async insertProposal(write: ClusteringWrite, proposal: ClusteringProposalWrite): Promise<ProposalCounts> {
        const { userId, pipelineRunId } = write;
        const projectId = (await this.client.query<{ id: string }>(
            `SELECT gen_random_uuid() AS id`,
        )).rows[0].id;
        const slug = await this.uniqueSlugForUser(userId, slugify(proposal.name), projectId);

        await this.client.query(
            `INSERT INTO projects (
                id, user_id, slug, name, shape, is_ai_suggested, is_user_confirmed,
                status, role_exhibited, visibility,
                proposal_pipeline_run_id, proposal_reasoning, proposal_confidence
             )
             VALUES ($1, $2, $3, $4, 'multi_repo', TRUE, FALSE,
                     'active', 'sole_builder', 'private',
                     $5, $6, $7)`,
            [
                projectId, userId, slug, proposal.name,
                pipelineRunId, proposal.reasoning, proposal.confidence,
            ],
        );

        let links = 0;
        for (let i = 0; i < proposal.components.length; i++) {
            const c = proposal.components[i];
            const componentId = (await this.client.query<{ id: string }>(
                `INSERT INTO project_components (user_id, project_id, name, kind, order_index)
                 VALUES ($1, $2, $3, $4, $5)
                 RETURNING id`,
                [userId, projectId, c.name, c.kind, i],
            )).rows[0].id;
            links += await this.linkRepositories(userId, componentId, c.repositoryIds);
        }
        return { components: proposal.components.length, links };
    }

    private async linkRepositories(userId: string, componentId: string, repositoryIds: readonly string[]): Promise<number> {
        let linked = 0;
        for (const repositoryId of repositoryIds) {
            const r = await this.client.query(
                `INSERT INTO project_repositories (user_id, project_component_id, repository_id, subpath)
                 VALUES ($1, $2, $3, '')
                 ON CONFLICT (project_component_id, repository_id, subpath) DO NOTHING`,
                [userId, componentId, repositoryId],
            );
            linked += r.rowCount ?? 0;
        }
        return linked;
    }
}
