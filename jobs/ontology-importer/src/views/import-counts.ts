/** @format */
import type { ImportRunCounts } from '@tucaken/db/domain/ontology-import';

/** A zeroed counter set for one import run. */
export const emptyCounts = (): ImportRunCounts => ({
    entriesFetched: 0, entriesInserted: 0, entriesUpdated: 0, entriesDeactivated: 0,
    aliasMerges: 0, unresolvedCount: 0, reviewQueueAdded: 0,
});
