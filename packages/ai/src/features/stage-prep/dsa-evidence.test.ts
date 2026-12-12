import { describe, it, expect } from '@jest/globals';
import { DsaTopicResolver } from './dsa-evidence.js';

describe('DsaTopicResolver', () => {
  const r = new DsaTopicResolver(new Set(['dsa_graph_traversal', 'dsa_heaps']));
  it('resolves a known canonical', () => expect(r.resolve('dsa_graph_traversal')).toBe('dsa_graph_traversal'));
  it('drops an unknown hint (never invents)', () => expect(r.resolve('dsa_made_up')).toBeNull());
});
