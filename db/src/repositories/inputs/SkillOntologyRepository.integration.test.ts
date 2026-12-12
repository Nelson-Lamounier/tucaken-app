/**
 * @format
 * Runs against the local stack: `just stack-up && just db-it`. Reads the
 * seeded reference data (db/migrations/001_reference_data.sql); the one write
 * is restored, so the local ontology stays as seeded.
 */
import { afterAll, describe, expect, it } from '@jest/globals';

import { testPool } from '../../client/test-pool';
import { unitVector } from '../../client/test-fixtures';
import { SkillOntologyRepository } from './SkillOntologyRepository';

describe('SkillOntologyRepository (integration)', () => {
    const pool = testPool();
    const repo = new SkillOntologyRepository(pool);

    afterAll(async () => {
        await pool.end();
    });

    it('loads every active canonical name, lowercased', async () => {
        const { rows } = await pool.query<{ n: string }>(
            `SELECT count(*)::text AS n FROM skill_ontology WHERE is_active`,
        );

        const names = await repo.loadCanonicalNames();

        expect(names).toHaveLength(Number(rows[0].n));
        expect(names.every((n) => n === n.toLowerCase())).toBe(true);
    });

    it('maps aliases onto canonical names that exist', async () => {
        const canonicals = new Set(await repo.loadCanonicalNames());

        const aliases = await repo.loadAliasToCanonicalMap();

        expect(aliases.size).toBeGreaterThan(0);
        for (const canonical of aliases.values()) expect(canonicals.has(canonical)).toBe(true);
    });

    it('writes an embedding and stops listing that skill as needing one', async () => {
        const [target] = await repo.loadCanonicalsNeedingEmbedding(1);
        expect(target).toBeDefined();

        try {
            await repo.updateEmbedding(target.id, unitVector(7));
            const pending = await repo.loadCanonicalsNeedingEmbedding(1000);
            expect(pending.some((p) => p.id === target.id)).toBe(false);
        } finally {
            await pool.query(`UPDATE skill_ontology SET embedding = NULL WHERE id = $1`, [target.id]);
        }
    });
});
