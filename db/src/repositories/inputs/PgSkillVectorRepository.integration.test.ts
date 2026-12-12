/**
 * @format
 * Runs against the local stack: `just stack-up && just db-it`. Embeds two
 * seeded canonical skills for the test and restores them to NULL after, so
 * the local ontology stays as seeded.
 */
import { afterAll, beforeAll, describe, expect, it } from '@jest/globals';

import { testPool } from '../../client/test-pool';
import { unitVector } from '../../client/test-fixtures';
import { PgSkillVectorRepository } from './PgSkillVectorRepository';
import { SkillOntologyRepository } from './SkillOntologyRepository';

describe('PgSkillVectorRepository (integration)', () => {
    const pool = testPool();
    const repo = new PgSkillVectorRepository(pool);
    let targets: { id: string; canonicalName: string }[] = [];

    beforeAll(async () => {
        const ontology = new SkillOntologyRepository(pool);
        targets = await ontology.loadCanonicalsNeedingEmbedding(2);
        expect(targets).toHaveLength(2);
        await ontology.updateEmbedding(targets[0].id, unitVector(3));
        await ontology.updateEmbedding(targets[1].id, unitVector(4));
    });

    afterAll(async () => {
        await pool.query(`UPDATE skill_ontology SET embedding = NULL WHERE id = ANY($1::uuid[])`, [targets.map((t) => t.id)]);
        await pool.end();
    });

    it('returns the nearest embedded canonical with its similarity', async () => {
        const match = await repo.nearestCanonical(unitVector(4));

        expect(match?.canonical).toBe(targets[1].canonicalName);
        expect(match?.similarity).toBeCloseTo(1, 6);
    });

    it('returns the nearest even when it is far, leaving the threshold to the caller', async () => {
        const match = await repo.nearestCanonical(unitVector(900));

        expect(match).not.toBeNull();
        expect(match?.similarity).toBeLessThan(0.5);
    });
});
