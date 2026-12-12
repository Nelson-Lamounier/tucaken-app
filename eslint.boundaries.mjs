// @ts-check
// Package-boundary rules for the platform / db / ai split
// (docs/superpowers/specs/2026-12-10-ai-db-layer-restructure-design.md).
// Shared by eslint.workers.config.mjs (normal linting) and
// eslint.boundaries.config.mjs (the blocking CI gate, boundary rules only).
//
// Two rules per package, because no-restricted-imports only sees static
// `import` / `export ... from`: no-restricted-syntax covers `require()` and
// `import()`, which this codebase uses for lazy loading.

const AI_ONLY = 'Model SDKs belong in @tucaken/ai only.';
const DB_ONLY = 'Database access belongs in @tucaken/db.';
const LEAF = '@tucaken/platform is the leaf: no database, AI or workspace dependencies.';

/**
 * Restricts `require('<x>')` and `import('<x>')` for specifiers matching `re`.
 * @param {string} re esquery regex literal, e.g. '/^pg$/'
 * @param {string} message
 */
const restrictDynamic = (re, message) => [
  { selector: `CallExpression[callee.name='require'][arguments.0.value=${re}]`, message },
  { selector: `ImportExpression[source.value=${re}]`, message },
];

/**
 * Jobs repointed off the ai-shared facade (Phase 4). Each one: no model SDKs
 * and no facade anywhere; `pg` only in its `src/run-*.ts` composition roots.
 * Add a job here as it is repointed.
 */
const REPOINTED_JOBS = ['resume-import-processor', 'ontology-importer'];

const MODEL_SDK = 'Model SDKs belong in @tucaken/ai only; take an AI client from @tucaken/ai.';
const JOB_FACADE = 'This job is repointed: import from @tucaken/ai, @tucaken/db or @tucaken/platform.';
const JOB_PG = '`pg` is allowed only in src/run-*.ts composition roots; take a repository from @tucaken/db.';

const jobModelRules = {
  paths: [
    { name: '@anthropic-ai/sdk', message: MODEL_SDK },
    { name: '@google-cloud/vertexai', message: MODEL_SDK },
    { name: '@tucaken/ai-shared', message: JOB_FACADE },
  ],
  patterns: [
    { group: ['@aws-sdk/client-bedrock*'], message: MODEL_SDK },
    { group: ['@tucaken/ai-shared/*', '**/packages/ai-shared/**', '**/packages/ai/src/**', '**/db/src/**'], message: JOB_FACADE },
  ],
};

/** @type {import('typescript-eslint').ConfigArray} */
const jobConfigs = REPOINTED_JOBS.flatMap((job) => [
  {
    files: [`jobs/${job}/**/*.ts`],
    rules: {
      '@typescript-eslint/no-restricted-imports': ['error', {
        ...jobModelRules,
        paths: [...jobModelRules.paths, { name: 'pg', message: JOB_PG }],
      }],
      'no-restricted-syntax': ['error',
        ...restrictDynamic(String.raw`/^(pg|@tucaken\/ai-shared|@anthropic-ai\/sdk|@google-cloud\/vertexai|@aws-sdk\/client-bedrock)(\/|-|$)/`, MODEL_SDK),
      ],
    },
  },
  {
    // Composition roots may build the pool's driver types.
    files: [`jobs/${job}/src/run-*.ts`],
    rules: {
      '@typescript-eslint/no-restricted-imports': ['error', jobModelRules],
    },
  },
]);

/** @type {import('typescript-eslint').ConfigArray} */
export const boundaryConfigs = [
  {
    // @tucaken/ai: no pg, no db runtime; contracts as types only.
    files: ['packages/ai/**/*.ts'],
    rules: {
      '@typescript-eslint/no-restricted-imports': ['error', {
        paths: [
          { name: 'pg', message: DB_ONLY },
          { name: '@tucaken/db', message: '@tucaken/ai may only use `import type` from @tucaken/db/contracts.' },
          { name: '@tucaken/db/contracts', allowTypeImports: true, message: 'Contracts are types only: use `import type`.' },
          { name: '@tucaken/ai-shared', message: '@tucaken/ai must not depend on the ai-shared facade.' },
          { name: '@tucaken/ai', message: 'Inside @tucaken/ai, import with a relative path: a self-import resolves through dist.' },
        ],
        patterns: [
          { group: ['@tucaken/ai-shared/*', '**/db/src/**', '**/packages/ai-shared/**'], message: 'Cross-package deep imports bypass the boundary.' },
        ],
      }],
      'no-restricted-syntax': ['error',
        ...restrictDynamic(String.raw`/^(pg|@tucaken\/db|@tucaken\/ai-shared)(\/|$)/`, DB_ONLY),
      ],
    },
  },
  {
    // @tucaken/db: no AI code, no model SDKs.
    files: ['db/**/*.ts'],
    rules: {
      '@typescript-eslint/no-restricted-imports': ['error', {
        paths: [
          { name: '@anthropic-ai/sdk', message: AI_ONLY },
          { name: '@google-cloud/vertexai', message: AI_ONLY },
          { name: '@tucaken/ai', message: '@tucaken/db must not depend on @tucaken/ai.' },
          { name: '@tucaken/ai-shared', message: '@tucaken/db must not depend on the ai-shared facade.' },
          { name: '@tucaken/db', message: 'Inside @tucaken/db, import with a relative path: a self-import resolves through dist.' },
        ],
        patterns: [
          { group: ['@aws-sdk/client-bedrock*'], message: AI_ONLY },
          { group: ['@tucaken/db/*'], message: 'Inside @tucaken/db, import with a relative path: a self-import resolves through dist.' },
          { group: ['@tucaken/ai/*', '@tucaken/ai-shared/*', '**/packages/ai/**', '**/packages/ai-shared/**'], message: '@tucaken/db must not depend on AI code.' },
        ],
      }],
      'no-restricted-syntax': ['error',
        ...restrictDynamic(String.raw`/^(@tucaken\/ai|@anthropic-ai\/sdk|@google-cloud\/vertexai|@aws-sdk\/client-bedrock)/`, AI_ONLY),
      ],
    },
  },
  {
    // @tucaken/platform: the dependency leaf.
    files: ['packages/platform/**/*.ts'],
    rules: {
      '@typescript-eslint/no-restricted-imports': ['error', {
        paths: [
          { name: 'pg', message: LEAF },
          { name: '@tucaken/db', message: LEAF },
          { name: '@tucaken/ai', message: LEAF },
          { name: '@tucaken/ai-shared', message: LEAF },
        ],
        patterns: [
          { group: ['@tucaken/db/*', '@tucaken/ai/*', '@tucaken/ai-shared/*', '**/db/src/**', '**/packages/ai/**', '**/packages/ai-shared/**'], message: LEAF },
        ],
      }],
      'no-restricted-syntax': ['error',
        ...restrictDynamic(String.raw`/^(pg|@tucaken\/db|@tucaken\/ai)(\/|-shared|$)/`, LEAF),
      ],
    },
  },
  ...jobConfigs,
];
