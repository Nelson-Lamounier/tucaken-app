/**
 * @format
 * Load the per-project context the case-study agent needs.
 *
 * Inputs come from existing tables already populated by Phase 1 + 2A:
 *
 *   - `projects` — name, tagline, pitch, user_overrides
 *   - `project_components` — kind + name per component
 *   - `project_repositories` → `repositories` — repo metadata
 *   - `repository_profiles.extracted->'tech_stack'` — tech tags
 *   - `document_embeddings` — KB passages for context (no embedding math,
 *      just text retrieval scoped to the project's repos)
 *   - `repo_commits` — commit evidence (sha, author, authored_at, message)
 *   - `repo_pull_requests` — PR evidence (number, title, body, state, urls)
 *
 * Commits + PRs are now read directly from RDS (`repo_commits` /
 * `repo_pull_requests`, populated by ingestion). No GitHub network IO
 * happens here, so the loader takes only its readers + projectId.
 */
import type { IProjectContextReader, IProjectOntologyReader, ReadmeChunkRow } from '@tucaken/db/contracts';

import type { CaseStudyContext } from './case-study-types.js';
import { packContext } from './case-study-context-budget.js';
import { classifyArchetype } from '../archetype/archetype-classifier.js';
import { pickStage, stickyStage } from '../archetype/derive-stage.js';
import { deriveDepthMarkers, deriveDifficultySignals, deriveEvidenceMix } from './case-study-depth.js';
import { buildVerifiedStackMap } from './case-study-verified-stack.js';

/** Minimal commit shape — matches `RepoCommit` from the ingestion adapter. */
export interface CaseStudyCommit {
    readonly sha:        string;
    readonly authorName: string;
    readonly authoredAt: string;
    readonly message:    string;
}

/** Minimal pull-request shape — matches `RepoPullRequest`. */
export interface CaseStudyPullRequest {
    readonly number:    number;
    readonly title:     string;
    readonly body:      string | null;
    readonly state:     'open' | 'closed' | 'merged';
    readonly mergedAt:  string | null;
    readonly createdAt: string;
    readonly htmlUrl:   string;
}

/**
 * The K8s entrypoint provides a real GitHub-backed loader; tests inject
 * an in-memory map. Signature is intentionally narrow so we never tie
 * the orchestrator to the ingestion adapter's full interface.
 */
export interface CommitLoader {
    list(repoFullName: string, options: { maxCommits: number }): Promise<readonly CaseStudyCommit[]>;
}

/**
 * Optional. When supplied, the loader pulls PR metadata alongside commits
 * so the agent can cite PR numbers + titles in source_signals. Absence
 * simply leaves `context.pulls` empty.
 */
export interface PullRequestLoader {
    list(repoFullName: string, options: { maxPullRequests: number }): Promise<readonly CaseStudyPullRequest[]>;
}





/** Number of KB chunks fed to the prompt. Hard cap to bound input cost. */
const KB_CHUNK_CAP = 24;
/** Cap on verified dependencies surfaced to the prompt (a monorepo has many). */
const VERIFIED_STACK_CAP = 80;
/** Cap on most-changed files surfaced as file-level evidence to the agent. */
const FILE_CHANGE_CAP = 30;
/** Max chars of root-README prose taken per repo for product context. */
const README_CHARS_PER_REPO = 1_400;
/** Global cap on the assembled productContext string. */
const PRODUCT_CONTEXT_CHARS = 4_000;


/** Reassemble root-README prose per repo (rows arrive ordered by chunk_index),
 *  capped per repo. Extracted to keep the loader's complexity bounded. */
function assembleReadmeMap(rows: readonly ReadmeChunkRow[]): Map<string, string> {
    const byRepo = new Map<string, string>();
    for (const row of rows) {
        const existing = byRepo.get(row.repo_full_name) ?? '';
        if (existing.length >= README_CHARS_PER_REPO) continue;
        byRepo.set(row.repo_full_name, (existing + '\n' + row.content).slice(0, README_CHARS_PER_REPO));
    }
    return byRepo;
}

/**
 * Assemble the ground-truth product-purpose context, in precedence order:
 *   1. the user's product_description override (authoritative, verbatim)
 *   2. otherwise: each repo's GitHub description + the head of its root README
 *
 * Returns null when no source carries any product prose — the agent then keeps
 * today's code-only framing rather than inventing a purpose. Pure given inputs.
 */
function buildProductContext(
    override: string | null,
    repos: ReadonlyArray<{ fullName: string; description: string | null }>,
    readmeByRepo: ReadonlyMap<string, string>,
): string | null {
    const trimmed = override?.trim();
    if (trimmed) return trimmed.slice(0, PRODUCT_CONTEXT_CHARS);

    const parts: string[] = [];
    for (const r of repos) {
        const desc = r.description?.trim();
        const readme = readmeByRepo.get(r.fullName)?.trim();
        if (!desc && !readme) continue;
        const block = [`### ${r.fullName}`, desc, readme].filter(Boolean).join('\n');
        parts.push(block);
    }
    if (parts.length === 0) return null;
    return parts.join('\n\n').slice(0, PRODUCT_CONTEXT_CHARS);
}
/**
 * Global ceiling (estimated tokens) for the serialised context. Sonnet's
 * window is ~200k; budgeting context to 120k leaves generous headroom for
 * the system prompt + tool schema + the structured output (raised to 32k).
 * Commits + PRs are read in full from RDS; this bounds how much actually
 * reaches the prompt once a project spans multiple repos.
 */
const CONTEXT_TOKEN_BUDGET = 120_000;

export interface LoadCaseStudyContextResult {
    readonly userId:  string;
    readonly context: CaseStudyContext;
}

/**
 * Code-grounded evidence for the case study: deterministic DepthMarkers from
 * fileClass lane counts + archetype signals, plus the most-changed files from
 * the ingested commit diffs. Kept separate from the main loader to bound its
 * complexity.
 */
async function loadCodeGroundedEvidence(
    reader: IProjectContextReader,
    userId: string,
    repoNames: string[],
    archetype: Record<string, boolean>,
    commits: ReadonlyArray<{ message: string }>,
): Promise<Pick<CaseStudyContext, 'depthMarkers' | 'fileChangeEvidence' | 'evidenceMix'>> {
    const laneRows = await reader.countFileClasses(userId, repoNames);
    const laneCounts: Record<string, number> = {};
    for (const row of laneRows) laneCounts[row.fc] = Number(row.cnt);

    const refactorCount = commits.filter((c) => /\brefactor/i.test(c.message)).length;
    const depthMarkers = deriveDepthMarkers({ laneCounts, archetype, refactorCount });
    const evidenceMix = deriveEvidenceMix(laneCounts);

    const fileRows = await reader.topChangedFiles(userId, repoNames, FILE_CHANGE_CAP);
    const fileChangeEvidence = fileRows.map((r) => ({
        repoFullName: r.repo_full_name,
        filePath:     r.file_path,
        additions:    Number(r.additions),
        deletions:    Number(r.deletions),
        changes:      Number(r.changes),
    }));

    return { depthMarkers, fileChangeEvidence, evidenceMix };
}

/** Areas with the most sustained fix activity, ranked by fix-commit count. */
const DIFFICULTY_AREA_CAP = 8;

/**
 * Difficulty signals over the ENTIRE stored commit history — deliberately NOT
 * limited to the packed recency window, so the challenges section can see
 * battles from the project's early months. Two cheap aggregates (no LLM):
 * per-area fix-commit density (area = first two path segments; lockfiles
 * excluded) and the whole-repo commit span.
 */
async function loadDifficultySignals(
    reader: IProjectContextReader,
    userId: string,
    repoNames: string[],
): Promise<Pick<CaseStudyContext, 'difficultySignals'>> {
    const areas = await reader.listDifficultyAreas(userId, repoNames, DIFFICULTY_AREA_CAP);
    const span = await reader.getCommitSpan(userId, repoNames);
    return { difficultySignals: deriveDifficultySignals(areas, span) };
}

/**
 * The project's real code dependencies from the tech-extractor's
 * `technology_evidence` lanes, one entry per canonical (version-bearing row
 * wins), capped + version-first ordered for the prompt. Lets the agent draft a
 * stack that reflects what the code declares — and gives the persistence layer
 * the ground truth to stamp each stack item against. Empty when the repos have
 * no extracted evidence yet.
 */
async function loadVerifiedStack(
    reader: IProjectContextReader,
    userId: string,
    repoNames: string[],
): Promise<CaseStudyContext['verifiedStack']> {
    if (repoNames.length === 0) return [];
    const map = buildVerifiedStackMap(await reader.listCodeStackEvidence(userId, repoNames));
    return [...map.values()]
        // Version-bearing first (more useful), then alphabetical for stability.
        .sort((a, b) => Number(b.version != null) - Number(a.version != null)
            || a.canonical.localeCompare(b.canonical))
        .slice(0, VERIFIED_STACK_CAP)
        .map((e) => ({ name: e.canonical, version: e.version, purl: e.purl }));
}

/**
 * Classify the project's archetype + the user's stage, returning the soft
 * section-emphasis calibration the prompt layers on. Additive: an absent
 * classification yields `{}` (today's base-prompt behaviour). Extracted from the
 * loader to keep its cyclomatic complexity bounded. The computed archetype/stage
 * are persisted atomically with the case study inside persistCaseStudy's
 * transaction — not written here.
 */
type Calibration = Partial<Pick<CaseStudyContext, 'archetype' | 'stage' | 'prioritySections' | 'deemphasizedSections'>>;

/** Pure assembly of the calibration object from the resolved parts. */
function assembleCalibration(
    archetypeId: string,
    def: { id: string; name: string; expectedSections?: readonly string[] } | null,
    stage: CaseStudyContext['stage'],
    overlay: { prioritySections?: readonly string[]; deemphasizedSections?: readonly string[] } | null,
): Calibration {
    return {
        archetype: def ? { id: def.id, name: def.name } : { id: archetypeId, name: archetypeId },
        stage,
        prioritySections: overlay?.prioritySections ?? def?.expectedSections ?? [],
        deemphasizedSections: overlay?.deemphasizedSections ?? [],
    };
}

async function computeCalibration(
    ontology: IProjectOntologyReader,
    reader: IProjectContextReader,
    userId: string,
    projectType: string,
    mergedSignals: Record<string, boolean>,
    userOverrides: Record<string, unknown> | null,
): Promise<Calibration> {
    const archetypes = await ontology.listArchetypes();
    const classified = classifyArchetype(mergedSignals, projectType, archetypes);
    if (!classified) return {};

    const def = archetypes.find((a) => a.id === classified.archetypeId) ?? null;
    const seniority = (await reader.getRollupDirection(userId))?.seniority ?? [];
    // The owner's explicit override (user_overrides.stage) wins over the
    // rollup-derived level — the Direction synthesizer can under/over-level.
    const stage = stickyStage(userOverrides) ?? pickStage(seniority);
    const overlay = stage ? await ontology.getStageOverlay(classified.archetypeId, stage) : null;

    return assembleCalibration(classified.archetypeId, def, stage, overlay);
}

/**
 * Salient full-text terms for KB-chunk relevance ranking, from the project's
 * name + tagline (short, high-signal — the pitch is too long to AND and too
 * noisy to OR). Lowercased, alphanumeric-only, ≥4 chars, deduped, capped at
 * 12, OR-joined for to_tsquery. Empty string ⇒ caller falls back to recency.
 */
export function kbRelevanceTerms(name: string, tagline: string | null): string {
    const words = `${name} ${tagline ?? ''}`
        .toLowerCase()
        .split(/[^a-z0-9]+/)
        .filter((w) => w.length >= 4);
    return [...new Set(words)].slice(0, 12).join(' | ');
}


/** The readers the case-study loader needs. */
export interface CaseStudyReaders {
    readonly reader:   IProjectContextReader;
    readonly ontology: IProjectOntologyReader;
}

export async function loadCaseStudyContext(
    { reader, ontology }: CaseStudyReaders,
    projectId: string,
): Promise<LoadCaseStudyContextResult> {
    const p = await reader.getProject(projectId);
    if (!p) {
        throw new Error(`project not found: ${projectId}`);
    }

    const components = await reader.listComponents(projectId);

    const repos = await reader.listProjectRepos(projectId);

    const repoNames = repos.map((r) => r.full_name);

    // Pre-derived archetype signals persisted by ingestion. Merge across the
    // project's repos: a signal is true if true for ANY member repo.
    const sigRows = await reader.listArchetypeSignals(p.user_id, repoNames);
    const mergedSignals: Record<string, boolean> = {};
    for (const signals of sigRows) {
        for (const [k, v] of Object.entries(signals ?? {})) {
            if (v) mergedSignals[k] = true;
        }
    }

    // KB chunks: full-text relevance to the project name/tagline, docs/history
    // lanes before code/config, recency as tie-break; root READMEs excluded
    // (they already feed <productContext>).
    const kb = await reader.selectKbChunks(p.user_id, repoNames, KB_CHUNK_CAP, kbRelevanceTerms(p.name, p.tagline));

    // Root-README prose per repo — the human "what/why/who" the code evidence
    // can't carry. Ordered by chunk_index so the intro (chunk 0) leads; capped
    // per repo. file_path is the repo-root README (no directory prefix).
    const readmeRows = await reader.listReadmeChunks(p.user_id, repoNames);
    const readmeByRepo = assembleReadmeMap(readmeRows);
    const productContext = buildProductContext(
        p.product_description,
        repos.map((r) => ({ fullName: r.full_name, description: r.description })),
        readmeByRepo,
    );

    // Commit evidence now lives in RDS (`repo_commits`, populated by
    // ingestion). Fair-share interleave: newest-first WITHIN each repo,
    // round-robin ACROSS repos — the packer keeps the first ~150, and a
    // globally-newest-first order let one busy repo starve the other members
    // of a multi-repo project of citable evidence. Single-repo projects get
    // the identical newest-first order they always had.
    const commitRows = await reader.listCommitsInterleaved(p.user_id, repoNames);
    const commits = commitRows.map((r) => ({
        repoFullName: r.repo_full_name,
        sha:          r.sha,
        authoredAt:   r.authored_at instanceof Date ? r.authored_at.toISOString() : String(r.authored_at),
        authorName:   r.author_name,
        authorLogin:  r.author_login,
        message:      r.message,
    }));

    // PR evidence likewise from RDS (`repo_pull_requests`). Newest merged
    // first; open/unmerged PRs sort last via NULLS LAST.
    const pullRows = await reader.listPullRequests(p.user_id, repoNames);
    const pulls = pullRows.map((r) => ({
        repoFullName: r.repo_full_name,
        number:       r.number,
        title:        r.title,
        body:         r.body,
        state:        r.state as 'open' | 'closed' | 'merged',
        authorLogin:  r.author_login,
        mergedAt:     r.merged_at ? (r.merged_at instanceof Date ? r.merged_at.toISOString() : String(r.merged_at)) : null,
        htmlUrl:      r.html_url,
    }));

    const { depthMarkers, fileChangeEvidence, evidenceMix } = await loadCodeGroundedEvidence(
        reader, p.user_id, repoNames, mergedSignals, commits,
    );
    const { difficultySignals } = await loadDifficultySignals(reader, p.user_id, repoNames);

    const verifiedStack = await loadVerifiedStack(reader, p.user_id, repoNames);

    const rawContext: CaseStudyContext = {
        projectId:     p.id,
        projectName:   p.name,
        tagline:       p.tagline,
        pitch:         p.pitch,
        productContext,
        userOverrides: p.user_overrides ?? {},
        components,
        repositories: repos.map((r) => ({
            id:               r.id,
            fullName:         r.full_name,
            primaryLanguage:  r.primary_language,
            topics:           r.topics ?? [],
            techStack:        r.tech_stack ?? [],
            defaultBranch:    r.default_branch,
        })),
        commits,
        pulls,
        kbChunks: kb.map((row) => ({
            repoFullName: row.repo_full_name,
            filePath:     row.file_path,
            chunkType:    row.chunk_type,
            content:      row.content,
        })),
        depthMarkers,
        fileChangeEvidence,
        evidenceMix,
        difficultySignals,
        verifiedStack,
    };

    // Bound the prompt to a global token ceiling. Without this, a multi_repo
    // project (2+ repos × COMMITS_PER_REPO commits + KB chunks, unbounded
    // per-item text) serialised to ~213k input tokens — near Sonnet's window —
    // and drove the model past its output cap (stopReason='max_tokens'),
    // failing the run. CONTEXT_TOKEN_BUDGET leaves ample room for the
    // structured output below the context limit. Packing runs here (not in the
    // agent) so the orchestrator's input-hash and the prompt see identical,
    // already-bounded content.
    // ── Archetype/stage calibration (additive; absent fields = no change) ──
    const calibration = await computeCalibration(ontology, reader, p.user_id, p.type, mergedSignals, p.user_overrides);

    const context = packContext({ ...rawContext, ...calibration }, { maxTokens: CONTEXT_TOKEN_BUDGET });

    return { userId: p.user_id, context };
}
