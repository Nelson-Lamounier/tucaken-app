/**
 * @format
 * Apply the evidence-metadata stamp (verified-authorship + tech signals) onto a
 * user's document_embeddings.metadata, so filter-then-rank retrieval can gate
 * fork/low-trust evidence and pre-filter by tech without a join.
 * See docs/retrieval-filter-then-rank-spec.md (Increment 1).
 *
 * The reads and merges live in `@tucaken/db` `PgEvidenceStampRepository`;
 * this module assembles each repo's signals and builds the stamp. Re-runs
 * idempotently each sync. Fail-open: any error is logged by the caller; a
 * missing source degrades to a conservative stamp.
 */
import type { Pool } from 'pg';

import { PgEvidenceStampRepository } from '@tucaken/db';

import { buildEvidenceStamp, type RepoSignals } from './evidence-metadata-stamp.js';

/** owner/repo → owner. */
const ownerOf = (repoFullName: string): string => repoFullName.split('/')[0] ?? '';

/**
 * Stamp every chunk of every repo the user has ingested. Returns the number of
 * repos stamped. One UPDATE per repo (its whole chunk set) plus one file-tech
 * UPDATE; the stamp keys are merged into existing metadata (`||`), never
 * replacing it.
 *
 * @deprecated transitional — removed when the ingestion job is repointed
 * to `PgEvidenceStampRepository` (Phase 4).
 */
export async function stampUserEvidenceMetadata(pool: Pool, userId: string, onlyRepo?: string): Promise<number> {
    const repo = new PgEvidenceStampRepository(pool);
    const login = await repo.githubLogin(userId);
    const allRepos = await repo.ingestedRepos(userId);
    const repos = onlyRepo ? allRepos.filter((r) => r === onlyRepo) : allRepos;
    if (repos.length === 0) return 0;

    const profiles = await repo.repoProfiles(userId);
    const authored = await repo.authoredRepos(userId, login);
    const techByRepo = await repo.codeTechByRepo(userId);

    let stamped = 0;
    for (const repoFullName of repos) {
        const profile = profiles.get(repoFullName);
        const signals: RepoSignals = {
            repoFullName,
            classification: profile?.classification ?? null,
            qualityScore: profile?.qualityScore ?? null,
            ownerIsUser: login.length > 0 && ownerOf(repoFullName).toLowerCase() === login.toLowerCase(),
            userAuthored: authored.has(repoFullName),
            techStack: techByRepo.get(repoFullName) ?? [],
            domain: null,
        };
        await repo.mergeRepoStamp(userId, repoFullName, buildEvidenceStamp(signals));
        await repo.stampFileTechStack(userId, repoFullName);
        stamped += 1;
    }
    return stamped;
}
