/**
 * @format
 * Pool-signature shims for the projects feature in `@tucaken/ai`. Each builds
 * the `@tucaken/db` repositories from the pool (or client) and calls the
 * contract-based function of the same name.
 *
 * @deprecated transitional — removed when ingestion and job-strategist are
 * repointed (Phase 4): call the `@tucaken/ai` functions with repositories.
 */
import type { Pool, PoolClient } from 'pg';

import {
    deriveArticleCandidates as aiDeriveArticleCandidates,
    loadCaseStudyContext as aiLoadCaseStudyContext,
    loadDescriptionEmbeddings as aiLoadDescriptionEmbeddings,
    loadRepoDigests as aiLoadRepoDigests,
    loadRepoRoleSignals as aiLoadRepoRoleSignals,
    persistCaseStudy as aiPersistCaseStudy,
    persistClusteringResult as aiPersistClusteringResult,
    reconstructPriorCaseStudy as aiReconstructPriorCaseStudy,
    recomputeConfirmedProjectComponents as aiRecomputeConfirmedProjectComponents,
    runCaseStudyOrchestration as aiRunCaseStudyOrchestration,
    runClusteringOrchestration as aiRunClusteringOrchestration,
    stampUserEvidenceMetadata as aiStampUserEvidenceMetadata,
    upsertArchitecture as aiUpsertArchitecture,
    type CaseStudyDeps,
    type ClusteringDeps,
    type ConfirmedRefreshSummary,
    type DeriveCandidatesInput,
    type DescriptionEmbedding,
    type LoadCaseStudyContextResult,
    type PersistCaseStudyInput,
    type PersistCaseStudySummary,
    type PersistClusteringInput,
    type PersistClusteringSummary,
    type PriorCaseStudy,
    type RepoClusteringDigest,
    type RepoRoleSignals,
    type RunCaseStudyInput,
    type RunCaseStudyOutput,
    type RunClusteringInput,
    type RunClusteringOutput,
} from '@tucaken/ai';
import {
    ArticleTopicCandidateRepository,
    PgCaseStudyRepository,
    PgClusteringRepository,
    PgConfirmedProjectRepository,
    PgEvidenceStampRepository,
    PgProjectContextReader,
    RdsProjectOntologyRepository,
    scopedRepository,
} from '@tucaken/db';

const caseStudyDeps = (pool: Pool): CaseStudyDeps => ({
    reader:     new PgProjectContextReader(pool),
    ontology:   new RdsProjectOntologyRepository(pool),
    caseStudy:  scopedRepository(pool, (client) => new PgCaseStudyRepository(client)),
    candidates: new ArticleTopicCandidateRepository(pool),
});

const clusteringDeps = (pool: Pool): ClusteringDeps => ({
    reader:     new PgProjectContextReader(pool),
    clustering: scopedRepository(pool, (client) => new PgClusteringRepository(client)),
});

// ─── clustering ──────────────────────────────────────────────────────────────

export const loadRepoDigests = (pool: Pool, userId: string): Promise<RepoClusteringDigest[]> =>
    aiLoadRepoDigests(new PgProjectContextReader(pool), userId);

export const loadDescriptionEmbeddings = (pool: Pool, userId: string): Promise<DescriptionEmbedding[]> =>
    aiLoadDescriptionEmbeddings(new PgProjectContextReader(pool), userId);

export const persistClusteringResult = (
    client: PoolClient,
    input: PersistClusteringInput,
): Promise<PersistClusteringSummary> => aiPersistClusteringResult(new PgClusteringRepository(client), input);

export const runClusteringOrchestration = (pool: Pool, input: RunClusteringInput): Promise<RunClusteringOutput> =>
    aiRunClusteringOrchestration(clusteringDeps(pool), input);

// ─── grounding ───────────────────────────────────────────────────────────────

export const loadRepoRoleSignals = (pool: Pool, userId: string): Promise<Map<string, RepoRoleSignals>> =>
    aiLoadRepoRoleSignals(new PgProjectContextReader(pool), userId);

export const recomputeConfirmedProjectComponents = (
    client: PoolClient,
    userId: string,
    signalsById: ReadonlyMap<string, RepoRoleSignals>,
    opts: { projectId?: string } = {},
): Promise<ConfirmedRefreshSummary> =>
    aiRecomputeConfirmedProjectComponents(new PgConfirmedProjectRepository(client), userId, signalsById, opts);

// ─── case study ──────────────────────────────────────────────────────────────

export const loadCaseStudyContext = (pool: Pool, projectId: string): Promise<LoadCaseStudyContextResult> =>
    aiLoadCaseStudyContext(caseStudyDeps(pool), projectId);

export const persistCaseStudy = (client: PoolClient, input: PersistCaseStudyInput): Promise<PersistCaseStudySummary> =>
    aiPersistCaseStudy(new PgCaseStudyRepository(client), input);

export const upsertArchitecture = (client: PoolClient, input: PersistCaseStudyInput): Promise<boolean> =>
    aiUpsertArchitecture(new PgCaseStudyRepository(client), input);

export const reconstructPriorCaseStudy = (pool: Pool, projectId: string): Promise<PriorCaseStudy | null> =>
    aiReconstructPriorCaseStudy(new PgProjectContextReader(pool), projectId);

export const deriveArticleCandidates = (
    pool: Pool,
    args: Omit<DeriveCandidatesInput, 'repoIdByName'>,
): Promise<number> => aiDeriveArticleCandidates(
    { reader: new PgProjectContextReader(pool), candidates: new ArticleTopicCandidateRepository(pool) },
    args,
);

export const runCaseStudyOrchestration = (pool: Pool, input: RunCaseStudyInput): Promise<RunCaseStudyOutput> =>
    aiRunCaseStudyOrchestration(caseStudyDeps(pool), input);

// ─── evidence ────────────────────────────────────────────────────────────────

export const stampUserEvidenceMetadata = (pool: Pool, userId: string, onlyRepo?: string): Promise<number> =>
    aiStampUserEvidenceMetadata(new PgEvidenceStampRepository(pool), userId, onlyRepo);
