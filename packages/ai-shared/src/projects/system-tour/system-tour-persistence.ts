/**
 * @format
 * Persistence for the per-project System Tour (S7a). The SQL and its RLS
 * handling live in `@tucaken/db` `RdsSystemTourRepository`; this subclass
 * pins the payload to the `SystemTour` shape.
 */
import { RdsSystemTourRepository as DbSystemTourRepository } from '@tucaken/db';

import type { SystemTour } from './system-tour-types.js';

/**
 * @deprecated transitional — removed when the case-study job is repointed
 * to `@tucaken/db` `RdsSystemTourRepository<SystemTour>` (Phase 4).
 */
export class RdsSystemTourRepository extends DbSystemTourRepository<SystemTour> {}
