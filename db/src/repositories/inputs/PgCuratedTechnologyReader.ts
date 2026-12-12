/** @format */
import type { Pool } from 'pg';

import type { CuratedTechnologyRow, ICuratedTechnologyReader } from '../../contracts/inputs/ontology-maintenance';

/** Active curated technology_ontology rows with their aliases aggregated. */
export class PgCuratedTechnologyReader implements ICuratedTechnologyReader {
    constructor(private readonly pool: Pool) {}

    async listCuratedTechnologies(): Promise<CuratedTechnologyRow[]> {
        const { rows } = await this.pool.query<{ canonical_name: string; category: string; aliases: string[] }>(
            `SELECT o.canonical_name, o.category,
                    coalesce(array_agg(a.alias) FILTER (WHERE a.alias IS NOT NULL), '{}') AS aliases
               FROM technology_ontology o
               LEFT JOIN technology_aliases a ON a.technology_id = o.id
              WHERE o.is_active AND o.curation_level = 'curated'
              GROUP BY o.canonical_name, o.category`,
        );
        return rows.map((r) => ({ canonical_name: r.canonical_name, category: r.category, aliases: r.aliases ?? [] }));
    }
}
