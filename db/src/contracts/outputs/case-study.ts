/**
 * @format
 * Write contract for a generated case study. The caller owns the domain
 * logic (sticky-override decisions, content hashing, SBOM stamping, Mermaid
 * normalisation) and hands this repository pre-computed values; the
 * repository owns only the SQL. Every method runs on one connection so a
 * whole case study commits or rolls back together via `transaction`.
 */

/** Generated list sections reconciled by `(project_id, content_hash)`. */
export type CaseStudySectionTable =
    | 'project_decisions'
    | 'project_highlights'
    | 'project_challenges'
    | 'project_stack_items';

/** `projects.user_overrides`: a `true` value marks a section as sticky. */
export type CaseStudyOverrides = Readonly<Record<string, unknown>>;

/** One code-declared dependency backing a project's repos. */
export interface VerifiedStackEvidenceRow {
    readonly canonicalName: string;
    readonly version: string | null;
    readonly purl: string | null;
    readonly filePath: string | null;
    readonly lineStart: number | null;
}

export interface ProjectTopFieldsWrite {
    readonly projectId: string;
    readonly updateTagline: boolean;
    readonly tagline: string;
    readonly updatePitch: boolean;
    readonly pitch: string;
    readonly updateName: boolean;
    readonly displayName: string | null;
    /** Write-once: only fills a NULL `product_description`. */
    readonly updateStatement: boolean;
    readonly productStatement: string | null;
    readonly pipelineRunId: string;
    readonly model: string;
    readonly inputHash: string;
    readonly computedArchetype: string | null;
    readonly computedStage: string | null;
}

export interface GeneratedSectionRow {
    readonly contentHash: string;
    readonly sourceSignals: unknown;
    /** Section-specific columns, inserted in key order. */
    readonly columns: Readonly<Record<string, unknown>>;
}

export interface GeneratedSectionWrite {
    readonly table: CaseStudySectionTable;
    readonly userId: string;
    readonly projectId: string;
    readonly pipelineRunId: string;
    /** In payload order: the position becomes `order_index`. */
    readonly rows: readonly GeneratedSectionRow[];
    /** Keep rows with `is_user_confirmed = TRUE` when pruning. */
    readonly preserveUserConfirmed?: boolean;
}

export interface SectionReconcileResult {
    readonly inserted: number;
    readonly pruned: number;
}

export interface DepthMarkersWrite {
    readonly userId: string;
    readonly projectId: string;
    readonly hasTests: boolean;
    readonly testCoverageSignal: string;
    readonly hasCi: boolean;
    readonly ciMaturity: string;
    readonly documentationDensity: string;
    readonly hasDeploymentEvidence: boolean;
    readonly deploymentUrl: string | null;
    readonly refactorCount: number;
}

export interface ArchitectureWrite {
    readonly userId: string;
    readonly projectId: string;
    readonly pipelineRunId: string;
    readonly diagramFormat: string;
    readonly diagramSource: string;
    readonly nodes: unknown;
    readonly edges: unknown;
}

export interface ResumeBulletSetWrite {
    readonly angle: string;
    readonly bullets: readonly string[];
}

export interface ICaseStudyRepository {
    /** Runs `fn` inside BEGIN/COMMIT; ROLLBACK and rethrow on error. */
    transaction<T>(fn: (repo: ICaseStudyRepository) => Promise<T>): Promise<T>;
    loadUserOverrides(projectId: string): Promise<CaseStudyOverrides>;
    loadVerifiedStackEvidence(userId: string, projectId: string): Promise<VerifiedStackEvidenceRow[]>;
    findComponentIdByName(projectId: string, componentName: string | undefined): Promise<string | null>;
    updateProjectTopFields(write: ProjectTopFieldsWrite): Promise<void>;
    reconcileGeneratedSection(write: GeneratedSectionWrite): Promise<SectionReconcileResult>;
    upsertDepthMarkers(write: DepthMarkersWrite): Promise<void>;
    /** No-op on a row the user has edited. */
    upsertArchitecture(write: ArchitectureWrite): Promise<void>;
    /** Returns the number of angle rows inserted or updated. */
    upsertResumeBullets(
        userId: string,
        projectId: string,
        pipelineRunId: string,
        sets: readonly ResumeBulletSetWrite[],
    ): Promise<number>;
}
