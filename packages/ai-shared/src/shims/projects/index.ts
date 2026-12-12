/**
 * @format
 * Barrel for the Projects multi-repo domain helpers — clustering today,
 * case-study generation in a follow-on PR.
 */
export {
    PROJECT_COMPONENT_KINDS,
    ProjectComponentKindSchema,
    ClusteringComponentSchema,
    ClusteringProposalSchema,
    ClusteringResultSchema,
} from '@tucaken/ai';
export type {
    ProjectComponentKind,
    ClusteringComponent,
    ClusteringProposal,
    ClusteringResult,
    ClusteringSignals,
    RepoClusteringDigest,
} from '@tucaken/ai';

export {
    buildClusteringSignals,
    extractNamingPrefixes,
    extractSharedTechStack,
    extractSharedTopics,
    extractEmbeddingPairs,
    serialiseSignalsForPrompt,
} from '@tucaken/ai';
export type { DescriptionEmbedding } from '@tucaken/ai';

export {
    bedrockClusteringAgent,
} from '@tucaken/ai';
export type { ClusteringAgent } from '@tucaken/ai';

export {
    loadRepoDigests,
    loadDescriptionEmbeddings,
} from './pool.js';

export {
    persistClusteringResult,
} from './pool.js';
export type {
    PersistClusteringInput,
    PersistClusteringSummary,
} from '@tucaken/ai';

export {
    runClusteringOrchestration,
} from './pool.js';
export type {
    RunClusteringInput,
    RunClusteringOutput,
} from '@tucaken/ai';

// Code-grounded component kinds (replaces md-based LLM guessing of repo role).
export { classifyComponentKind, componentNameFor } from '@tucaken/ai';
export type { RepoRoleSignals } from '@tucaken/ai';
export { regroupComponentsByKind, applyGroundedComponentKinds } from '@tucaken/ai';
export { extractRoleSignals } from '@tucaken/ai';
export { loadRepoRoleSignals, recomputeConfirmedProjectComponents } from './pool.js';
export type { ConfirmedRefreshSummary } from '@tucaken/ai';

// ─── Case study (Phase 2B) ──────────────────────────────────────────────────
export {
    SourceSignalSchema,
    CaseStudySchema,
    ArchitectureSchema,
    PROJECT_TYPES,
    PROJECT_STATUS,
    RESUME_BULLET_ANGLES,
    STACK_CATEGORIES,
    TEST_COVERAGE_SIGNALS,
    CI_MATURITY,
    DOC_DENSITY,
} from '@tucaken/ai';
export type {
    SourceSignal,
    CaseStudy,
    PriorCaseStudy,
    CaseStudyContext,
    StackItem,
    Decision,
    Highlight,
    Challenge,
    ResumeBulletSet,
    DepthMarkers,
    Architecture,
} from '@tucaken/ai';

export {
    computeContentHash,
    mergeGroundingResult,
    flattenSignalToContext,
} from '@tucaken/ai';

export { bedrockCaseStudyAgent } from '@tucaken/ai';
export type { CaseStudyAgent } from '@tucaken/ai';

export { loadCaseStudyContext } from './pool.js';
export type {
    CaseStudyCommit,
    CaseStudyPullRequest,
    CommitLoader,
    PullRequestLoader,
    LoadCaseStudyContextResult,
} from '@tucaken/ai';

export { persistCaseStudy } from './pool.js';
export type {
    PersistCaseStudyInput,
    PersistCaseStudySummary,
} from '@tucaken/ai';

export { runCaseStudyOrchestration } from './pool.js';
export type {
    RunCaseStudyInput,
    RunCaseStudyOutput,
} from '@tucaken/ai';

export { underrepresentedRepos, scopeEvidenceToRepos, buildCandidatesFromCaseStudy } from '@tucaken/ai';
export { reconstructPriorCaseStudy, deriveArticleCandidates } from './pool.js';
export type { DiscoverySource, DeriveCandidatesInput } from '@tucaken/ai';
export {
    runRefineGraders,
    gradeNewRepoCoverage,
    gradeNoDuplicates,
    gradeCaps,
    gradePriorContinuity,
} from '@tucaken/ai';
export type {
    RefineGradeInput,
    RefineGradeResult,
    RefineGradeReport,
} from '@tucaken/ai';

// ─── System tour (S7a) ──────────────────────────────────────────────────────
export { SystemTourSchema } from '@tucaken/ai';
export type {
    SystemTour,
    KeyDecision,
    Tradeoff,
} from '@tucaken/ai';

export {
    bedrockSystemTourAgent,
    buildSystemTourSystemPrompt,
    parseSystemTourResponse,
    SYSTEM_TOUR_TOOL,
} from '@tucaken/ai';
export type { SystemTourAgent } from '@tucaken/ai';

export { RdsSystemTourRepository } from './system-tour/system-tour-persistence.js';

export {
    runSystemTour,
    computeCaseStudyHash,
    semanticTourCache,
} from '@tucaken/ai';
export type {
    RunSystemTourInput,
    RunSystemTourOutput,
    SystemTourAgentLike,
    SystemTourCache,
} from '@tucaken/ai';

export { stampUserEvidenceMetadata } from './pool.js';
export { buildEvidenceStamp } from '@tucaken/ai';
export type { EvidenceStamp, RepoSignals } from '@tucaken/ai';

// Grounded change-impact (commit diffs → deterministic facts → measured % → gated narration).
export {
    summariseCommitChange,
    cyclomaticComplexityDelta,
    buildFileChangeImpact,
    percentChange,
    buildChangeImpactReport,
} from '@tucaken/ai';
export type {
    CommitChangeMetrics,
    FileChangeImpact,
    PerfComparison,
    ChangeImpactReport,
} from '@tucaken/ai';
export { allowedNumbersFor, findUngroundedNumbers, isGrounded } from '@tucaken/ai';
export { narrateChangeImpact, buildDeterministicNarration } from '@tucaken/ai';
export type { ChangeImpactNarration } from '@tucaken/ai';
export { narrateFileChangeImpact } from '@tucaken/ai';
export type { ChangeImpactStore, FileChangeImpactResult } from '@tucaken/ai';

export { deriveDepthMarkers } from '@tucaken/ai';
export type { DepthSignals } from '@tucaken/ai';

// ─── Repo evidence signals + archetype ontology ────────────────────────────
// Previously reached by deep relative imports (ingestion orchestrator, rds
// ontology repository); exported here so the barrel is the complete interface.
export { deriveRepoSignals, REPO_SIGNAL_KEYS } from '@tucaken/ai';
export type { RepoFileEntry, DeriveRepoSignalsOptions, RepoSignalKey } from '@tucaken/ai';
export { deriveEvidenceTopology } from '@tucaken/ai';
export type { EvidenceTopology } from '@tucaken/ai';
export { ARCHETYPE_IDS, STAGE_IDS } from '@tucaken/db/domain/archetype-types';
export type {
    ArchetypeId,
    StageId,
    ArchetypeDef,
    StageOverlay,
    ClassificationSignals,
} from '@tucaken/db/domain/archetype-types';
