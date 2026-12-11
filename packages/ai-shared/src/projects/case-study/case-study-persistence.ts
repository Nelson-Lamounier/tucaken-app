/**
 * @format
 * Fan out a `CaseStudy` payload across the projects-domain tables.
 *
 * Rules enforced here (per spec §"Phase 2 Service 2 / Implementation notes"
 * and §"Constraints & Don'ts"):
 *
 *   - **Sticky edits.** `projects.user_overrides` carries flags for each
 *     top-level section the user has touched. Sections marked sticky are
 *     never overwritten. Today's keys: `tagline`, `pitch`, `stack`,
 *     `decisions`, `highlights`, `challenges`, `depthMarkers`,
 *     `architecture`, `resumeBullets`.
 *   - **Idempotent regeneration.** Every per-section row (decisions /
 *     highlights / challenges / stack-items) is keyed by
 *     `(project_id, content_hash)` thanks to migration 033. Re-running
 *     case-study generation on the same evidence inserts nothing new.
 *   - **Run traceability.** Every row written carries the
 *     `pipeline_run_id` that produced it so a follow-up audit can answer
 *     "which run wrote this?".
 *
 * One transaction per call. The SQL lives in `@tucaken/db`
 * (`PgCaseStudyRepository`); this module keeps the domain decisions —
 * sticky flags, content hashing, SBOM stamping, Mermaid normalisation.
 */
import type { PoolClient } from 'pg';

import { PgCaseStudyRepository } from '@tucaken/db';
import type {
    CaseStudyOverrides,
    CaseStudySectionTable,
    GeneratedSectionRow,
    ICaseStudyRepository,
    SectionReconcileResult,
} from '@tucaken/db/contracts';

import type {
    CaseStudy,
    SourceSignal,
} from './case-study-types.js';
import { computeContentHash } from './source-signals.js';
import { buildVerifiedStackMap, stampStackSignals } from './case-study-verified-stack.js';
import { normaliseMermaidSource } from './mermaid-normalise.js';

export interface PersistCaseStudyInput {
    readonly projectId:      string;
    readonly userId:         string;
    readonly pipelineRunId:  string;
    readonly model:          string;
    readonly inputHash:      string;
    readonly caseStudy:      CaseStudy;
    readonly computedArchetype?: string | null;
    readonly computedStage?:     string | null;
}

export interface PersistCaseStudySummary {
    readonly stackItemsInserted:   number;
    readonly stackItemsPruned:     number;
    readonly decisionsInserted:    number;
    readonly decisionsPruned:      number;
    readonly highlightsInserted:   number;
    readonly highlightsPruned:     number;
    readonly challengesInserted:   number;
    readonly challengesPruned:     number;
    readonly resumeBulletSetsUpserted: number;
    readonly architectureUpserted: boolean;
    readonly depthMarkersUpserted: boolean;
    readonly skippedSections:      readonly string[];
}

interface PendingRow {
    readonly contentFields: ReadonlyArray<string | null | undefined>;
    readonly signals:       SourceSignal;
    readonly columns:       Record<string, unknown>;
}

const NO_ROWS: SectionReconcileResult = { inserted: 0, pruned: 0 };

const isSticky = (overrides: CaseStudyOverrides, key: string): boolean => overrides[key] === true;

/** Hash each row over its content + evidence: the idempotency key. */
const toSectionRows = (rows: readonly PendingRow[]): GeneratedSectionRow[] =>
    rows.map((row) => ({
        contentHash:   computeContentHash(row.contentFields, row.signals),
        sourceSignals: row.signals,
        columns:       row.columns,
    }));

const reconcile = (
    repo: ICaseStudyRepository,
    table: CaseStudySectionTable,
    input: PersistCaseStudyInput,
    rows: readonly PendingRow[],
    preserveUserConfirmed = false,
): Promise<SectionReconcileResult> =>
    repo.reconcileGeneratedSection({
        table,
        userId:        input.userId,
        projectId:     input.projectId,
        pipelineRunId: input.pipelineRunId,
        rows:          toSectionRows(rows),
        preserveUserConfirmed,
    });

const updateTopFields = (
    repo: ICaseStudyRepository,
    input: PersistCaseStudyInput,
    overrides: CaseStudyOverrides,
): Promise<void> => {
    const cs = input.caseStudy;
    return repo.updateProjectTopFields({
        projectId:       input.projectId,
        updateTagline:   !isSticky(overrides, 'tagline'),
        tagline:         cs.tagline,
        updatePitch:     !isSticky(overrides, 'pitch'),
        pitch:           cs.pitch,
        // The model's product name replaces repo-slug project names. Sticky
        // 'name' (user renamed it themselves) always wins; absent displayName
        // (pre-rename cached artefact) leaves the name untouched.
        updateName:      !isSticky(overrides, 'name') && Boolean(cs.displayName?.trim()),
        displayName:     cs.displayName ?? null,
        // WRITE-ONCE bootstrap of the ground-truth product description from the
        // model's README-derived statement: the SQL only fills a NULL column.
        updateStatement: !isSticky(overrides, 'productDescription') && Boolean(cs.productStatement?.trim()),
        productStatement: cs.productStatement ?? null,
        pipelineRunId:   input.pipelineRunId,
        model:           input.model,
        inputHash:       input.inputHash,
        computedArchetype: input.computedArchetype ?? null,
        computedStage:     input.computedStage ?? null,
    });
};

/**
 * SBOM-ground each stack item: stamp its real version + purl + declaration
 * file:line when it matches a code dependency, or flag it when it grounds to
 * nothing. Deterministic, server-side — the model never sets these.
 */
const persistStack = async (
    repo: ICaseStudyRepository,
    input: PersistCaseStudyInput,
): Promise<SectionReconcileResult> => {
    const verifiedMap = buildVerifiedStackMap(
        await repo.loadVerifiedStackEvidence(input.userId, input.projectId),
    );
    const rows = await Promise.all(
        input.caseStudy.stack.map(async (s) => ({
            contentFields: [s.category, s.name, s.justification],
            signals:       stampStackSignals(s.name, s.sourceSignals, verifiedMap),
            columns: {
                category:             s.category,
                name:                 s.name,
                justification:        s.justification,
                used_in_component_id: await repo.findComponentIdByName(input.projectId, s.componentName),
            },
        })),
    );
    return reconcile(repo, 'project_stack_items', input, rows);
};

const persistDecisions = (repo: ICaseStudyRepository, input: PersistCaseStudyInput): Promise<SectionReconcileResult> =>
    reconcile(repo, 'project_decisions', input,
        input.caseStudy.decisions.map((d) => ({
            contentFields: [d.title, d.context, d.decision, d.consequences],
            signals:       d.sourceSignals,
            columns: {
                title:        d.title,
                context:      d.context,
                decision:     d.decision,
                consequences: d.consequences,
                confidence:   d.confidence,
                is_user_confirmed: false,
            },
        })),
        true,
    );

const persistHighlights = (repo: ICaseStudyRepository, input: PersistCaseStudyInput): Promise<SectionReconcileResult> =>
    reconcile(repo, 'project_highlights', input,
        input.caseStudy.highlights.map((h) => ({
            contentFields: [h.title, h.description],
            signals:       h.sourceSignals,
            columns: { title: h.title, description: h.description },
        })),
    );

const persistChallenges = (repo: ICaseStudyRepository, input: PersistCaseStudyInput): Promise<SectionReconcileResult> =>
    reconcile(repo, 'project_challenges', input,
        input.caseStudy.challenges.map((c) => ({
            contentFields: [c.problem, c.solution],
            signals:       c.sourceSignals,
            columns: { problem: c.problem, solution: c.solution },
        })),
    );

const persistDepthMarkers = async (repo: ICaseStudyRepository, input: PersistCaseStudyInput): Promise<boolean> => {
    const d = input.caseStudy.depthMarkers;
    // The model no longer emits depthMarkers; the orchestrator injects the
    // deterministic values whenever the loader derived them. Absent → keep
    // the last computed row rather than overwrite with nothing.
    if (!d) return false;
    await repo.upsertDepthMarkers({
        userId:                input.userId,
        projectId:             input.projectId,
        hasTests:              d.hasTests,
        testCoverageSignal:    d.testCoverageSignal,
        hasCi:                 d.hasCi,
        ciMaturity:            d.ciMaturity,
        documentationDensity:  d.documentationDensity,
        hasDeploymentEvidence: d.hasDeploymentEvidence,
        deploymentUrl:         d.deploymentUrl ?? null,
        refactorCount:         d.refactorCount,
    });
    return true;
};

const writeArchitecture = async (repo: ICaseStudyRepository, input: PersistCaseStudyInput): Promise<boolean> => {
    const a = input.caseStudy.architecture;
    await repo.upsertArchitecture({
        userId:        input.userId,
        projectId:     input.projectId,
        pipelineRunId: input.pipelineRunId,
        diagramFormat: a.diagramFormat,
        diagramSource: a.diagramFormat === 'mermaid' ? normaliseMermaidSource(a.diagramSource) : a.diagramSource,
        nodes:         a.nodes,
        edges:         a.edges,
    });
    return true;
};

/**
 * @deprecated transitional — removed when the case-study job is repointed
 * to `PgCaseStudyRepository` (Phase 4).
 */
export async function upsertArchitecture(
    client: PoolClient,
    input: PersistCaseStudyInput,
): Promise<boolean> {
    return writeArchitecture(new PgCaseStudyRepository(client), input);
}

/**
 * Run `write` unless `key` is sticky; a sticky section is recorded as
 * skipped and yields `fallback`.
 */
const unlessSticky = async <T>(
    overrides: CaseStudyOverrides,
    skipped: string[],
    key: string,
    fallback: T,
    write: () => Promise<T>,
): Promise<T> => {
    if (isSticky(overrides, key)) {
        skipped.push(key);
        return fallback;
    }
    return write();
};

const persistAll = async (
    repo: ICaseStudyRepository,
    input: PersistCaseStudyInput,
): Promise<PersistCaseStudySummary> => {
    const overrides = await repo.loadUserOverrides(input.projectId);
    const skipped: string[] = [];
    for (const key of ['tagline', 'pitch']) {
        if (isSticky(overrides, key)) skipped.push(key);
    }
    await updateTopFields(repo, input, overrides);

    const guard = <T>(key: string, fallback: T, write: () => Promise<T>): Promise<T> =>
        unlessSticky(overrides, skipped, key, fallback, write);

    const stack      = await guard('stack', NO_ROWS, () => persistStack(repo, input));
    const decisions  = await guard('decisions', NO_ROWS, () => persistDecisions(repo, input));
    const highlights = await guard('highlights', NO_ROWS, () => persistHighlights(repo, input));
    const challenges = await guard('challenges', NO_ROWS, () => persistChallenges(repo, input));
    const depthMarkersUpserted = await guard('depthMarkers', false, () => persistDepthMarkers(repo, input));
    const architectureUpserted = await guard('architecture', false, () => writeArchitecture(repo, input));
    const resumeBulletSetsUpserted = await guard('resumeBullets', 0, () =>
        repo.upsertResumeBullets(input.userId, input.projectId, input.pipelineRunId, input.caseStudy.resumeBullets),
    );

    return {
        stackItemsInserted: stack.inserted,
        stackItemsPruned:   stack.pruned,
        decisionsInserted:  decisions.inserted,
        decisionsPruned:    decisions.pruned,
        highlightsInserted: highlights.inserted,
        highlightsPruned:   highlights.pruned,
        challengesInserted: challenges.inserted,
        challengesPruned:   challenges.pruned,
        resumeBulletSetsUpserted,
        architectureUpserted,
        depthMarkersUpserted,
        skippedSections: skipped,
    };
};

/**
 * @deprecated transitional — removed when the case-study job is repointed
 * to `PgCaseStudyRepository` (Phase 4).
 */
export async function persistCaseStudy(
    client: PoolClient,
    input: PersistCaseStudyInput,
): Promise<PersistCaseStudySummary> {
    const repo = new PgCaseStudyRepository(client);
    return repo.transaction((tx) => persistAll(tx, input));
}
