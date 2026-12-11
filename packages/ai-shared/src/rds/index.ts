/**
 * @format
 * RDS pgvector — Public API
 *
 * Consumers import from this barrel — never from sub-paths.
 *
 * Structure:
 *   types        — pure domain value types
 *   interfaces   — contracts (IVectorStore, ISyncStateRepository, IEmbeddingProvider)
 *   implementations — concrete AWS-backed classes (Aurora, Titan)
 *
 * IngestionPipeline itself lives in applications/ingestion/src/knowledge/ —
 * this barrel only exports the interfaces/helpers it consumes.
 */

// Domain types
export type {
    RawChunk,
    DocumentChunk,
    UpsertBatchResult,
    ChunkIdentity,
    HashCheckResult,
    SimilarityResult,
    QueryParams,
    RetrievalPrefilter,
    RepoSyncState,
    SyncStatus,
    IngestionReport,
} from '@tucaken/db/domain/rds-types';

// Interfaces
export type { IVectorStore }          from '@tucaken/db';
export type { ISyncStateRepository }  from '@tucaken/db';
export type { IEmbeddingProvider }    from './interfaces/IEmbeddingProvider.js';
export type { IChunkEnricher, ChunkEnrichment } from './interfaces/IChunkEnricher.js';

// Implementations
export { RdsVectorStore }            from '@tucaken/db';
export type { RdsClientConfig }      from '@tucaken/db';
export { RdsExperienceVectorStore }  from '@tucaken/db';
export { RdsSyncStateRepository }    from '@tucaken/db';
export { TitanEmbeddingProvider }    from './implementations/TitanEmbeddingProvider.js';
export type { TitanCostContext }     from './implementations/TitanEmbeddingProvider.js';
export { BedrockChunkEnricher }      from './implementations/BedrockChunkEnricher.js';
export type { BedrockChunkEnricherConfig } from './implementations/BedrockChunkEnricher.js';

// Runtime credential hydration — SSM host + Secrets Manager password
export { hydrateRdsEnv }             from '@tucaken/db';

// Quality
export { computeKbQuality } from './quality/computeKbQuality.js';
export type {
    KbQualityFactor,
    KbQualityBreakdown,
    KbQualityResult,
    KbQualityInput,
} from './quality/computeKbQuality.js';

// Profile
export { computeUserProfileRollup } from './profile/computeUserProfileRollup.js';
export type {
    ProfileAggInput,
    LanguageStat,
    TechStat,
    ActivityArcEntry,
    UserProfileRollup,
    UserProfileRollupResult,
} from './profile/computeUserProfileRollup.js';

export type { IUserProfileRollupRepository, MirrorJson, RevealJson, ArchetypeFit, SeniorityCall, DirectionJson, UnsupportedClaim, UndersoldStrength, ReconciliationJson, DiagnosticJson, RollupRow } from '@tucaken/db';
export { RdsUserProfileRollupRepository } from '@tucaken/db';

export type { ICareerHistoryReadRepository, ResumeForReconciliation, ResumeSkillGroup, ResumeExperienceEntry, ResumeProjectEntry } from '@tucaken/db';
export { RdsCareerHistoryReadRepository } from '@tucaken/db';

export type { IDiagnosticInputsReadRepository, DiagnosticInputs, KbStats, ResumeEntryCounts } from '@tucaken/db';
export { RdsDiagnosticInputsReadRepository } from '@tucaken/db';

export type { IOAuthConnectionsRepository, OAuthConnection, NewOAuthConnection } from '@tucaken/db';
export { RdsOAuthConnectionsRepository } from '@tucaken/db';

export { RdsRepoActivityStore } from '@tucaken/db';
export { RdsRepoFileStateRepository } from '@tucaken/db';

// Rename self-heal — re-stamp the denormalised repo_full_name label everywhere
// from the immutable github_repo_id (twin of the admin-api reconcile).
export { reconcileRepoName } from '@tucaken/db';

// Diagnostic (pure deterministic formula)
export { computeUserDiagnostic, WEIGHTS, KB_SCORE_THRESHOLD } from './diagnostic/computeUserDiagnostic.js';
export type {
    ComponentKey,
    ComponentSubScore,
    DiagnosticComputed,
    DiagnosticComputeInput,
} from './diagnostic/computeUserDiagnostic.js';

export type {
    IRetrievalProbe,
    RetrievalProbeArgs,
    RetrievalBreakdown,
    RetrievalQuestionResult,
    RetrievalStatus,
    RankCandidate,
} from './quality/retrievalProbe.js';
export {
    sampleChunks,
    matchRank,
    scoreRetrieval,
    buildRetrievalSuggestions,
} from './quality/retrievalProbe.js';

// Bedrock cost tracking
export { recordBedrockCost, computeCostCents, recordInvocationToRds } from './bedrock-cost.js';
export type { CostRecord } from './bedrock-cost.js';

// Technology graph (Layer 1)
export { OntologyResolver, normalizeAlias } from './ontology/OntologyResolver.js';
export { SkillEmbeddingResolver, DEFAULT_SKILL_MATCH_THRESHOLD } from './ontology/SkillEmbeddingResolver.js';
export type { SkillMatch } from './ontology/SkillEmbeddingResolver.js';
export { PhraseSkillResolver } from './ontology/PhraseSkillResolver.js';
export { canonicaliseSkills } from './ontology/canonicaliseSkills.js';
export { RdsOntologyGapRecorder, NullOntologyGapRecorder } from '@tucaken/db';
export type { IOntologyGapRecorder, OntologyGap, OntologyGapContext } from '@tucaken/db';
export { dedupeSkillCanonicals } from './ontology/dedupeSkillCanonicals.js';
export type { DedupCandidate, DedupAction, DedupOptions } from './ontology/dedupeSkillCanonicals.js';
export { groupChunksByFile } from './enrichment/groupChunksByFile.js';
export type { FileEnrichUnit } from './enrichment/groupChunksByFile.js';
export { assignSkillsToChunks } from './enrichment/assignSkillsToChunks.js';
export type { SkillAssignment, SkillEvidence } from './enrichment/assignSkillsToChunks.js';
export { tier1SkillsFromTech } from './enrichment/tier1-skill-rules.js';
export { TechSkillMapRepository } from '@tucaken/db';
export { packChunks } from './enrichment/packChunks.js';
export type { PackItem, ChunkPack } from './enrichment/packChunks.js';
export { buildCanonicalExtractionBody, parseCanonicalSkills } from './implementations/canonicalVocabExtraction.js';
export type { CanonicalSplit } from './implementations/canonicalVocabExtraction.js';
export { SkillOntologyWriteRepository } from '@tucaken/db';
export { scoreSkillResolution } from './ontology/evaluateSkillResolution.js';
export type { ResolutionOutcome, ResolutionScore } from './ontology/evaluateSkillResolution.js';
export { backfillSkillEmbeddings } from './ontology/backfillSkillEmbeddings.js';
export type { BackfillSkillEmbeddingsOptions } from './ontology/backfillSkillEmbeddings.js';
export { TechnologyOntologyRepository }     from '@tucaken/db';
export type { TechTransferGroup, TransferTier } from '@tucaken/db';
export { SkillOntologyRepository }          from '@tucaken/db';
export type { RepoConceptRow }              from '@tucaken/db';
export { RepoFactsReadRepository }          from '@tucaken/db';
export type {
    RepoFactRow, RepoFactsPayload, RepoFactEntry, RepoFactConceptEntry,
} from '@tucaken/db';
export { TechnologyEvidenceRepository }     from '@tucaken/db';
export { TechnologyCandidateRepository }    from '@tucaken/db';
export { TechnologyParityRunRepository }    from '@tucaken/db';
export { ArticleTopicCandidateRepository }  from '@tucaken/db';
export type {
    ArticleTopicCandidate,
    ArticleTopicCandidateInput,
    ArticleTopicCandidateStatus,
    VerifiedMetric,
    EvidenceRef,
} from '@tucaken/db';
export type {
    SourceLayer, RawTechnologyEvidence, TechnologyEvidenceRow,
    OntologyRow, ParityRunRow,
} from '@tucaken/db/domain/techgraph';
export { CONFIDENCE_BY_LAYER } from '@tucaken/db/domain/techgraph';
export type { CandidateUpsertInput } from '@tucaken/db';

// Ontology import (Tier 2 importer)
export type {
    RawImportEntry, OntologyCategory, CategorizationResult, ImportRunCounts,
} from '@tucaken/db/domain/ontology-import';
export { ONTOLOGY_CATEGORIES } from '@tucaken/db/domain/ontology-import';
export { OntologyImportRunRepository }    from '@tucaken/db';
export { OntologyImportSourceRepository } from '@tucaken/db';
export { OntologyWriteRepository }        from '@tucaken/db';
export { OntologyReviewQueueRepository }    from '@tucaken/db';
export type { OntologyReviewQueueInput }    from '@tucaken/db';
export { OntologySkippedImportRepository }  from '@tucaken/db';
export type { OntologySkippedImportInput }  from '@tucaken/db';

export { resolvePortfolioOwnerId } from '@tucaken/db';

// RLS demoting transaction helper — the canonical BEGIN / SET LOCAL ROLE /
// set_config / COMMIT ritual, the only implementation in the repo.
export { withUserRls } from '@tucaken/db';
