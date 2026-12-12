/**
 * @format
 * Rewrite of a user-confirmed project's component layer. The grouping
 * (which repos belong to the project) is preserved; components and their
 * repo links are replaced in the caller's transaction.
 */
import type { ClusteringComponentWrite } from './clustering';

export interface IConfirmedProjectRepository {
    /** Repo ids per confirmed project of the user; one project when scoped. */
    loadConfirmedProjectRepoIds(userId: string, projectId?: string): Promise<Map<string, string[]>>;
    /** Delete the project's components + links, insert these in order; returns components written. */
    replaceComponents(
        userId: string,
        projectId: string,
        components: readonly ClusteringComponentWrite[],
    ): Promise<number>;
}
