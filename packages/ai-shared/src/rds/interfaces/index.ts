/**
 * @format
 * RDS Interfaces — Barrel Export
 */

export type { IVectorStore } from '@tucaken/db';
export type { ISyncStateRepository } from '@tucaken/db';
export type { IEmbeddingProvider } from './IEmbeddingProvider.js';
export type { IChunkEnricher, ChunkEnrichment } from './IChunkEnricher.js';
export type { IUserProfileRollupRepository, MirrorJson, RevealJson, ArchetypeFit, SeniorityCall, DirectionJson, UnsupportedClaim, UndersoldStrength, ReconciliationJson, DiagnosticJson, RollupRow } from '@tucaken/db';
export type { ICareerHistoryReadRepository, ResumeForReconciliation, ResumeSkillGroup, ResumeExperienceEntry, ResumeProjectEntry } from '@tucaken/db';
export type { IDiagnosticInputsReadRepository, DiagnosticInputs, KbStats, ResumeEntryCounts } from '@tucaken/db';
export type { IOAuthConnectionsRepository, OAuthConnection, NewOAuthConnection } from '@tucaken/db';
