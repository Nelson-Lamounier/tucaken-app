/**
 * @format
 * Fetch the inputs the clustering agent needs from RDS.
 *
 * Reads three things, scoped to a single user:
 *
 *   1. Per-repo digests — one row per `repositories` entry, joined to its
 *      `repository_profiles` extracted JSONB for tech stack and
 *      classification.
 *   2. Description embeddings — `repository_profile_embeddings.embedding`
 *      where `chunk_type='description'`. Used for cosine similarity
 *      signals.
 *   3. The IDs already-confirmed projects own — provided by the persistence
 *      layer; this module is the read path.
 *
 * Hot path is small (≤ a few hundred repos per user); we don't paginate.
 * The SQL lives behind `IProjectContextReader` (`@tucaken/db`).
 */
import type { IProjectContextReader } from '@tucaken/db/contracts';

import type { DescriptionEmbedding } from './clustering-signals.js';
import type { RepoClusteringDigest } from '../types.js';

function shortName(fullName: string): string {
    const idx = fullName.indexOf('/');
    return idx >= 0 ? fullName.slice(idx + 1) : fullName;
}

function parsePgvector(raw: string): number[] {
    // pgvector text format: "[0.1, 0.2, ...]"
    if (!raw || raw.length < 3) return [];
    const inner = raw.slice(1, -1);
    if (!inner) return [];
    const out: number[] = [];
    for (const part of inner.split(',')) {
        const n = Number(part);
        if (Number.isFinite(n)) out.push(n);
    }
    return out;
}

/**
 * Load all repos for a user, with their tech_stack and classification from
 * `repository_profiles` when available. Returns digests in deterministic
 * order (by full_name) so two runs over the same data produce the same
 * prompt input.
 */
export async function loadRepoDigests(
    reader: Pick<IProjectContextReader, 'listRepoDigests'>,
    userId: string,
): Promise<RepoClusteringDigest[]> {
    const rows = await reader.listRepoDigests(userId);

    return rows.map((row) => ({
        repositoryId:    row.repository_id,
        fullName:        row.full_name,
        shortName:       shortName(row.full_name),
        primaryLanguage: row.primary_language,
        topics:          row.topics ?? [],
        firstSeenAt:     row.added_at?.toISOString() ?? null,
        lastSyncedAt:    row.indexed_at?.toISOString() ?? null,
        techStack:       row.tech_stack ?? [],
        classification:  row.classification,
    }));
}

/**
 * Load the description-chunk embeddings for the user's repositories. Repos
 * without a description chunk are simply absent from the result — the
 * cosine-similarity signal skips pairs missing an embedding.
 */
export async function loadDescriptionEmbeddings(
    reader: Pick<IProjectContextReader, 'listDescriptionEmbeddings'>,
    userId: string,
): Promise<DescriptionEmbedding[]> {
    const rows = await reader.listDescriptionEmbeddings(userId);
    return rows.map((row) => ({
        repoFullName: row.repo_full_name,
        embedding:    parsePgvector(row.embedding),
    }));
}
