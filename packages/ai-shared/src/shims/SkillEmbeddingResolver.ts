/** @format */
import type { Pool } from 'pg';

import { DEFAULT_SKILL_MATCH_THRESHOLD, SkillEmbeddingResolver as AiSkillEmbeddingResolver } from '@tucaken/ai';
import { PgSkillVectorRepository } from '@tucaken/db';

export { DEFAULT_SKILL_MATCH_THRESHOLD };

/**
 * @deprecated transitional — removed when ingestion and job-strategist are
 * repointed (Phase 4): build `SkillEmbeddingResolver` from `@tucaken/ai` with
 * a `PgSkillVectorRepository`.
 */
export class SkillEmbeddingResolver extends AiSkillEmbeddingResolver {
    constructor(pool: Pool, threshold: number = DEFAULT_SKILL_MATCH_THRESHOLD) {
        super(new PgSkillVectorRepository(pool), threshold);
    }
}
