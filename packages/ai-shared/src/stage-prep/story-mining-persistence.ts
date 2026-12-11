/**
 * @format
 * Story-mining persistence lives in `@tucaken/db`; this subclass pins the
 * candidate payload to the `StoryCandidate` shape.
 */
import { RdsStoryCandidateRepository as DbStoryCandidateRepository } from '@tucaken/db';

import type { StoryCandidate } from './story-mining-types.js';

/**
 * @deprecated transitional — removed when the ingestion job is repointed
 * to `@tucaken/db` `RdsStoryCandidateRepository<StoryCandidate>` (Phase 4).
 */
export class RdsStoryCandidateRepository extends DbStoryCandidateRepository<StoryCandidate> {}
