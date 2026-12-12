/** @format */
// Stage-prep facade: pure code from @tucaken/ai, Pool-taking entry points from the shims.
export * from '@tucaken/db/domain/stage-prep-types';
export * from '@tucaken/db/domain/system-design-concerns-types';
export { toRoleFamily, toCompSeniority } from '@tucaken/ai';
export * from './dsa-topics.js';
export * from './ai-topics.js';
export * from './story-mining-persistence.js';
export * from './project-evidence.js';
export { runStoryMining, RdsAiEvidenceRepository, RdsDsaEvidenceRepository } from './pool.js';
export {
    normalizeCompanyKey,
    loadStagePrepConstraints,
    buildStagePrepConstraintBlock,
    DsaTopicResolver,
    AiTopicResolver,
    mineStoryCandidates,
    joinSkillCandidates,
    validateSkillTransfer,
    detectConcernEvidence,
    validateSystemDesignWalkthrough,
    formatProjectEvidence,
    formatProfileIntelligence,
} from '@tucaken/ai';
export type {
    StagePrepOntologyReader,
    StagePrepConstraints,
    DsaEvidenceRow,
    AiEvidenceRow,
    StoryCandidate,
    MineCommitInput,
    MinePullInput,
    CandidateTier,
    SkillTier,
    CandidateSource,
    SkillCandidate,
    SkillCandidateSet,
    SkillTransferEntry,
    ProjectEvidenceInput,
    PrincipleCoverageStrength,
    BarRaiserEvidenceRef,
    BarRaiserStory,
    BarRaiserProbingQuestion,
    PrincipleCoverage,
    BarRaiserCoverage,
    BarRaiserPrinciple,
    FinalTalkingPoint,
    FinalQuestion,
    FinalPrep,
    FormatProjectEvidenceOptions,
    ProfileIntelligenceInput,
    FormatProfileIntelligenceOptions,
} from '@tucaken/ai';
