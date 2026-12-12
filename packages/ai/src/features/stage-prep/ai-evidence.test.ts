import { describe, it, expect } from '@jest/globals';
import { AiTopicResolver } from './ai-evidence.js';

describe('AiTopicResolver', () => {
  const r = new AiTopicResolver(new Set(['ai_prompt_caching', 'ai_mcp_integration']));
  it('resolves a known canonical', () => expect(r.resolve('ai_prompt_caching')).toBe('ai_prompt_caching'));
  it('drops an unknown hint (never invents)', () => expect(r.resolve('ai_made_up')).toBeNull());
});
