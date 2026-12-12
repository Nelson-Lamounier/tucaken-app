/**
 * @format
 * Runs against the local stack: `just stack-up && just db-it`.
 * Covers the ontology-importer's maintenance SQL: the prose-safe tagging pass
 * (list untagged, record a verdict) and the curated technology read the skill
 * import derives from. Rows use unique names so seeded reference data in the
 * shared database cannot interfere.
 */
import { randomUUID } from 'node:crypto';

import { afterAll, describe, expect, it } from '@jest/globals';

import { testPool } from '../../client/test-pool';
import { PgAliasProseSafeRepository } from './PgAliasProseSafeRepository';
import { PgCuratedTechnologyReader } from './PgCuratedTechnologyReader';

describe('ontology maintenance repositories (integration)', () => {
    const pool = testPool();
    const tag = randomUUID().slice(0, 8);
    const created: string[] = [];

    const addTechnology = async (curation: 'curated' | 'auto_imported', aliases: readonly string[]): Promise<string> => {
        const name = `it-${tag}-${created.length}`;
        const { rows } = await pool.query<{ id: string }>(
            `INSERT INTO technology_ontology (canonical_name, display_name, category, curation_level)
             VALUES ($1, $1, 'language', $2) RETURNING id`,
            [name, curation],
        );
        const id = rows[0].id;
        created.push(id);
        for (const alias of aliases) {
            await pool.query(`INSERT INTO technology_aliases (alias, technology_id) VALUES ($1, $2)`, [alias, id]);
        }
        return name;
    };

    afterAll(async () => {
        await pool.query(`DELETE FROM technology_aliases WHERE technology_id = ANY($1::uuid[])`, [created]);
        await pool.query(`DELETE FROM technology_ontology WHERE id = ANY($1::uuid[])`, [created]);
        await pool.end();
    });

    it('lists untagged aliases with their canonical, then drops each one once a verdict is recorded', async () => {
        const repo = new PgAliasProseSafeRepository(pool);
        const canonical = await addTechnology('auto_imported', [`${tag}-safe`, `${tag}-unsafe`, `${tag}-unsure`]);

        const untagged = (await repo.listUntagged(100_000)).filter((a) => a.alias.startsWith(tag));
        expect(untagged).toEqual([
            { alias: `${tag}-safe`, canonical, category: 'language' },
            { alias: `${tag}-unsafe`, canonical, category: 'language' },
            { alias: `${tag}-unsure`, canonical, category: 'language' },
        ]);

        await repo.setProseSafe(`${tag}-safe`, true);
        await repo.setProseSafe(`${tag}-unsafe`, false);
        await repo.setProseSafe(`${tag}-unsure`, null);

        const { rows } = await pool.query<{ alias: string; prose_safe: boolean | null }>(
            `SELECT alias, prose_safe FROM technology_aliases WHERE alias LIKE $1 ORDER BY alias`,
            [`${tag}-%`],
        );
        expect(rows).toEqual([
            { alias: `${tag}-safe`, prose_safe: true },
            { alias: `${tag}-unsafe`, prose_safe: false },
            { alias: `${tag}-unsure`, prose_safe: null },
        ]);
        // A null verdict stays untagged, so a re-run retries it.
        const remaining = (await repo.listUntagged(100_000)).filter((a) => a.alias.startsWith(tag));
        expect(remaining.map((a) => a.alias)).toEqual([`${tag}-unsure`]);
    });

    it('reads only active curated technologies, with aliases aggregated and none as an empty list', async () => {
        const reader = new PgCuratedTechnologyReader(pool);
        const withAliases = await addTechnology('curated', [`${tag}-a1`, `${tag}-a2`]);
        const bare = await addTechnology('curated', []);
        const imported = await addTechnology('auto_imported', [`${tag}-x`]);

        const rows = (await reader.listCuratedTechnologies()).filter((r) => r.canonical_name.startsWith(`it-${tag}`));
        const byName = new Map(rows.map((r) => [r.canonical_name, r]));

        expect([...(byName.get(withAliases)?.aliases ?? [])].sort()).toEqual([`${tag}-a1`, `${tag}-a2`]);
        expect(byName.get(bare)).toEqual({ canonical_name: bare, category: 'language', aliases: [] });
        expect(byName.has(imported)).toBe(false);
    });
});
