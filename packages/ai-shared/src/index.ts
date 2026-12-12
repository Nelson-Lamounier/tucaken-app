/**
 * @format
 * Shared Module — Barrel Export
 *
 * Single entry point for all shared utilities, types, and metrics
 * used by the article pipeline, self-healing, and chatbot agents.
 *
 * Consumers import from this barrel rather than reaching into
 * individual files, keeping import paths shallow and manageable.
 *
 * @example
 * ```typescript
 * import { runAgent, parseJsonResponse } from '@tucaken/ai-shared';
 * import type { AgentConfig, PipelineContext } from '@tucaken/ai-shared';
 * ```
 */

// ─── Agent Runner ────────────────────────────────────────────────────────────
export {
    runAgent,
    setDefaultAgentInvocationSink,
    parseJsonResponse,
    AgentExecutionError,
} from '@tucaken/ai';

export type { RunAgentOptions } from '@tucaken/ai';

// ─── Base Agent Class ────────────────────────────────────────────────────────
export { BaseAgent } from '@tucaken/ai';

export type { BasePipelineContext } from '@tucaken/ai';

// ─── Observability (K8s + Lambda) ────────────────────────────────────────────
// Lazily-loaded so Lambdas don't pay for K8s-only deps (prom-client, pino,
// pyroscope) and K8s pods don't ship Lambda-only helpers unused.
export {
    bootstrapK8sObservability,
    pushFinalMetrics,
    jobLogger,
    activeTraceContext,
    currentTraceContext,
    withSpan,
    withWorkflowTrace,
    captureAwsClient,
    recordBedrockUsage,
    setBedrockMetricsRegistry,
} from './shims/observability/index.js';

export type {
    ObservabilityHandle,
    BootstrapOptions,
    JobLogger,
    WorkflowTrace,
    BedrockUsage,
    RecordBedrockUsageArgs,
} from './shims/observability/index.js';

// ─── Metrics & Cost Estimation ───────────────────────────────────────────────
export {
    estimateInvocationCost,
    StageTimer,
    emitPipelineMetrics,
    emitFailureMetrics,
} from '@tucaken/ai';

export type {
    TokenUsage,
    PipelineMetricsContext,
    StageDurations,
    FailureMetricsContext,
    FailureStage,
} from '@tucaken/ai';

// ─── Types ───────────────────────────────────────────────────────────────────
export type {
    // Pipeline context
    ArticleStatus,
    PipelineMode,
    ComplexityTier,
    PipelineContext,

    // Agent configuration
    AgentName,
    AgentConfig,
    AgentResult,

    // Research Agent
    ComplexitySignals,
    ComplexityAnalysis,
    KbPassage,
    OutlineSection,
    ResearchResult,
    EvidenceInventory,
    CitableLink,
    AvailableMetric,

    // SEO
    SuggestedReference,
    SeoResearch,

    // Writer Agent
    ShotListItem,
    ArticleMetadata,
    WriterResult,

    // QA Agent
    IssueSeverity,
    QaRecommendation,
    QaIssue,
    DimensionResult,
    QaValidationResult,

    // Article versioning
    ArticleVersionRecord,

    // Step Functions state shapes
    ResearchHandlerInput,
    WriterHandlerInput,
    QaHandlerInput,
    PipelineOutput,
} from '@tucaken/ai';

// ─── Structured Logger ───────────────────────────────────────────────────────
export { log, createLogger } from '@tucaken/platform';

export type { LogLevel, LogFunction } from '@tucaken/platform';

// ─── EMF Metric Emission ─────────────────────────────────────────────────────
export { emitEmfMetric } from '@tucaken/platform';

// ─── MCP HTTP Client ─────────────────────────────────────────────────────────
export { callMcpTool } from '@tucaken/platform';

export type { EmfMetricEntry } from '@tucaken/platform';

// ─── Strategist Pipeline Types ───────────────────────────────────────────────
export type {
    // Domain types
    InterviewStage,
    ApplicationStatus,
    FitRating,
    ApplicationRecommendation,
    SkillDepth,
    GapType,
    GapSeverity,

    // Structured Resume Data
    ResumeProfile,
    ResumeExperience,
    ResumeSkillCategory,
    ResumeEducation,
    ResumeCertification,
    ResumeProject,
    ResumeAchievement,
    StructuredResumeData,

    // Pipeline operation & context
    PipelineOperation,
    StrategistPipelineContext,

    // Research Agent
    VerifiedMatch,
    PartialMatch,
    SkillGap,
    JobRequirement,
    TechnologyInventory,
    ExperienceSignals,
    JdSignal,
    JdDimensionMix,
    ResearchMatching,
    StrategistResearchResult,
    KbRetrievalStats,
    KbRetrievalSource,

    // Skill Evidence Ledger
    EvidenceStatus,
    SkillEvidenceEntry,
    SkillEvidencePassage,
    SkillEvidenceLane,

    // Phase 0 Archetype Selection
    ArchetypeId,
    RoleArchetypeSelection,

    // Cover letter
    CoverLetterSignoff,
    CoverLetter,

    // Strategist Agent
    ResumeAdditionSuggestion,
    ResumeReframeSuggestion,
    ResumeEslCorrection,
    ResumeSuggestions,
    StrategistAnalysisResult,
    GapMitigation,

    // Interview Coach
    InterviewQuestion,
    DifficultQuestion,
    TechnicalPrepItem,
    QuestionToAsk,
    CoachingSection,
    PhoneScreenTalkingPoint,
    InterviewCoachResult,

    // DynamoDB Entity
    JobApplicationRecord,

    // Step Functions state shapes — Analysis Pipeline
    StrategistResearchHandlerInput,
    StrategistWriterHandlerInput,
    ResumeBuilderHandlerInput,
    ResumeBuilderHandlerOutput,
    StrategistAnalysisPersistInput,
    StrategistAnalysisPipelineOutput,

    // Resume Builder Agent (Phase 4b)
    TailoredResumeResult,

    // Step Functions state shapes — Coaching Pipeline
    StrategistCoachLoaderInput,
    StrategistCoachHandlerInput,
    StrategistCoachPipelineOutput,

    // Union output
    StrategistPipelineOutput,
} from '@tucaken/ai';

// ─── Repo Entities + GitHub Errors (contract shared outside ingestion) ──────
export * from '@tucaken/db/domain/repo-entities';
export { RepoNotFoundError, GitHubResponseShapeError } from '@tucaken/platform';

// ─── RDS pgvector (Vector Store) ─────────────────────────────────────────────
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
    IVectorStore,
    ISyncStateRepository,
    IEmbeddingProvider,
    IChunkEnricher,
    ChunkEnrichment,
    RdsClientConfig,
    BedrockChunkEnricherConfig,
    KbQualityFactor,
    KbQualityBreakdown,
    KbQualityResult,
    KbQualityInput,
    IRetrievalProbe,
    RetrievalProbeArgs,
    RetrievalBreakdown,
    RetrievalQuestionResult,
    RetrievalStatus,
    RankCandidate,
    ProfileAggInput,
    LanguageStat,
    TechStat,
    ActivityArcEntry,
    UserProfileRollup,
    UserProfileRollupResult,
    IUserProfileRollupRepository,
    MirrorJson,
    RevealJson,
    ArchetypeFit,
    SeniorityCall,
    DirectionJson,
    UnsupportedClaim,
    UndersoldStrength,
    ReconciliationJson,
    DiagnosticJson,
    RollupRow,
    ICareerHistoryReadRepository,
    ResumeForReconciliation,
    ResumeSkillGroup,
    ResumeExperienceEntry,
    ResumeProjectEntry,
    IDiagnosticInputsReadRepository,
    DiagnosticInputs,
    KbStats,
    ResumeEntryCounts,
    ComponentKey,
    ComponentSubScore,
    DiagnosticComputed,
    DiagnosticComputeInput,
} from './shims/rds/index.js';

export {
    RdsVectorStore,
    RdsExperienceVectorStore,
    RdsSyncStateRepository,
    TitanEmbeddingProvider,
    BedrockChunkEnricher,
    computeKbQuality,
    sampleChunks,
    matchRank,
    scoreRetrieval,
    buildRetrievalSuggestions,
    recordBedrockCost,
    computeCostCents,
    recordInvocationToRds,
    computeUserProfileRollup,
    RdsUserProfileRollupRepository,
    RdsCareerHistoryReadRepository,
    RdsDiagnosticInputsReadRepository,
    computeUserDiagnostic,
    WEIGHTS,
    KB_SCORE_THRESHOLD,
    RdsOAuthConnectionsRepository,
    RdsRepoActivityStore,
    RdsRepoFileStateRepository,
    reconcileRepoName,
} from './shims/rds/index.js';

export type { CostRecord, TitanCostContext } from './shims/rds/index.js';
export { summarizeSummaryCost } from './shims/rds/summary-cost.js';
export type { SummaryCostPass, SummaryCostSummary } from './shims/rds/summary-cost.js';
export type {
    IOAuthConnectionsRepository,
    OAuthConnection,
    NewOAuthConnection,
} from './shims/rds/index.js';

// Technology graph (Layer 1)
export { OntologyResolver, normalizeAlias } from './shims/rds/index.js';
export { SkillEmbeddingResolver, DEFAULT_SKILL_MATCH_THRESHOLD } from './shims/rds/index.js';
export type { SkillMatch } from './shims/rds/index.js';
export { PhraseSkillResolver } from './shims/rds/index.js';
export { canonicaliseSkills } from './shims/rds/index.js';
export { RdsOntologyGapRecorder, NullOntologyGapRecorder } from './shims/rds/index.js';
export type { IOntologyGapRecorder, OntologyGap, OntologyGapContext } from './shims/rds/index.js';
export { dedupeSkillCanonicals } from './shims/rds/index.js';
export { groupChunksByFile, assignSkillsToChunks } from './shims/rds/index.js';
export { tier1SkillsFromTech, TechSkillMapRepository } from './shims/rds/index.js';
export { packChunks } from './shims/rds/index.js';
export type { PackItem, ChunkPack } from './shims/rds/index.js';
export { buildCanonicalExtractionBody, parseCanonicalSkills } from './shims/rds/index.js';
export type { CanonicalSplit } from './shims/rds/index.js';
export type { FileEnrichUnit, SkillAssignment, SkillEvidence } from './shims/rds/index.js';
export type { DedupCandidate, DedupAction, DedupOptions } from './shims/rds/index.js';
export { SkillOntologyWriteRepository } from './shims/rds/index.js';
export { scoreSkillResolution } from './shims/rds/index.js';
export type { ResolutionOutcome, ResolutionScore } from './shims/rds/index.js';
export { backfillSkillEmbeddings } from './shims/rds/index.js';
export type { BackfillSkillEmbeddingsOptions } from './shims/rds/index.js';
export { TechnologyOntologyRepository }     from './shims/rds/index.js';
export type { TechTransferGroup, TransferTier } from './shims/rds/index.js';
export { SkillOntologyRepository }          from './shims/rds/index.js';
export type { RepoConceptRow }              from './shims/rds/index.js';
export { RepoFactsReadRepository }          from './shims/rds/index.js';
export type {
    RepoFactRow, RepoFactsPayload, RepoFactEntry, RepoFactConceptEntry,
} from './shims/rds/index.js';
export { TechnologyEvidenceRepository }     from './shims/rds/index.js';
export { TechnologyCandidateRepository }    from './shims/rds/index.js';
export { TechnologyParityRunRepository }    from './shims/rds/index.js';
export { ArticleTopicCandidateRepository }  from './shims/rds/index.js';
export { CONFIDENCE_BY_LAYER }             from './shims/rds/index.js';

// Runtime RDS credential hydration (SSM host + Secrets Manager password)
export { hydrateRdsEnv }                   from './shims/rds/index.js';
export type {
    SourceLayer, RawTechnologyEvidence, TechnologyEvidenceRow,
    OntologyRow, ParityRunRow, CandidateUpsertInput,
} from './shims/rds/index.js';
export type {
    ArticleTopicCandidate, ArticleTopicCandidateInput,
    ArticleTopicCandidateStatus, VerifiedMetric, EvidenceRef,
} from './shims/rds/index.js';

// Ontology import (Tier 2 importer)
export type {
    RawImportEntry, OntologyCategory, CategorizationResult, ImportRunCounts,
} from './shims/rds/index.js';
export { ONTOLOGY_CATEGORIES } from './shims/rds/index.js';
export { OntologyImportRunRepository }    from './shims/rds/index.js';
export { OntologyImportSourceRepository } from './shims/rds/index.js';
export { OntologyWriteRepository }        from './shims/rds/index.js';
export { OntologyReviewQueueRepository }   from './shims/rds/index.js';
export { OntologySkippedImportRepository } from './shims/rds/index.js';
export type {
    OntologyReviewQueueInput,
    OntologySkippedImportInput,
} from './shims/rds/index.js';

// ─── Crypto (KMS Envelope Encryption) ────────────────────────────────────────
export { createKmsEnvelope, KmsEnvelopeError } from '@tucaken/platform';
export type { KmsEnvelope, EncryptedPayload } from '@tucaken/platform';

// ─── GitHub App Helpers ──────────────────────────────────────────────────────
export { signGitHubAppJwt, GitHubAppJwtError, verifyWebhookSignature } from '@tucaken/platform';
export type { AppJwtOptions } from '@tucaken/platform';

// ─── Retrieval (Reranking + pgvector) ────────────────────────────────────────
export type {
    IReranker,
    RerankCandidate,
    RerankResult,
    RerankOptions,
    BedrockRerankerConfig,
    RetrievedPassage,
    RetrieveOptions,
} from './shims/retrieval/index.js';

export { BedrockReranker, PgVectorRetriever } from './shims/retrieval/index.js';

// ─── Security (Input/Output Sanitisation + PII Scrubbing) ────────────────────
// Single source of truth — re-export the security barrel rather than
// re-listing every symbol (kept these two lists in lockstep otherwise).
export {
    InputSanitiser,
    InputSanitisationError,
    OutputSanitiser,
    PiiScrubber,
    RegexPiiDetector,
    ComprehendPiiDetector,
    DEFAULT_REDACTION_POLICY,
} from '@tucaken/platform';
export type {
    InputSanitiserConfig,
    OutputSanitiserConfig,
    InputPattern,
    OutputRedactionRule,
    PiiPattern,
    SanitiseInputResult,
    SanitisationResult,
    PiiScrubberConfig,
    PiiScrubResult,
    IPiiDetector,
    PiiSpan,
    PiiType,
    RedactionPolicy,
} from '@tucaken/platform';

// ─── Chatbot utilities ────────────────────────────────────────────────────────
export { buildChatContext, expandQuery, CHATBOT_SYSTEM_PROMPT, recordZeroResultRetrieval } from '@tucaken/ai';
export type { Metric, ChatbotResponse, ZeroResultRetrievalParams } from '@tucaken/ai';

// ─── Grounding (Answer Self-Correction / Verification) ───────────────────────
export { DEFAULT_GROUNDING_FALLBACK } from '@tucaken/ai';
export { BedrockGroundingVerifier, BedrockProseLinter } from './shims/verifiers.js';
export type { BedrockGroundingVerifierConfig, GroundingCostContext, ProseLinterCostContext } from './shims/verifiers.js';
export type {
    GroundingInput,
    GroundingMode,
    GroundingResult,
    IGroundingVerifier,
} from '@tucaken/ai';

// ─── Prose Quality (stop-slop linter, flag mode) ─────────────────────────────
export {
    PROSE_PASS_THRESHOLD,
    normalizeProse,
} from '@tucaken/ai';
export type {
    BedrockProseLinterConfig,
    IProseLinter,
    ProseIssue,
    ProseLinterMode,
    ProseQualityInput,
    ProseQualityResult,
    ProseRegister,
    ProseScore,
    ProseSection,
} from '@tucaken/ai';

// ─── Cache (Semantic Response Cache + Redis Read Cache) ──────────────────────
export { PgSemanticCache } from './shims/cache/index.js';
export { RedisExactCache } from './shims/cache/index.js';
export type {
    ISemanticCache,
    SemanticCacheConfig,
    SemanticCacheGetInput,
    SemanticCacheGetResult,
    SemanticCachePutInput,
    SemanticCacheInvalidateInput,
    RedisExactCacheOptions,
} from './shims/cache/index.js';

export {
    RedisReadCache,
    resolveRedisCacheConfig,
    createRedisCacheClient,
    projectCaseStudyKey,
    projectOwnerPublicListKey,
} from './shims/cache/index.js';
export type { RedisCacheConfig, RedisLike, CacheMetrics } from './shims/cache/index.js';

// ─── Feature Flags (app_config-backed) ───────────────────────────────────────
export {
    isFeatureEnabled,
    clearFeatureFlagCache,
    upsertFeatureFlag,
} from './shims/config/feature-flags.js';

// ─── Projects domain (multi-repo case-study) ─────────────────────────────────
export {
    PROJECT_COMPONENT_KINDS,
    ProjectComponentKindSchema,
    ClusteringComponentSchema,
    ClusteringProposalSchema,
    ClusteringResultSchema,
    buildClusteringSignals,
    extractNamingPrefixes,
    extractSharedTechStack,
    extractSharedTopics,
    extractEmbeddingPairs,
    serialiseSignalsForPrompt,
    bedrockClusteringAgent,
    loadRepoDigests,
    loadDescriptionEmbeddings,
    persistClusteringResult,
    runClusteringOrchestration,
    // Case study (Phase 2B)
    SourceSignalSchema,
    CaseStudySchema,
    PROJECT_TYPES,
    PROJECT_STATUS,
    RESUME_BULLET_ANGLES,
    STACK_CATEGORIES,
    TEST_COVERAGE_SIGNALS,
    CI_MATURITY,
    DOC_DENSITY,
    computeContentHash,
    mergeGroundingResult,
    flattenSignalToContext,
    bedrockCaseStudyAgent,
    loadCaseStudyContext,
    persistCaseStudy,
    runCaseStudyOrchestration,
    // Incremental refine eval (CLAUDE.md §5)
    runRefineGraders,
    gradeNewRepoCoverage,
    gradeNoDuplicates,
    gradeCaps,
    gradePriorContinuity,
    // System tour (S7)
    SystemTourSchema,
    bedrockSystemTourAgent,
    buildSystemTourSystemPrompt,
    parseSystemTourResponse,
    RdsSystemTourRepository,
    runSystemTour,
    computeCaseStudyHash,
    semanticTourCache,
} from './shims/projects/index.js';
export type {
    ProjectComponentKind,
    ClusteringComponent,
    ClusteringProposal,
    ClusteringResult,
    ClusteringSignals,
    RepoClusteringDigest,
    DescriptionEmbedding,
    ClusteringAgent,
    PersistClusteringInput,
    PersistClusteringSummary,
    RunClusteringInput,
    RunClusteringOutput,
    // Case study (Phase 2B)
    SourceSignal,
    CaseStudy,
    PriorCaseStudy,
    RefineGradeInput,
    RefineGradeResult,
    RefineGradeReport,
    CaseStudyContext,
    StackItem,
    Decision,
    Highlight,
    Challenge,
    ResumeBulletSet,
    DepthMarkers,
    Architecture,
    CaseStudyAgent,
    CaseStudyCommit,
    CaseStudyPullRequest,
    CommitLoader,
    PullRequestLoader,
    LoadCaseStudyContextResult,
    PersistCaseStudyInput,
    PersistCaseStudySummary,
    RunCaseStudyInput,
    RunCaseStudyOutput,
    // System tour (S7)
    SystemTour,
    SystemTourAgent,
    RunSystemTourInput,
    RunSystemTourOutput,
    SystemTourAgentLike,
    SystemTourCache,
} from './shims/projects/index.js';
export * from './shims/stage-prep/index.js';
export { RdsStagePrepOntologyRepository } from '@tucaken/db';
export { RdsSystemDesignConcernRepository } from '@tucaken/db';

// ─── Role Ontology ────────────────────────────────────────────────────────────
export { RoleOntologyRepository } from '@tucaken/db';
export type { RoleFamily, RoleClass, RoleCandidateType, RoleLearningCandidate, NewFamily, CompanyType } from '@tucaken/db/domain/role-ontology';

export {
    stampUserEvidenceMetadata,
    buildEvidenceStamp,
    deriveRepoSignals,
    deriveEvidenceTopology,
} from './shims/projects/index.js';
export type { EvidenceStamp, RepoSignals } from './shims/projects/index.js';

// Code-grounded project component kinds + confirmed-project refresh.
export {
    classifyComponentKind,
    componentNameFor,
    regroupComponentsByKind,
    applyGroundedComponentKinds,
    loadRepoRoleSignals,
    extractRoleSignals,
    recomputeConfirmedProjectComponents,
} from './shims/projects/index.js';
export type { RepoRoleSignals, ConfirmedRefreshSummary } from './shims/projects/index.js';

// ─── SBOM / supply-chain (CycloneDX 1.6 + Package URL) ──────────────────────
export { toPurl } from '@tucaken/platform';
export type { PurlInput } from '@tucaken/platform';
export { buildCycloneDxBom, technologyEvidenceToComponents, preferSpecificPurls } from '@tucaken/platform';
export type { SbomComponent, CycloneDxBom, BomMeta, EvidenceComponentInput } from '@tucaken/platform';
export { buildCroissant } from '@tucaken/db';
export type { CroissantDataset, CroissantInput } from '@tucaken/db';
export { resolvePortfolioOwnerId } from './shims/rds/index.js';
export { withUserRls } from './shims/rds/index.js';
