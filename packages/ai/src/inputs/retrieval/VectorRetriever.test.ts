/** @format */
import { describe, expect, it, jest } from '@jest/globals';
import type { ChunkHitRow, ChunkNeighbourRow, IVectorSearch, ProfileHitRow } from '@tucaken/db/contracts';

import type { IEmbeddingProvider } from '../embedding/IEmbeddingProvider.js';
import { VectorRetriever } from './VectorRetriever.js';

const EMBEDDING = [0.1, 0.2];

const profileRow = (over: Partial<ProfileHitRow> = {}): ProfileHitRow => ({
    content: 'profile', chunk_type: 'highlight', metadata: {}, repo_full_name: 'o/r',
    domain: 'devops', tech_stack: ['Go'], archetype_signals: null, evidence_topology: null,
    primary_language: 'Go', score: '1.2', ...over,
});

const chunkRow = (over: Partial<ChunkHitRow> = {}): ChunkHitRow => ({
    content: 'chunk', repo_full_name: 'o/r', file_path: 'a.go', chunk_index: 3,
    metadata: { fileClass: 'source' }, score: '0.7', ...over,
});

const setup = (profiles: ProfileHitRow[], hits: ChunkHitRow[], neighbours: ChunkNeighbourRow[] = []) => {
    const searchProfiles = jest.fn<IVectorSearch['searchProfiles']>(async () => profiles);
    const searchChunks = jest.fn<IVectorSearch['searchChunks']>(async () => ({ hits, neighbours }));
    const embedder = { embed: jest.fn(async () => EMBEDDING), dimension: 2 } as unknown as IEmbeddingProvider;
    return { retriever: new VectorRetriever({ searchProfiles, searchChunks }, embedder), searchProfiles, searchChunks };
};

describe('VectorRetriever', () => {
    it('searches both layers with the query embedding and default limits', async () => {
        const { retriever, searchProfiles, searchChunks } = setup([], []);
        await retriever.retrieve('u1', 'kubernetes', { filterByDomain: 'devops', boostByRepoSignals: ['has_ci'] });

        expect(searchProfiles).toHaveBeenCalledWith({
            userId: 'u1', embedding: EMBEDDING, limit: 5, profileWeight: 1.5,
            filters: {
                filterByDomain: 'devops', filterByTechStack: undefined,
                filterByRepoSignals: undefined, filterByPrimaryLanguage: undefined,
            },
        });
        expect(searchChunks).toHaveBeenCalledWith({
            userId: 'u1', embedding: EMBEDDING, queryText: 'kubernetes', candidatePool: 20, limit: 5,
            fileClasses: undefined, docTypes: undefined, neighbourRadius: 1,
        });
    });

    it('merges both layers sorted by score, boosting profiles per matched signal', async () => {
        const { retriever } = setup(
            [profileRow({ score: '0.6', archetype_signals: { has_ci: true }, evidence_topology: { has_iac: 'true' } })],
            [chunkRow({ score: '0.7' })],
        );
        const out = await retriever.retrieve('u1', 'q', { boostByRepoSignals: ['has_ci', 'has_iac', 'has_tests'] });

        expect(out.map((p) => p.source)).toEqual(['profile', 'chunk']);
        expect(out[0]?.score).toBeCloseTo(0.72, 10); // 0.6 × (1 + 0.1 × 2)
    });

    it('weights chunks by file class', async () => {
        const { retriever } = setup([], [chunkRow({ score: '0.8', metadata: { fileClass: 'test' } })]);
        const [chunk] = await retriever.retrieve('u1', 'q');

        expect(chunk?.score).toBeCloseTo(0.48, 10);
        expect(chunk?.metadata.fileClass).toBe('test');
    });

    it('ranks neighbours just below their anchor and skips primary hits', async () => {
        const neighbour = (idx: number): ChunkNeighbourRow =>
            ({ content: `n${idx}`, repo_full_name: 'o/r', file_path: 'a.go', chunk_index: idx, metadata: {} });
        const { retriever } = setup([], [chunkRow({ score: '0.7' })], [neighbour(2), neighbour(3), neighbour(4)]);
        const out = await retriever.retrieve('u1', 'q');

        expect(out.map((p) => p.metadata.chunk_index)).toEqual([3, 2, 4]);
        expect(out[1]?.score).toBeCloseTo(0.699, 10);
        expect(out[1]?.metadata.neighbourOf).toBe('a.go#3');
    });
});
