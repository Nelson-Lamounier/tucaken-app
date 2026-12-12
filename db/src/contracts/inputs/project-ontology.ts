/**
 * @format
 * Project archetypes and per-stage overlays (reference data, not
 * user-scoped). Implemented by `RdsProjectOntologyRepository`.
 */
import type { ArchetypeDef, StageId, StageOverlay } from '../../domain/archetype-types';

export interface IProjectOntologyReader {
    getArchetype(id: string): Promise<ArchetypeDef | null>;
    listArchetypes(): Promise<ArchetypeDef[]>;
    getStageOverlay(archetypeId: string, stage: StageId): Promise<StageOverlay | null>;
}
