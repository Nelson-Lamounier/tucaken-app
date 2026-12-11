/**
 * @format
 * One System Tour per project (`project_system_tours`, project_id UNIQUE),
 * stored as JSONB with the case-study content hash used for idempotency.
 * Generic over the tour payload: its shape belongs to the AI layer.
 */
export interface ISystemTourRepository<TTour = unknown> {
    /** Insert-or-replace the project's tour; bumps `generated_at`. */
    upsert(userId: string, projectId: string, tour: TTour, contentHash: string): Promise<void>;
    /** The user's tour for a project, or null when none exists. */
    getForProject(userId: string, projectId: string): Promise<TTour | null>;
}
