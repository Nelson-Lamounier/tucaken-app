// @ts-check
// Package-boundary rules for the platform / db / ai split
// (docs/superpowers/specs/2026-12-10-ai-db-layer-restructure-design.md).
// Shared by eslint.workers.config.mjs (normal linting) and
// eslint.boundaries.config.mjs (the blocking CI gate, boundary rules only).

const MODEL_SDKS = [
  { name: '@anthropic-ai/sdk', message: 'Model SDKs belong in @tucaken/ai only.' },
  { name: '@google-cloud/vertexai', message: 'Model SDKs belong in @tucaken/ai only.' },
];
const MODEL_SDK_PATTERNS = [
  { group: ['@aws-sdk/client-bedrock*'], message: 'Model SDKs belong in @tucaken/ai only.' },
];
const PG = [
  { name: 'pg', message: 'Database access belongs in @tucaken/db.' },
];

/** @type {import('typescript-eslint').ConfigArray} */
export const boundaryConfigs = [
  {
    // @tucaken/ai: no pg, no db runtime; contracts as types only.
    files: ['packages/ai/**/*.ts'],
    rules: {
      '@typescript-eslint/no-restricted-imports': ['error', {
        paths: [
          ...PG,
          { name: '@tucaken/db', message: '@tucaken/ai may only use `import type` from @tucaken/db/contracts.' },
          { name: '@tucaken/db/contracts', allowTypeImports: true, message: 'Contracts are types only: use `import type`.' },
          { name: '@tucaken/ai-shared', message: '@tucaken/ai must not depend on the ai-shared facade.' },
        ],
      }],
    },
  },
  {
    // @tucaken/db: no AI code, no model SDKs.
    files: ['db/**/*.ts'],
    rules: {
      '@typescript-eslint/no-restricted-imports': ['error', {
        paths: [
          ...MODEL_SDKS,
          { name: '@tucaken/ai', message: '@tucaken/db must not depend on @tucaken/ai.' },
          { name: '@tucaken/ai-shared', message: '@tucaken/db must not depend on the ai-shared facade.' },
        ],
        patterns: MODEL_SDK_PATTERNS,
      }],
    },
  },
  {
    // @tucaken/platform: the dependency leaf.
    files: ['packages/platform/**/*.ts'],
    rules: {
      '@typescript-eslint/no-restricted-imports': ['error', {
        paths: [
          ...PG,
          { name: '@tucaken/db', message: '@tucaken/platform is the leaf: no workspace dependencies.' },
          { name: '@tucaken/ai', message: '@tucaken/platform is the leaf: no workspace dependencies.' },
          { name: '@tucaken/ai-shared', message: '@tucaken/platform is the leaf: no workspace dependencies.' },
        ],
        patterns: [
          { group: ['@tucaken/db/*'], message: '@tucaken/platform is the leaf: no workspace dependencies.' },
        ],
      }],
    },
  },
];
