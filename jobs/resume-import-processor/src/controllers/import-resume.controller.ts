/**
 * @format
 * Resume import use case — extraction only. Enrichment + embeddings beyond
 * the baseline run in the resume-enrichment Job after the user confirms.
 *
 *   Step 1  — fetch the uploaded file
 *   Step 2  — parse text (Textract/pdf-parse or mammoth)
 *   Step 3  — Bedrock structured extraction → ExtractedCareerData
 *   Step 4  — persist career entries
 *   Step 4b — baseline embeddings (non-fatal)
 *   Step 5  — gap analysis report (non-fatal)
 *   then mark the import 'ready_for_review'.
 *
 * Any throw from steps 1–4 propagates: the composition root marks the import
 * failed.
 */
import type { Logger } from 'pino';
import { trace, SpanStatusCode, type Span } from '@opentelemetry/api';
import { bookUsage, type UsageLedger } from '@tucaken/ai';
import type {
  ICareerEntryRepository,
  IResumeImportRepository,
  ResumeImportStatusExtras,
} from '@tucaken/db/contracts';
import { careerEntriesTotal, persistDurationSeconds } from '../metrics.js';
import { extractTextFromPdf } from '../parsers/pdf.js';
import { extractTextFromDocx } from '../parsers/docx.js';
import { extractCareerData, type ExtractedCareerData } from '../ai/outputs/agents/extract-career.js';
import { generateGapAnalysis, type GapAnalysisRole } from '../ai/outputs/agents/gap-analysis.js';
import { embedBaselineEntries } from '../ai/inputs/baseline-embed.js';
import type { EmbedDeps } from '../ai/inputs/embed.js';
import { fanOutRoleSearches, type FanoutRole } from '../tools/tavily-fanout.js';
import type { WebSearchTool } from '../tools/tavily.js';
import { toCareerEntryWrites } from '../views/career-entries.js';

const DEFAULT_MODEL_ID = 'eu.anthropic.claude-haiku-4-5-20251001-v1:0';

export type ImportStep = 'extract' | 'parse' | 'persist';

export interface ImportResumeDeps {
  readonly imports:     IResumeImportRepository;
  readonly careers:     ICareerEntryRepository;
  readonly usage:       UsageLedger;
  readonly embed:       EmbedDeps;
  readonly searchTool:  WebSearchTool;
  /** Downloads the uploaded resume. */
  readonly fetchResume: () => Promise<Buffer>;
  /** Starts the per-step duration timer; call the result to stop it. */
  readonly stepTimer:   (step: ImportStep) => () => void;
  readonly log:         Logger;
}

export interface ImportResumeInput {
  readonly importId:         string;
  readonly userId:           string;
  readonly s3Key:            string;
  readonly contentType:      string;
  readonly assetsBucketName: string;
  readonly awsRegion:        string;
}

const tracer = trace.getTracer('resume-import-processor');

const failSpan = (span: Span, err: unknown): void => {
  span.recordException(err instanceof Error ? err : new Error(String(err)));
  span.setStatus({ code: SpanStatusCode.ERROR, message: String(err) });
};

/** Run `work` in an active span; record + rethrow failures. */
const inSpan = <T>(name: string, work: (span: Span) => Promise<T>): Promise<T> =>
  tracer.startActiveSpan(name, async (span) => {
    try {
      return await work(span);
    } catch (err) {
      failSpan(span, err);
      throw err;
    } finally {
      span.end();
    }
  });

const setStatus = async (
  deps: ImportResumeDeps,
  importId: string,
  status: string,
  currentStep: string,
  extras?: ResumeImportStatusExtras,
): Promise<void> => {
  const stop = persistDurationSeconds().startTimer({ op: 'update_status' });
  await deps.imports.updateStatus(importId, status, currentStep, extras);
  stop();
};

const bookCost = (
  deps: ImportResumeDeps,
  input: ImportResumeInput,
  modelEnv: string,
  tokens: { inputTokens: number; outputTokens: number },
  label: string,
): Promise<void> =>
  bookUsage(deps.usage, {
    userId:       input.userId,
    modelId:      process.env[modelEnv] ?? DEFAULT_MODEL_ID,
    pipeline:     'resume-import',
    inputTokens:  tokens.inputTokens,
    outputTokens: tokens.outputTokens,
    importId:     input.importId,
  }).catch((err) => deps.log.warn({ err }, `[cost] ${label} cost record failed (non-fatal)`));

const fetchStep = (deps: ImportResumeDeps, input: ImportResumeInput): Promise<Buffer> =>
  inSpan('resume_import.fetch', async (span) => {
    await setStatus(deps, input.importId, 'parsing', 'Downloading resume file');
    const file = await deps.fetchResume();
    span.setAttribute('s3.key', input.s3Key);
    return file;
  });

const parseStep = (
  deps: ImportResumeDeps,
  input: ImportResumeInput,
  file: Buffer,
): Promise<{ rawText: string; extractionMethod: string }> =>
  inSpan('resume_import.parse', async (span) => {
    const stopStep = deps.stepTimer('parse');
    try {
      let rawText: string;
      let extractionMethod: string;
      if (input.contentType === 'application/pdf') {
        const result = await extractTextFromPdf(file, input.s3Key, input.assetsBucketName, input.awsRegion);
        rawText = result.text;
        extractionMethod = result.method;
      } else {
        rawText = await extractTextFromDocx(file);
        extractionMethod = 'mammoth';
      }
      span.setAttributes({ 'parse.chars': rawText.length, 'parse.method': extractionMethod });
      return { rawText, extractionMethod };
    } finally {
      stopStep();
    }
  });

const extractStep = (
  deps: ImportResumeDeps,
  input: ImportResumeInput,
  parsed: { rawText: string; extractionMethod: string },
): Promise<ExtractedCareerData> =>
  inSpan('resume_import.extract_roles', async (span) => {
    const stopStep = deps.stepTimer('extract');
    try {
      await setStatus(deps, input.importId, 'extracting_career', 'Extracting career data', {
        rawExtractedText: parsed.rawText,
        extractionMethod: parsed.extractionMethod,
      });
      const extractionResult = await extractCareerData(parsed.rawText, input.awsRegion);
      const extracted = extractionResult.data;
      await bookCost(deps, input, 'EXTRACTION_MODEL_ID', extractionResult, 'extract-career');
      span.setAttributes({
        'roles.count':     extracted.experience.length,
        'education.count': extracted.education.length,
      });
      careerEntriesTotal().inc({ type: 'experience' }, extracted.experience.length);
      careerEntriesTotal().inc({ type: 'education' },  extracted.education.length);
      return extracted;
    } finally {
      stopStep();
    }
  });

const persistStep = (
  deps: ImportResumeDeps,
  input: ImportResumeInput,
  extracted: ExtractedCareerData,
): Promise<string[]> =>
  inSpan('resume_import.save_entries', async (span) => {
    const stopStep = deps.stepTimer('persist');
    try {
      const experienceIds = await deps.careers.replaceForImport(
        input.userId,
        input.importId,
        toCareerEntryWrites(extracted),
        (op) => persistDurationSeconds().startTimer({ op }),
      );
      await setStatus(deps, input.importId, 'analyzing', 'Analyzing your experience', {
        careerEntriesCreated: experienceIds,
      });
      span.setAttribute('entries.saved', experienceIds.length);
      return experienceIds;
    } finally {
      stopStep();
    }
  });

/**
 * Career data is retrievable immediately after import, not only once the user
 * confirms enrichment. Non-fatal — a failed embed must not prevent the import
 * reaching ready_for_review.
 */
const baselineEmbedStep = (
  deps: ImportResumeDeps,
  input: ImportResumeInput,
  experienceIds: string[],
  extracted: ExtractedCareerData,
): Promise<void> =>
  tracer.startActiveSpan('resume_import.baseline_embed', async (span) => {
    try {
      const baseEmbeds = await embedBaselineEntries(
        deps.embed, input.userId, input.importId, experienceIds, extracted.experience,
      );
      span.setAttribute('baseline_embeds.count', baseEmbeds);
    } catch (err) {
      // embedBaselineEntries already logs per-entry failures; this catches
      // any unexpected throw from the helper itself.
      failSpan(span, err);
      deps.log.warn({ err }, 'baseline embed step failed (non-fatal)');
    } finally {
      span.end();
    }
  });

const runGapAnalysis = async (
  deps: ImportResumeDeps,
  input: ImportResumeInput,
  experienceIds: string[],
  extracted: ExtractedCareerData,
): Promise<number> => {
  const fanoutRoles: FanoutRole[] = extracted.experience.map((exp, i) => ({
    roleId:  experienceIds[i]!,
    company: exp.company,
    title:   exp.title,
    period:  exp.period,
  }));

  const { outcomes } = await fanOutRoleSearches(fanoutRoles, deps.searchTool, deps.log);
  const ctxByRole = new Map(
    outcomes.map((o) => [o.roleId, o.status === 'ok' ? o.results : null]),
  );
  const rolesSkipped = outcomes.filter((o) => o.status === 'skipped_budget').length;

  const gapRoles: GapAnalysisRole[] = extracted.experience.map((exp, i) => ({
    roleId:        experienceIds[i]!,
    experience:    exp,
    publicContext: ctxByRole.get(experienceIds[i]!) ?? null,
  }));

  const gap = await generateGapAnalysis(gapRoles, rolesSkipped, input.awsRegion);
  await bookCost(deps, input, 'GAP_ANALYSIS_MODEL_ID', gap, 'gap-analysis');

  await deps.imports.saveGapReport(
    input.importId,
    JSON.stringify({ report: gap.data, groundingMetadata: gap.groundingMetadata ?? [], verifiedAt: new Date().toISOString() }),
  );
  return gap.data.perRole.length;
};

/**
 * Non-fatal: any failure here leaves gap_report NULL and the import still
 * reaches ready_for_review — the review screen must work without a report.
 * The fan-out caps to the most-recent roles; the count of skipped roles is
 * surfaced in the report's freeTierLimit.
 */
const gapAnalysisStep = (
  deps: ImportResumeDeps,
  input: ImportResumeInput,
  experienceIds: string[],
  extracted: ExtractedCareerData,
): Promise<void> =>
  tracer.startActiveSpan('resume_import.gap_analysis', async (span) => {
    try {
      span.setAttribute('gap.roles', await runGapAnalysis(deps, input, experienceIds, extracted));
    } catch (err) {
      // Non-fatal — log and continue to ready_for_review without a report.
      failSpan(span, err);
      deps.log.warn({ err }, 'gap analysis failed (non-fatal) — review will render without a report');
    } finally {
      span.end();
    }
  });

/** Run the import pipeline through to 'ready_for_review'. */
export const runImportResume = async (deps: ImportResumeDeps, input: ImportResumeInput): Promise<void> => {
  const file = await fetchStep(deps, input);
  const parsed = await parseStep(deps, input, file);
  const extracted = await extractStep(deps, input, parsed);
  const experienceIds = await persistStep(deps, input, extracted);
  await baselineEmbedStep(deps, input, experienceIds, extracted);
  await gapAnalysisStep(deps, input, experienceIds, extracted);

  // Pipeline ends here. Enrichment + embeddings are deferred to the
  // resume-enrichment Job, dispatched by admin-api only after the user
  // reviews and confirms their extracted career history.
  await setStatus(deps, input.importId, 'ready_for_review', 'Career data extracted');
  deps.log.info({ entries: experienceIds.length }, 'ready_for_review');
};
