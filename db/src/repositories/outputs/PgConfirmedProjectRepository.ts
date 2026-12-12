/**
 * @format
 * Postgres implementation of `IConfirmedProjectRepository` (SQL moved
 * verbatim from ai-shared `projects/grounding/confirmed-project-refresh.ts`).
 * Bound to the caller's `PoolClient`: it runs inside their transaction and
 * never begins or commits one itself.
 */
import type { PoolClient } from 'pg';

import type { ClusteringComponentWrite } from '../../contracts/outputs/clustering';
import type { IConfirmedProjectRepository } from '../../contracts/outputs/confirmed-project';

export class PgConfirmedProjectRepository implements IConfirmedProjectRepository {
    constructor(private readonly client: PoolClient) {}

    async loadConfirmedProjectRepoIds(userId: string, projectId?: string): Promise<Map<string, string[]>> {
        // Scope to one project when given (e.g. a single-project regenerate), else
        // every confirmed project for the user.
        const params: unknown[] = [userId];
        let scope = '';
        if (projectId) {
            params.push(projectId);
            scope = ` AND p.id = $${params.length}`;
        }
        const links = await this.client.query<{ project_id: string; repository_id: string }>(
            `SELECT p.id AS project_id, pr.repository_id
               FROM projects p
               JOIN project_components pc  ON pc.project_id = p.id
               JOIN project_repositories pr ON pr.project_component_id = pc.id
              WHERE p.user_id = $1 AND p.is_user_confirmed = TRUE${scope}`,
            params,
        );

        const repoIdsByProject = new Map<string, string[]>();
        for (const row of links.rows) {
            const ids = repoIdsByProject.get(row.project_id) ?? [];
            ids.push(row.repository_id);
            repoIdsByProject.set(row.project_id, ids);
        }
        return repoIdsByProject;
    }

    async replaceComponents(
        userId: string,
        projectId: string,
        components: readonly ClusteringComponentWrite[],
    ): Promise<number> {
        // Replace the component layer only (links cleared first, then components).
        await this.client.query(
            `DELETE FROM project_repositories
              WHERE user_id = $1
                AND project_component_id IN (SELECT id FROM project_components WHERE project_id = $2)`,
            [userId, projectId],
        );
        await this.client.query(`DELETE FROM project_components WHERE user_id = $1 AND project_id = $2`, [userId, projectId]);

        let orderIndex = 0;
        for (const c of components) {
            const inserted = await this.client.query<{ id: string }>(
                `INSERT INTO project_components (user_id, project_id, name, kind, order_index)
                 VALUES ($1, $2, $3, $4, $5) RETURNING id`,
                [userId, projectId, c.name, c.kind, orderIndex++],
            );
            const componentId = inserted.rows[0].id;
            for (const repoId of c.repositoryIds) {
                await this.client.query(
                    `INSERT INTO project_repositories (user_id, project_component_id, repository_id, subpath)
                     VALUES ($1, $2, $3, '') ON CONFLICT DO NOTHING`,
                    [userId, componentId, repoId],
                );
            }
        }
        return components.length;
    }
}
