/** @format */
import { describe, it, expect, jest } from '@jest/globals';
import { SkillOntologyRepository } from '@tucaken/db';
import { OntologyResolver, normalizeAlias } from './OntologyResolver.js';

describe('normalizeAlias', () => {
    it('lowercases and trims', () => {
        expect(normalizeAlias('  React.JS ')).toBe('react.js');
    });
});

describe('OntologyResolver', () => {
    const resolver = new OntologyResolver(new Map([
        ['k8s', 'tech-kube'],
        ['kubernetes', 'tech-kube'],
        ['react', 'tech-react'],
    ]));

    it('resolves a known alias to its technology id', () => {
        expect(resolver.resolve('Kubernetes')).toBe('tech-kube');
        expect(resolver.resolve('K8s')).toBe('tech-kube');
    });

    it('returns null for an unknown token (strict — no fuzzy)', () => {
        expect(resolver.resolve('reach')).toBeNull();
        expect(resolver.resolve('kubernetex')).toBeNull();
    });

    it('normalizes input before lookup', () => {
        expect(resolver.resolve('  REACT ')).toBe('tech-react');
    });
});

// Moved from SkillOntologyRepository.test.ts when the repository moved to @tucaken/db:
// it exercises the resolver (AI side) fed by the repository (db side).
function fakePool(rows: unknown[]) {
    return { query: jest.fn(async () => ({ rows })) } as never;
}

describe('OntologyResolver fed by SkillOntologyRepository', () => {
    it('feeds the generic OntologyResolver: a raw skill variant resolves to one canonical id', async () => {
        const repo = new SkillOntologyRepository(fakePool([
            { alias: 'k8s networking', skill_id: 'sk-1' },
            { alias: 'kubernetes networking', skill_id: 'sk-1' },
        ]));
        const resolver = new OntologyResolver(await repo.loadAliasMap());
        expect(resolver.resolve('K8s Networking')).toBe('sk-1'); // normalizeAlias lowercases
        expect(resolver.resolve('unknown skill')).toBeNull();
    });

});
