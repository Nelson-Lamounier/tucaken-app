/** @format */
import { describe, it, expect, jest } from '@jest/globals';
import type { SkillVectorMatch } from '@tucaken/db/contracts';
import { SkillEmbeddingResolver } from './SkillEmbeddingResolver.js';

const fakeSearch = (match: SkillVectorMatch | null) => {
    const nearestCanonical = jest.fn(async (_vec: readonly number[]) => match);
    return { search: { nearestCanonical }, nearestCanonical };
};

describe('SkillEmbeddingResolver', () => {
    it('returns the nearest canonical when it clears the threshold', async () => {
        const { search, nearestCanonical } = fakeSearch({ canonical: 'aws auto scaling', similarity: 0.89 });
        const resolver = new SkillEmbeddingResolver(search, 0.62);

        expect(await resolver.resolveByVector([0.1, 0.2, 0.3])).toEqual({ canonical: 'aws auto scaling', similarity: 0.89 });
        expect(nearestCanonical).toHaveBeenCalledWith([0.1, 0.2, 0.3]);
    });

    it('returns null when the nearest match is below the threshold (keep raw)', async () => {
        const resolver = new SkillEmbeddingResolver(fakeSearch({ canonical: 'docker security', similarity: 0.41 }).search, 0.62);
        expect(await resolver.resolveByVector([0.1, 0.2])).toBeNull();
    });

    it('returns null when nothing is embedded yet', async () => {
        const resolver = new SkillEmbeddingResolver(fakeSearch(null).search);
        expect(await resolver.resolveByVector([0.1, 0.2])).toBeNull();
    });

    it('returns null for an empty query vector without searching', async () => {
        const { search, nearestCanonical } = fakeSearch(null);
        expect(await new SkillEmbeddingResolver(search).resolveByVector([])).toBeNull();
        expect(nearestCanonical).not.toHaveBeenCalled();
    });
});
