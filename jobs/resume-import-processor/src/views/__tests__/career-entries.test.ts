/** @format */
import { describe, it, expect } from '@jest/globals';

import { toCareerEntryWrites } from '../career-entries.js';
import type { ExtractedCareerData } from '../../ai/outputs/agents/extract-career.js';

const makeData = (overrides: Partial<ExtractedCareerData> = {}): ExtractedCareerData => ({
  profile: { name: 'N', title: 'T', email: 'e@x.com', location: 'L' },
  summary: 's',
  experience: [],
  skills: [],
  education: [],
  certifications: [],
  projects: [],
  keyAchievements: [],
  ...overrides,
});

describe('toCareerEntryWrites', () => {
  it('emits one typed entry per item, in section order, with per-section display order', () => {
    const exp0 = { company: 'AWS', title: 'Associate', period: '2022 -', highlights: ['h'], confidenceFlags: [] };
    const exp1 = { company: 'Old', title: 'Dev', period: '2019', highlights: [], confidenceFlags: [] };
    const skill = { category: 'Kubernetes & GitOps', skills: ['kubeadm'] };
    const cert = { name: 'AWS DevOps Pro', year: '2025', issuer: 'AWS' };
    const ach = { achievement: 'Did X' };

    const writes = toCareerEntryWrites(makeData({
      experience: [exp0, exp1], skills: [skill, skill], certifications: [cert], keyAchievements: [ach],
    }));

    expect(writes).toEqual([
      { entryType: 'experience', rawData: exp0, displayOrder: 0 },
      { entryType: 'experience', rawData: exp1, displayOrder: 1 },
      { entryType: 'skill', rawData: skill, displayOrder: 0 },
      { entryType: 'skill', rawData: skill, displayOrder: 0 },
      { entryType: 'certification', rawData: cert, displayOrder: 0 },
      { entryType: 'achievement', rawData: ach, displayOrder: 0 },
    ]);
  });

  it('returns nothing for empty career data', () => {
    expect(toCareerEntryWrites(makeData())).toEqual([]);
  });
});
