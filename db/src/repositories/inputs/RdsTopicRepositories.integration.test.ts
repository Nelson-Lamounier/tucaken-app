/**
 * @format
 * Runs against the local stack: `just stack-up && just db-it`.
 * The topic tables are seeded by the baseline migration; these read them.
 */
import { afterAll, describe, expect, it } from '@jest/globals';

import { testPool } from '../../client/test-pool';
import { RdsAiTopicRepository } from './RdsAiTopicRepository';
import { RdsDsaTopicRepository } from './RdsDsaTopicRepository';

describe('topic repositories (integration)', () => {
    const pool = testPool();

    afterAll(async () => {
        await pool.end();
    });

    it('lists the seeded ai_topics, alphabetical names and by category', async () => {
        const repo = new RdsAiTopicRepository(pool);

        const names = await repo.listCanonicalNames();
        const topics = await repo.listTopics();
        const firstCategory = topics[0].category;

        expect(names.length).toBeGreaterThan(0);
        expect(names).toEqual([...names].sort((a, b) => (a < b ? -1 : 1)));
        expect(topics).toHaveLength(names.length);
        expect(Array.isArray(topics[0].jdSignalKeywords)).toBe(true);
        expect((await repo.listByCategory(firstCategory)).every((t) => t.category === firstCategory)).toBe(true);
    });

    it('lists the seeded dsa_topics with prerequisites', async () => {
        const repo = new RdsDsaTopicRepository(pool);

        const topics = await repo.listTopics();

        expect(topics.length).toBeGreaterThan(0);
        expect(Array.isArray(topics[0].prerequisites)).toBe(true);
        expect((await repo.listByCategory(topics[0].category)).length).toBeGreaterThan(0);
        expect(await repo.listByCategory('no-such-category')).toEqual([]);
    });
});
