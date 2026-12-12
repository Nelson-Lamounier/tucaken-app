/**
 * @format
 * Career-entry persistence with replace-by-identity reconciliation, plus the
 * enrichment status writes on user_career_history.
 *
 * Invariant: user_career_history holds ONE logical career record per user.
 * A re-imported resume must not accumulate duplicate entries alongside the
 * rows a previous import created (the loader reads every row for the user,
 * with no import filter). Within one transaction `replaceForImport`:
 *
 *   1. deletes rows from THIS import_id (a retried job re-creates cleanly),
 *   2. deletes rows from ANY prior import whose identity matches an incoming
 *      entry (the new upload wins for entries it contains; entries the new
 *      resume omits are preserved),
 *   3. inserts the incoming entries,
 *   4. records created experience ids on resume_imports.
 *
 * Identity is type-specific (company+title, degree+institution, name,
 * category, achievement text), normalised identically in TS and SQL:
 * lowercase, trimmed, internal whitespace collapsed. Both halves live here
 * so they cannot drift apart.
 */
import type { Pool, PoolClient } from 'pg';

import type {
    CareerEntryWrite,
    CareerExperienceRow,
    EnrichmentSkipReason,
    ICareerEntryRepository,
    PersistTimer,
} from '../../contracts/outputs/resume-import';

const NORM_SQL = (expr: string): string =>
    `regexp_replace(lower(btrim(coalesce(${expr}, ''))), '\\s+', ' ', 'g')`;

const IDENTITY_SQL: Record<string, string> = {
    experience: `${NORM_SQL("raw_data->>'company'")} || '|' || ${NORM_SQL("raw_data->>'title'")}`,
    education: `${NORM_SQL("raw_data->>'degree'")} || '|' || ${NORM_SQL("raw_data->>'institution'")}`,
    certification: NORM_SQL("raw_data->>'name'"),
    skill: NORM_SQL("raw_data->>'category'"),
    project: NORM_SQL("raw_data->>'name'"),
    achievement: NORM_SQL("raw_data->>'achievement'"),
};

const norm = (value: unknown): string =>
    typeof value === 'string' ? value.trim().toLowerCase().replace(/\s+/g, ' ') : '';

/** Identity fields per entry type, mirroring IDENTITY_SQL. */
const IDENTITY_FIELDS: Record<string, readonly string[]> = {
    experience:    ['company', 'title'],
    education:     ['degree', 'institution'],
    certification: ['name'],
    skill:         ['category'],
    project:       ['name'],
    achievement:   ['achievement'],
};

/**
 * Normalised identity key for a career entry, mirroring IDENTITY_SQL.
 * Returns null when every identity field is blank -- a null key is never
 * used for deletion, so a garbled entry can only add a row, not wipe one.
 */
export const careerIdentityKey = (
    entryType: string,
    rawData: Record<string, unknown>,
): string | null => {
    const fields = IDENTITY_FIELDS[entryType];
    if (!fields) return null;
    const key = fields.map((field) => norm(rawData[field])).join('|');
    return key.replace(/\|/g, '') === '' ? null : key;
};

const NO_TIMER: PersistTimer = () => () => undefined;

const SKIP_SQL: Record<EnrichmentSkipReason, string> = {
    free_tier_limit: `UPDATE user_career_history
              SET enrichment_status = 'skipped',
                  enrichment_skipped_reason = 'free_tier_limit',
                  updated_at = NOW()
            WHERE id = $1::uuid`,
    no_search_results: `UPDATE user_career_history
              SET enrichment_status = 'skipped',
                  enrichment_skipped_reason = 'no_search_results',
                  updated_at = NOW()
            WHERE id = $1::uuid`,
};

const keysByEntryType = (entries: readonly CareerEntryWrite[]): Map<string, string[]> => {
    const keysByType = new Map<string, string[]>();
    for (const entry of entries) {
        const key = careerIdentityKey(entry.entryType, entry.rawData);
        if (key === null) continue;
        const keys = keysByType.get(entry.entryType) ?? [];
        keys.push(key);
        keysByType.set(entry.entryType, keys);
    }
    return keysByType;
};

const reconcileAndInsert = async (
    client: PoolClient,
    userId: string,
    importId: string,
    entries: readonly CareerEntryWrite[],
    timer: PersistTimer,
): Promise<string[]> => {
    // 1. Retry idempotency: a re-run of this import starts from a clean slate.
    const stopRetry = timer('reconcile_career');
    await client.query(
        `DELETE FROM user_career_history WHERE user_id = $1::uuid AND import_id = $2::uuid`,
        [userId, importId],
    );

    // 2. Replace-by-identity: prior imports' rows matching an incoming entry go.
    for (const [entryType, keys] of keysByEntryType(entries)) {
        const identitySql = IDENTITY_SQL[entryType];
        if (!identitySql) continue;
        await client.query(
            `DELETE FROM user_career_history
        WHERE user_id = $1::uuid AND entry_type = $2 AND ${identitySql} = ANY($3::text[])`,
            [userId, entryType, keys],
        );
    }
    stopRetry();

    // 3. Insert the incoming entries.
    const experienceIds: string[] = [];
    for (const entry of entries) {
        const stop = timer('insert_career');
        const result = await client.query<{ id: string }>(
            `INSERT INTO user_career_history
             (user_id, import_id, entry_type, raw_data, display_order)
       VALUES ($1::uuid, $2::uuid, $3, $4, $5)
       RETURNING id`,
            [userId, importId, entry.entryType, JSON.stringify(entry.rawData), entry.displayOrder],
        );
        stop();
        const row = result.rows[0];
        if (!row) throw new Error('persistCareerEntries: INSERT returned no row');
        if (entry.entryType === 'experience') experienceIds.push(row.id);
    }

    // 4. Track created experience rows on the import record.
    await client.query(
        `UPDATE resume_imports SET career_entries_created = $1 WHERE id = $2::uuid`,
        [experienceIds, importId],
    );

    return experienceIds;
};

/** user_career_history writes and reads of the resume import + enrichment jobs. */
export class PgCareerEntryRepository implements ICareerEntryRepository {
    constructor(private readonly pool: Pool) {}

    async replaceForImport(
        userId: string,
        importId: string,
        entries: readonly CareerEntryWrite[],
        timer: PersistTimer = NO_TIMER,
    ): Promise<string[]> {
        const client = await this.pool.connect();
        try {
            await client.query('BEGIN');
            const experienceIds = await reconcileAndInsert(client, userId, importId, entries, timer);
            await client.query('COMMIT');
            return experienceIds;
        } catch (err) {
            await client.query('ROLLBACK').catch(() => undefined);
            throw err;
        } finally {
            client.release();
        }
    }

    async listExperienceEntries<T>(importId: string, userId: string): Promise<CareerExperienceRow<T>[]> {
        const result = await this.pool.query<CareerExperienceRow<T>>(
            `SELECT id, raw_data
       FROM user_career_history
      WHERE import_id = $1::uuid
        AND user_id   = $2::uuid
        AND entry_type = 'experience'
      ORDER BY display_order, created_at`,
            [importId, userId],
        );
        return result.rows;
    }

    async countEnrichedExperience(userId: string): Promise<number> {
        const result = await this.pool.query<{ count: string }>(
            `SELECT COUNT(*) AS count FROM user_career_history
      WHERE user_id = $1::uuid AND entry_type = 'experience' AND enrichment_status = 'complete'`,
            [userId],
        );
        return Number.parseInt(result.rows[0]?.count ?? '0', 10);
    }

    async markEnrichmentSkipped(careerEntryId: string, reason: EnrichmentSkipReason): Promise<void> {
        await this.pool.query(SKIP_SQL[reason], [careerEntryId]);
    }

    async markEnriching(careerEntryId: string): Promise<void> {
        await this.pool.query(
            `UPDATE user_career_history
            SET enrichment_status = 'enriching', updated_at = NOW()
          WHERE id = $1::uuid`,
            [careerEntryId],
        );
    }

    async markEnrichmentFailed(careerEntryId: string): Promise<void> {
        await this.pool.query(
            `UPDATE user_career_history
              SET enrichment_status = 'failed', updated_at = NOW()
            WHERE id = $1::uuid`,
            [careerEntryId],
        );
    }

    async markEnrichmentComplete(careerEntryId: string, enrichedJson: string): Promise<void> {
        await this.pool.query(
            `UPDATE user_career_history
              SET enrichment_status = 'complete',
                  enriched_data     = $1,
                  updated_at        = NOW()
            WHERE id = $2::uuid`,
            [enrichedJson, careerEntryId],
        );
    }
}
