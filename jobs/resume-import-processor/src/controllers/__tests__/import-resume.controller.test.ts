/** @format */
import { describe, it, expect, jest, beforeEach } from '@jest/globals';

const mockExtractCareerData = jest.fn();
const mockGenerateGapAnalysis = jest.fn();
const mockEmbedBaseline = jest.fn();
const mockFanOut = jest.fn();
const mockDocx = jest.fn();
const mockBookUsage = jest.fn();

jest.mock('../../ai/outputs/agents/extract-career.js', () => ({ extractCareerData: mockExtractCareerData }));
jest.mock('../../ai/outputs/agents/gap-analysis.js', () => ({ generateGapAnalysis: mockGenerateGapAnalysis }));
jest.mock('../../ai/inputs/baseline-embed.js', () => ({ embedBaselineEntries: mockEmbedBaseline }));
jest.mock('../../tools/tavily-fanout.js', () => ({ fanOutRoleSearches: mockFanOut }));
jest.mock('../../parsers/docx.js', () => ({ extractTextFromDocx: mockDocx }));
jest.mock('../../parsers/pdf.js', () => ({ extractTextFromPdf: jest.fn() }));
jest.mock('@tucaken/ai', () => ({ bookUsage: mockBookUsage }));

import { runImportResume, type ImportResumeDeps } from '../import-resume.controller.js';

const EXTRACTED = {
  profile: { name: 'N', title: 'T', email: 'e@x.com', location: 'L' },
  summary: 's',
  experience: [{ company: 'AWS', title: 'Engineer', period: '2022 -', highlights: ['h'], confidenceFlags: [] }],
  skills: [], education: [], certifications: [], projects: [], keyAchievements: [],
};

const INPUT = {
  importId: 'imp1', userId: 'u1', s3Key: 'k', contentType: 'application/docx',
  assetsBucketName: 'b', awsRegion: 'eu-west-1',
};

const makeDeps = () => {
  const statuses: string[] = [];
  const imports = {
    updateStatus: jest.fn(async (_id: string, status: string) => { statuses.push(status); }),
    markFailed: jest.fn(),
    saveGapReport: jest.fn(async () => undefined),
  };
  const careers = { replaceForImport: jest.fn(async () => ['ce1']) };
  const deps = {
    imports, careers,
    usage: {}, embed: { tag: 'embed' },
    searchTool: { search: jest.fn() },
    fetchResume: jest.fn(async () => Buffer.from('file')),
    stepTimer: jest.fn(() => () => undefined),
    log: { info: jest.fn(), warn: jest.fn() },
  } as unknown as ImportResumeDeps;
  return { deps, imports, careers, statuses };
};

describe('runImportResume', () => {
  beforeEach(() => {
    jest.clearAllMocks();
    mockDocx.mockResolvedValue('resume text' as never);
    mockExtractCareerData.mockResolvedValue({ data: EXTRACTED, inputTokens: 10, outputTokens: 5 } as never);
    mockBookUsage.mockResolvedValue(undefined as never);
    mockEmbedBaseline.mockResolvedValue(2 as never);
    mockFanOut.mockResolvedValue({ outcomes: [{ roleId: 'ce1', status: 'ok', results: [] }] } as never);
    mockGenerateGapAnalysis.mockResolvedValue({
      data: { perRole: [{ roleId: 'ce1' }] }, inputTokens: 3, outputTokens: 2, groundingMetadata: [],
    } as never);
  });

  it('walks the statuses to ready_for_review, persisting entries and the gap report', async () => {
    const { deps, imports, careers, statuses } = makeDeps();

    await runImportResume(deps, INPUT);

    expect(statuses).toEqual(['parsing', 'extracting_career', 'analyzing', 'ready_for_review']);
    expect(imports.updateStatus).toHaveBeenCalledWith('imp1', 'extracting_career', 'Extracting career data', {
      rawExtractedText: 'resume text', extractionMethod: 'mammoth',
    });
    expect(careers.replaceForImport).toHaveBeenCalledWith('u1', 'imp1', [
      { entryType: 'experience', rawData: EXTRACTED.experience[0], displayOrder: 0 },
    ], expect.any(Function));
    expect(imports.updateStatus).toHaveBeenCalledWith('imp1', 'analyzing', 'Analyzing your experience', {
      careerEntriesCreated: ['ce1'],
    });
    expect(mockEmbedBaseline).toHaveBeenCalledWith({ tag: 'embed' }, 'u1', 'imp1', ['ce1'], EXTRACTED.experience);
    expect(imports.saveGapReport).toHaveBeenCalledWith('imp1', expect.stringContaining('"perRole"'));
    // extraction + gap analysis are both booked against the import
    expect(mockBookUsage).toHaveBeenCalledTimes(2);
    expect(mockBookUsage).toHaveBeenCalledWith({}, expect.objectContaining({ pipeline: 'resume-import', importId: 'imp1' }));
  });

  it('still reaches ready_for_review when baseline embedding and gap analysis fail', async () => {
    const { deps, imports, statuses } = makeDeps();
    mockEmbedBaseline.mockRejectedValue(new Error('titan down') as never);
    mockGenerateGapAnalysis.mockRejectedValue(new Error('bedrock 500') as never);

    await runImportResume(deps, INPUT);

    expect(statuses[statuses.length - 1]).toBe('ready_for_review');
    expect(imports.saveGapReport).not.toHaveBeenCalled();
  });

  it('propagates an extraction failure before persisting anything', async () => {
    const { deps, careers, statuses } = makeDeps();
    mockExtractCareerData.mockRejectedValue(new Error('no tool use') as never);

    await expect(runImportResume(deps, INPUT)).rejects.toThrow('no tool use');
    expect(careers.replaceForImport).not.toHaveBeenCalled();
    expect(statuses).not.toContain('ready_for_review');
  });
});
