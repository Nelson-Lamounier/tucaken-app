/**
 * @format
 * Postgres implementation of `IProjectContextReader`. SQL moved verbatim
 * from ai-shared `projects/case-study/case-study-loader.ts`,
 * `projects/clustering/clustering-loader.ts` and
 * `projects/grounding/repo-role-signals.ts`; those modules keep the
 * assembly (README stitching, calibration, packing, signal extraction).
 */
import type { Pool } from 'pg';

import type {
    CaseStudyHeaderRow,
    CaseStudySectionRows,
    ChangedFileRow,
    CommitSpanRow,
    ContextCommitRow,
    ContextComponentRow,
    ContextProjectRow,
    ContextPullRow,
    ContextRepoRow,
    DescriptionEmbeddingRow,
    DifficultyAreaRow,
    FileClassCountRow,
    GithubRepoIdRow,
    IProjectContextReader,
    KbChunkRow,
    ReadmeChunkRow,
    RepoDigestRow,
    RoleSignalsRow,
    RollupDirection,
} from '../../contracts/inputs/project-context';
import type { VerifiedStackEvidenceRow } from '../../contracts/outputs/case-study';

/** technology_evidence lanes that represent real code-declared dependencies. */
const CODE_LAYERS = ['syft', 'treesitter', 'iac', 'dockerfile'];

export class PgProjectContextReader implements IProjectContextReader {
    constructor(private readonly pool: Pool) {}

    async getProject(projectId: string): Promise<ContextProjectRow | null> {
        const project = await this.pool.query<ContextProjectRow>(
            `SELECT id, user_id, name, tagline, pitch, product_description, user_overrides, type, shape
             FROM projects WHERE id = $1`,
            [projectId],
        );
        return project.rows[0] ?? null;
    }

    async listComponents(projectId: string): Promise<ContextComponentRow[]> {
        return (await this.pool.query<ContextComponentRow>(
            `SELECT id, name, kind FROM project_components
             WHERE project_id = $1 ORDER BY order_index`,
            [projectId],
        )).rows;
    }

    async listProjectRepos(projectId: string): Promise<ContextRepoRow[]> {
        return (await this.pool.query<ContextRepoRow>(
            `SELECT
                r.id              AS id,
                r.full_name       AS full_name,
                r.description     AS description,
                r.primary_language AS primary_language,
                r.topics          AS topics,
                COALESCE(
                    ARRAY(
                        SELECT jsonb_array_elements_text(
                            COALESCE(rp.extracted -> 'tech_stack', '[]'::jsonb)
                        )
                    ),
                    '{}'::text[]
                )                 AS tech_stack,
                r.default_branch  AS default_branch
             FROM project_repositories pr
             JOIN project_components pc ON pc.id = pr.project_component_id
             JOIN repositories r ON r.id = pr.repository_id
             LEFT JOIN repository_profiles rp
               ON rp.user_id = r.user_id AND rp.repo_full_name = r.full_name
             WHERE pc.project_id = $1
             ORDER BY r.full_name`,
            [projectId],
        )).rows;
    }

    async listArchetypeSignals(userId: string, repoNames: readonly string[]): Promise<Array<Record<string, boolean> | null>> {
        const rows = (await this.pool.query<{ archetype_signals: Record<string, boolean> | null }>(
            `SELECT archetype_signals FROM repo_sync_state
              WHERE user_id = $1 AND repo_full_name = ANY($2::text[])`,
            [userId, repoNames],
        )).rows;
        return rows.map((r) => r.archetype_signals);
    }

    async selectKbChunks(userId: string, repoNames: readonly string[], cap: number, terms: string): Promise<KbChunkRow[]> {
        // Rank columns are computed once, reused for the per-repo window and the
        // final order. rpr <= 12 stops one member repo's docs from taking every
        // slot of a multi-repo project's chunk budget.
        const result = await this.pool.query<KbChunkRow>(
            `SELECT repo_full_name, file_path, chunk_type, content
               FROM (
                 SELECT
                    de.repo_full_name AS repo_full_name,
                    de.file_path      AS file_path,
                    'document'        AS chunk_type,
                    de.content        AS content,
                    CASE WHEN $4 <> '' AND de.content_tsv @@ to_tsquery('english', $4) THEN 0 ELSE 1 END AS relevance_bucket,
                    CASE WHEN de.metadata->>'fileClass' IN ('docs', 'history') THEN 0 ELSE 1 END AS lane_bucket,
                    CASE WHEN $4 <> '' THEN ts_rank_cd(de.content_tsv, to_tsquery('english', $4)) ELSE 0 END AS rank_score,
                    de.last_synced_at AS last_synced_at,
                    ROW_NUMBER() OVER (
                        PARTITION BY de.repo_full_name
                        ORDER BY
                            CASE WHEN $4 <> '' AND de.content_tsv @@ to_tsquery('english', $4) THEN 0 ELSE 1 END,
                            CASE WHEN de.metadata->>'fileClass' IN ('docs', 'history') THEN 0 ELSE 1 END,
                            CASE WHEN $4 <> '' THEN ts_rank_cd(de.content_tsv, to_tsquery('english', $4)) ELSE 0 END DESC,
                            de.last_synced_at DESC
                    ) AS rpr
                 FROM document_embeddings de
                 WHERE de.user_id::text = $1::text
                   AND de.repo_full_name = ANY($2::text[])
                   AND lower(de.file_path) NOT IN ('readme.md', 'readme')
               ) ranked
              WHERE rpr <= 12
              ORDER BY relevance_bucket, lane_bucket, rank_score DESC, last_synced_at DESC
              LIMIT $3`,
            [userId, repoNames, cap, terms],
        );
        return result.rows;
    }

    async listReadmeChunks(userId: string, repoNames: readonly string[]): Promise<ReadmeChunkRow[]> {
        return (await this.pool.query<ReadmeChunkRow>(
            `SELECT repo_full_name, content
               FROM document_embeddings
              WHERE user_id::text = $1::text
                AND repo_full_name = ANY($2::text[])
                AND lower(file_path) IN ('readme.md', 'readme')
              ORDER BY repo_full_name, chunk_index ASC`,
            [userId, repoNames],
        )).rows;
    }

    async listCommitsInterleaved(userId: string, repoNames: readonly string[]): Promise<ContextCommitRow[]> {
        return (await this.pool.query<ContextCommitRow>(
            `SELECT repo_full_name, sha, author_name, author_login, authored_at, message
               FROM (
                 SELECT repo_full_name, sha, author_name, author_login, authored_at, message,
                        ROW_NUMBER() OVER (PARTITION BY repo_full_name ORDER BY authored_at DESC) AS rn
                   FROM repo_commits
                  WHERE user_id = $1 AND repo_full_name = ANY($2::text[])
               ) t
              ORDER BY rn, authored_at DESC`,
            [userId, repoNames],
        )).rows;
    }

    async listPullRequests(userId: string, repoNames: readonly string[]): Promise<ContextPullRow[]> {
        return (await this.pool.query<ContextPullRow>(
            `SELECT repo_full_name, number, title, body, state, author_login, merged_at, html_url
               FROM repo_pull_requests
              WHERE user_id = $1 AND repo_full_name = ANY($2::text[])
              ORDER BY merged_at DESC NULLS LAST`,
            [userId, repoNames],
        )).rows;
    }

    async countFileClasses(userId: string, repoNames: readonly string[]): Promise<FileClassCountRow[]> {
        return (await this.pool.query<FileClassCountRow>(
            `SELECT de.metadata->>'fileClass' AS fc, count(*) AS cnt
               FROM document_embeddings de
              WHERE de.user_id::text = $1::text
                AND de.repo_full_name = ANY($2::text[])
                AND de.metadata->>'fileClass' IS NOT NULL
              GROUP BY de.metadata->>'fileClass'`,
            [userId, repoNames],
        )).rows;
    }

    async topChangedFiles(userId: string, repoNames: readonly string[], limit: number): Promise<ChangedFileRow[]> {
        return (await this.pool.query<ChangedFileRow>(
            `SELECT repo_full_name, file_path,
                    sum(additions) AS additions, sum(deletions) AS deletions, sum(changes) AS changes
               FROM repo_commit_files
              WHERE user_id = $1 AND repo_full_name = ANY($2::text[])
              GROUP BY repo_full_name, file_path
              ORDER BY (sum(additions) + sum(deletions)) DESC
              LIMIT $3`,
            [userId, repoNames, limit],
        )).rows;
    }

    /**
     * Areas are repo-scoped ('tucaken-app:src/features') so a path that exists
     * in several member repos never merges into one fake battle, and each repo
     * holds at most 3 of the capped slots so a fix-noisy repo cannot
     * monopolise the map. Lockfiles are excluded.
     */
    async listDifficultyAreas(userId: string, repoNames: readonly string[], limit: number): Promise<DifficultyAreaRow[]> {
        return (await this.pool.query<DifficultyAreaRow>(
            `SELECT area, fix_commits, total_commits, first_at, last_at
               FROM (
                 SELECT split_part(repo, '/', 2) || ':' || area AS area,
                        fix_commits, total_commits, first_at, last_at,
                        ROW_NUMBER() OVER (PARTITION BY repo ORDER BY fix_commits DESC, total_commits DESC) AS rpr
                   FROM (
                     SELECT repo, area,
                            count(DISTINCT sha) FILTER (WHERE is_fix) AS fix_commits,
                            count(DISTINCT sha)                        AS total_commits,
                            min(authored_at)                           AS first_at,
                            max(authored_at)                           AS last_at
                       FROM (
                         SELECT f.repo_full_name AS repo,
                                array_to_string((string_to_array(f.file_path, '/'))[1:2], '/') AS area,
                                c.sha, c.authored_at,
                                c.message ~* '\\y(fix|bug|hotfix|revert)' AS is_fix
                           FROM repo_commit_files f
                           JOIN repo_commits c
                             ON c.user_id = f.user_id
                            AND c.repo_full_name = f.repo_full_name
                            AND c.sha = f.commit_sha
                          WHERE f.user_id = $1
                            AND f.repo_full_name = ANY($2::text[])
                            AND f.file_path NOT IN ('yarn.lock', 'package-lock.json', 'pnpm-lock.yaml')
                       ) t
                      GROUP BY repo, area
                     HAVING count(DISTINCT sha) FILTER (WHERE is_fix) > 0
                   ) g
               ) ranked
              WHERE rpr <= 3
              ORDER BY fix_commits DESC, total_commits DESC
              LIMIT $3`,
            [userId, repoNames, limit],
        )).rows;
    }

    async getCommitSpan(userId: string, repoNames: readonly string[]): Promise<CommitSpanRow | null> {
        const spanRows = (await this.pool.query<CommitSpanRow>(
            `SELECT min(authored_at) AS first_commit_at,
                    max(authored_at) AS last_commit_at,
                    count(*)         AS total
               FROM repo_commits
              WHERE user_id = $1 AND repo_full_name = ANY($2::text[])
             HAVING count(*) > 0`,
            [userId, repoNames],
        )).rows;
        return spanRows[0] ?? null;
    }

    async listCodeStackEvidence(userId: string, repoNames: readonly string[]): Promise<VerifiedStackEvidenceRow[]> {
        const { rows } = await this.pool.query<{ canonical_name: string; version: string | null; purl: string | null; file_path: string | null; line_start: number | null }>(
            `SELECT o.canonical_name, te.version, te.purl, te.file_path, te.line_start
               FROM technology_evidence te
               JOIN technology_ontology o ON o.id = te.technology_id
              WHERE te.user_id = $1
                AND te.repo_full_name = ANY($2::text[])
                AND te.source_layer = ANY($3)`,
            [userId, repoNames, CODE_LAYERS],
        );
        return rows.map((r) => ({
            canonicalName: r.canonical_name,
            version:       r.version,
            purl:          r.purl,
            filePath:      r.file_path,
            lineStart:     r.line_start,
        }));
    }

    async getRollupDirection(userId: string): Promise<RollupDirection | null> {
        const seniorityRow = await this.pool.query<{ direction: RollupDirection | null }>(
            `SELECT direction FROM user_profile_rollup WHERE user_id = $1`,
            [userId],
        );
        return seniorityRow.rows[0]?.direction ?? null;
    }

    async listRepoDigests(userId: string): Promise<RepoDigestRow[]> {
        return (await this.pool.query<RepoDigestRow>(
            `SELECT
                r.id                                                 AS repository_id,
                r.full_name                                          AS full_name,
                r.primary_language                                   AS primary_language,
                r.topics                                             AS topics,
                r.added_at                                           AS added_at,
                r.indexed_at                                         AS indexed_at,
                -- repository_profiles.extracted->'tech_stack' is a JSON array of
                -- strings; coerce to text[] for the digest.
                COALESCE(
                    ARRAY(
                        SELECT jsonb_array_elements_text(
                            COALESCE(rp.extracted -> 'tech_stack', '[]'::jsonb)
                        )
                    ),
                    '{}'::text[]
                )                                                    AS tech_stack,
                rp.classification                                    AS classification
             FROM repositories r
             LEFT JOIN repository_profiles rp
               ON rp.user_id = r.user_id AND rp.repo_full_name = r.full_name
             WHERE r.user_id = $1
             ORDER BY r.full_name`,
            [userId],
        )).rows;
    }

    async listDescriptionEmbeddings(userId: string): Promise<DescriptionEmbeddingRow[]> {
        return (await this.pool.query<DescriptionEmbeddingRow>(
            `SELECT
                rp.repo_full_name           AS repo_full_name,
                rpe.embedding::text         AS embedding
             FROM repository_profile_embeddings rpe
             JOIN repository_profiles rp ON rp.id = rpe.profile_id
             WHERE rpe.user_id = $1
               AND rpe.chunk_type = 'description'`,
            [userId],
        )).rows;
    }

    async listRoleSignalRows(userId: string): Promise<RoleSignalsRow[]> {
        return (await this.pool.query<RoleSignalsRow>(
            `SELECT
                r.id              AS repository_id,
                r.primary_language AS primary_language,
                r.topics           AS topics,
                COALESCE(ARRAY(
                    SELECT jsonb_array_elements_text(COALESCE(rp.extracted -> 'tech_stack', '[]'::jsonb))
                ), '{}'::text[]) AS tech_stack,
                s.archetype_signals AS archetype_signals,
                s.evidence_topology AS evidence_topology,
                (
                    SELECT jsonb_object_agg(fc, cnt) FROM (
                        SELECT d.metadata->>'fileClass' AS fc, count(*) AS cnt
                        FROM document_embeddings d
                        WHERE d.user_id = r.user_id
                          AND d.repo_full_name = r.full_name
                          AND d.metadata->>'fileClass' IS NOT NULL
                        GROUP BY d.metadata->>'fileClass'
                    ) t
                ) AS file_class_counts
             FROM repositories r
             LEFT JOIN repository_profiles rp ON rp.user_id = r.user_id AND rp.repo_full_name = r.full_name
             LEFT JOIN repo_sync_state    s  ON s.user_id  = r.user_id AND s.repo_full_name  = r.full_name
             WHERE r.user_id = $1`,
            [userId],
        )).rows;
    }

    async getCaseStudyHeader(projectId: string): Promise<CaseStudyHeaderRow | null> {
        const res = await this.pool.query<CaseStudyHeaderRow>(
            `SELECT tagline, pitch, case_study_generated_at FROM projects WHERE id = $1`,
            [projectId],
        );
        return res.rows[0] ?? null;
    }

    async listCaseStudySections(projectId: string): Promise<CaseStudySectionRows> {
        const [decisions, highlights, challenges, stack] = await Promise.all([
            this.pool.query<CaseStudySectionRows['decisions'][number]>(
                `SELECT title, context, decision, consequences, confidence, source_signals
                   FROM project_decisions WHERE project_id = $1 ORDER BY order_index`,
                [projectId],
            ),
            this.pool.query<CaseStudySectionRows['highlights'][number]>(
                `SELECT title, description, source_signals
                   FROM project_highlights WHERE project_id = $1 ORDER BY order_index`,
                [projectId],
            ),
            this.pool.query<CaseStudySectionRows['challenges'][number]>(
                `SELECT problem, solution, source_signals
                   FROM project_challenges WHERE project_id = $1 ORDER BY order_index`,
                [projectId],
            ),
            this.pool.query<CaseStudySectionRows['stack'][number]>(
                `SELECT category, name, justification, source_signals
                   FROM project_stack_items WHERE project_id = $1 ORDER BY order_index`,
                [projectId],
            ),
        ]);
        return { decisions: decisions.rows, highlights: highlights.rows, challenges: challenges.rows, stack: stack.rows };
    }

    async listGithubRepoIds(userId: string, fullNames: readonly string[]): Promise<GithubRepoIdRow[]> {
        return (await this.pool.query<GithubRepoIdRow>(
            `SELECT full_name, github_repo_id::text AS github_repo_id
               FROM repositories
              WHERE user_id = $1 AND full_name = ANY($2::text[]) AND github_repo_id IS NOT NULL`,
            [userId, [...fullNames]],
        )).rows;
    }
}
