/**
 * @format
 * Runtime public API of @tucaken/db: the connection client and (as they move
 * in) Postgres repository implementations. Types-only contracts are exported
 * separately from `@tucaken/db/contracts`. The db-migrate entrypoint lives in
 * `src/migrate/index.ts` and is not part of this barrel.
 */
export { createPool, poolConfigFromEnv, type PoolConfigInput } from './client/create-pool';
export { withUserRls } from './client/with-user-rls';
export { scopedRepository } from './client/scoped-repository';
export {
    withDbConnectRetry,
    isConnectionError,
    type DbConnectRetryOptions,
} from './client/withDbConnectRetry';
export { hydrateRdsEnv } from './client/hydrate-rds-env';

// Repositories and maintenance jobs moved from @tucaken/ai-shared (Task 7).
// The shared record model is imported per module: @tucaken/db/domain/<name>.
export * from './maintenance/backfillGithubRepoId';
export * from './maintenance/backfillOAuthTokenEnvelope';
export * from './maintenance/portfolioOwner';
export * from './maintenance/reconcileRepoName';
export * from './repositories/inputs/OntologyGapRecorder';
export * from './repositories/inputs/OntologyImportRunRepository';
export * from './repositories/inputs/OntologyImportSourceRepository';
export * from './repositories/inputs/OntologyReviewQueueRepository';
export * from './repositories/inputs/OntologySkippedImportRepository';
export * from './repositories/inputs/OntologyWriteRepository';
export * from './repositories/inputs/PgAliasProseSafeRepository';
export * from './repositories/inputs/PgCuratedTechnologyReader';
export * from './repositories/inputs/PgProjectContextReader';
export * from './repositories/inputs/RdsAiEvidenceRepository';
export * from './repositories/inputs/RdsAiTopicRepository';
export * from './repositories/inputs/RdsCareerHistoryReadRepository';
export * from './repositories/inputs/RdsDsaEvidenceRepository';
export * from './repositories/inputs/RdsDsaTopicRepository';
export * from './repositories/inputs/RdsDiagnosticInputsReadRepository';
export * from './repositories/inputs/RdsExperienceVectorStore';
export * from './repositories/inputs/RdsOAuthConnectionsRepository';
export * from './repositories/inputs/RdsProjectEvidenceRepository';
export * from './repositories/inputs/RdsProjectOntologyRepository';
export * from './repositories/inputs/RdsRepoActivityStore';
export * from './repositories/inputs/RdsRepoFileStateRepository';
export * from './repositories/inputs/RdsStagePrepOntologyRepository';
export * from './repositories/inputs/RdsSyncStateRepository';
export * from './repositories/inputs/RdsSystemDesignConcernRepository';
export * from './repositories/inputs/RdsVectorStore';
export * from './repositories/inputs/RepoFactsReadRepository';
export * from './repositories/inputs/RoleOntologyRepository';
export * from './repositories/inputs/PgSkillVectorRepository';
export * from './repositories/inputs/PgVectorSearchRepository';
export * from './repositories/inputs/SkillOntologyRepository';
export * from './repositories/inputs/SkillOntologyWriteRepository';
export * from './repositories/inputs/TechSkillMapRepository';
export * from './repositories/inputs/TechnologyCandidateRepository';
export * from './repositories/inputs/TechnologyEvidenceRepository';
export * from './repositories/inputs/TechnologyOntologyRepository';
export * from './repositories/inputs/TechnologyParityRunRepository';
export * from './repositories/inputs/croissant';
export * from './repositories/outputs/ArticleTopicCandidateRepository';
export * from './repositories/outputs/PgCaseStudyRepository';
export * from './repositories/outputs/PgClusteringRepository';
export * from './repositories/outputs/PgConfirmedProjectRepository';
export * from './repositories/outputs/PgEvidenceStampRepository';
export * from './repositories/outputs/PgSemanticCacheStore';
export * from './repositories/outputs/PgUsageRepository';
export * from './repositories/outputs/PgResumeImportRepository';
export * from './repositories/outputs/PgCareerEntryRepository';
export * from './repositories/outputs/PgExperienceEmbeddingRepository';
export * from './repositories/outputs/PgSearchCacheStore';
export * from './repositories/outputs/RdsStoryCandidateRepository';
export * from './repositories/outputs/RdsSystemTourRepository';
export * from './repositories/outputs/RdsUserProfileRollupRepository';
export type * from './contracts/inputs/ICareerHistoryReadRepository';
export type * from './contracts/inputs/IDiagnosticInputsReadRepository';
export type * from './contracts/inputs/IOAuthConnectionsRepository';
export type * from './contracts/inputs/ISyncStateRepository';
export type * from './contracts/inputs/project-context';
export type * from './contracts/inputs/project-ontology';
export type * from './contracts/inputs/stage-prep-evidence';
export type * from './contracts/inputs/stage-prep-topics';
export type * from './contracts/inputs/ontology-maintenance';
export type * from './contracts/inputs/IVectorStore';
export type * from './contracts/inputs/skill-vector';
export type * from './contracts/inputs/vector-search';
export type * from './contracts/outputs/IUserProfileRollupRepository';
export type * from './contracts/outputs/article-topic-candidates';
export type * from './contracts/outputs/case-study';
export type * from './contracts/outputs/clustering';
export type * from './contracts/outputs/confirmed-project';
export type * from './contracts/outputs/evidence-stamp';
export type * from './contracts/outputs/ontology-gap';
export type * from './contracts/outputs/semantic-cache';
export type * from './contracts/outputs/resume-import';
export type * from './contracts/outputs/story-candidates';
export type * from './contracts/outputs/system-tour';
export type * from './contracts/outputs/usage';

