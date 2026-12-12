/** @format */
import type { Pool } from 'pg';

import type { IAliasProseSafeRepository, UntaggedAlias } from '../../contracts/inputs/ontology-maintenance';

/**
 * technology_aliases.prose_safe for the one-shot tagging job. Listing only the
 * NULL rows makes the job resumable: each pass re-queries the shrinking set.
 */
export class PgAliasProseSafeRepository implements IAliasProseSafeRepository {
    constructor(private readonly pool: Pool) {}

    async listUntagged(limit: number): Promise<UntaggedAlias[]> {
        const { rows } = await this.pool.query<{ alias: string; canonical: string; category: string }>(
            `SELECT a.alias, o.canonical_name AS canonical, o.category
                   FROM technology_aliases a
                   JOIN technology_ontology o ON o.id = a.technology_id
                  WHERE a.prose_safe IS NULL
                  ORDER BY length(a.alias), a.alias
                  LIMIT $1`,
            [limit],
        );
        return rows.map((r) => ({ alias: r.alias, canonical: r.canonical, category: r.category }));
    }

    async setProseSafe(alias: string, proseSafe: boolean | null): Promise<void> {
        await this.pool.query(
            `UPDATE technology_aliases SET prose_safe = $2 WHERE alias = $1`,
            [alias, proseSafe],
        );
    }
}
