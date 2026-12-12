/**
 * @format
 * Pool-signature shims for the stage-prep feature in `@tucaken/ai`.
 *
 * @deprecated transitional — removed when the ingestion job is repointed
 * (Phase 4): call the `@tucaken/ai` functions with repositories.
 */
import type { Pool } from 'pg';

import { runStoryMining as aiRunStoryMining } from '@tucaken/ai';

import { RdsStoryCandidateRepository } from './story-mining-persistence.js';

export { RdsAiEvidenceRepository, RdsDsaEvidenceRepository } from '@tucaken/db';

export const runStoryMining = (pool: Pool, userId: string, repoFullName: string): Promise<number> =>
    aiRunStoryMining(new RdsStoryCandidateRepository(pool), userId, repoFullName);
