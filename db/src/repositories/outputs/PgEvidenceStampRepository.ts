/**
 * @format
 * Postgres implementation of `IEvidenceStampRepository` (SQL moved
 * verbatim from ai-shared `projects/evidence/apply-evidence-stamp.ts`).
 * Reads only already-populated tables (repository_profiles,
 * oauth_connections, repo_commits, technology_evidence,
 * document_embeddings), so the stamp back-fills the existing corpus and
 * re-runs idempotently each sync.
 */
import type { Pool } from 'pg';

import type { IEvidenceStampRepository, RepoProfileSignal } from '../../contracts/outputs/evidence-stamp';

/** technology_evidence lanes that represent real code-declared dependencies. */
const CODE_LAYERS = ['syft', 'treesitter', 'iac', 'dockerfile'];

export class PgEvidenceStampRepository implements IEvidenceStampRepository {
    constructor(private readonly pool: Pool) {}

    async githubLogin(userId: string): Promise<string> {
        const { rows } = await this.pool.query<{ username: string }>(
            `SELECT username FROM oauth_connections
              WHERE user_id = $1 AND provider = 'github' AND revoked_at IS NULL
              ORDER BY connected_at DESC NULLS LAST LIMIT 1`,
            [userId],
        );
        return rows[0]?.username ?? '';
    }

    async ingestedRepos(userId: string): Promise<string[]> {
        const { rows } = await this.pool.query<{ repo_full_name: string }>(
            `SELECT DISTINCT repo_full_name FROM document_embeddings WHERE user_id = $1`,
            [userId],
        );
        return rows.map((r) => r.repo_full_name);
    }

    async repoProfiles(userId: string): Promise<Map<string, RepoProfileSignal>> {
        const { rows } = await this.pool.query<{ repo_full_name: string; classification: string | null; quality_score: number | null }>(
            `SELECT repo_full_name, classification, quality_score FROM repository_profiles WHERE user_id = $1`,
            [userId],
        );
        const map = new Map<string, RepoProfileSignal>();
        for (const r of rows) map.set(r.repo_full_name, { classification: r.classification, qualityScore: r.quality_score });
        return map;
    }

    async authoredRepos(userId: string, login: string): Promise<Set<string>> {
        if (login.length === 0) return new Set();
        const { rows } = await this.pool.query<{ repo_full_name: string }>(
            `SELECT DISTINCT repo_full_name FROM repo_commits
              WHERE user_id = $1 AND lower(author_login) = lower($2)`,
            [userId, login],
        );
        return new Set(rows.map((r) => r.repo_full_name));
    }

    async codeTechByRepo(userId: string): Promise<Map<string, string[]>> {
        const { rows } = await this.pool.query<{ repo_full_name: string; tech: string[] }>(
            `SELECT te.repo_full_name, array_agg(DISTINCT lower(o.canonical_name)) AS tech
               FROM technology_evidence te
               JOIN technology_ontology o ON o.id = te.technology_id
              WHERE te.user_id = $1 AND te.source_layer = ANY($2)
              GROUP BY te.repo_full_name`,
            [userId, CODE_LAYERS],
        );
        const map = new Map<string, string[]>();
        for (const r of rows) map.set(r.repo_full_name, r.tech ?? []);
        return map;
    }

    async mergeRepoStamp(userId: string, repo: string, stamp: object): Promise<void> {
        await this.pool.query(
            `UPDATE document_embeddings
                SET metadata = COALESCE(metadata, '{}'::jsonb) || $3::jsonb
              WHERE user_id = $1 AND repo_full_name = $2`,
            [userId, repo, JSON.stringify(stamp)],
        );
    }

    /**
     * File-grained tech: repo-level repo_tech_stack is too coarse for the
     * retrieval pre-filter (one tech anywhere in a ~90-tech monorepo admits
     * every chunk). Set-based: one UPDATE joins the per-file canonical
     * aggregate. Chunks whose file has no code-layer evidence (prose/docs)
     * get no key, so the filter falls back to repo_tech_stack.
     */
    async stampFileTechStack(userId: string, repo: string): Promise<void> {
        await this.pool.query(
            `UPDATE document_embeddings d
                SET metadata = COALESCE(d.metadata, '{}'::jsonb)
                             || jsonb_build_object('file_tech_stack', ft.tech)
               FROM (
                 SELECT te.file_path,
                        array_agg(DISTINCT lower(o.canonical_name)) AS tech
                   FROM technology_evidence te
                   JOIN technology_ontology o ON o.id = te.technology_id
                  WHERE te.user_id = $1 AND te.repo_full_name = $2
                    AND te.source_layer = ANY($3)
                  GROUP BY te.file_path
               ) ft
              WHERE d.user_id = $1 AND d.repo_full_name = $2
                AND d.file_path = ft.file_path`,
            [userId, repo, CODE_LAYERS],
        );
    }
}
