/**
 * @format
 * Postgres + pgvector implementation of `ISkillVectorSearch` (SQL moved
 * verbatim from ai-shared `rds/ontology/SkillEmbeddingResolver.ts`).
 */
import type { Pool } from 'pg';

import type { ISkillVectorSearch, SkillVectorMatch } from '../../contracts/inputs/skill-vector';

export class PgSkillVectorRepository implements ISkillVectorSearch {
    constructor(private readonly pool: Pool) {}

    async nearestCanonical(queryVec: readonly number[]): Promise<SkillVectorMatch | null> {
        const literal = `[${queryVec.join(',')}]`;
        const { rows } = await this.pool.query<{ canonical_name: string; similarity: number }>(
            `SELECT canonical_name, 1 - (embedding <=> $1::vector) AS similarity
               FROM skill_ontology
              WHERE embedding IS NOT NULL
              ORDER BY embedding <=> $1::vector
              LIMIT 1`,
            [literal],
        );
        const top = rows[0];
        if (!top) return null;
        return { canonical: top.canonical_name, similarity: top.similarity };
    }
}
