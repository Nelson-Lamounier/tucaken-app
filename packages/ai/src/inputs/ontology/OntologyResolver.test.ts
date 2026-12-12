/** @format */
import { describe, it, expect } from '@jest/globals';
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

// The alias map as SkillOntologyRepository.loadAliasMap returns it (the
// repository's own SQL is covered by its tests in @tucaken/db).
describe('OntologyResolver fed by a skill alias map', () => {
    it('resolves a raw skill variant to one canonical id', () => {
        const aliasMap = new Map([
            ['k8s networking', 'sk-1'],
            ['kubernetes networking', 'sk-1'],
        ]);
        const resolver = new OntologyResolver(aliasMap);
        expect(resolver.resolve('K8s Networking')).toBe('sk-1'); // normalizeAlias lowercases
        expect(resolver.resolve('unknown skill')).toBeNull();
    });
});
