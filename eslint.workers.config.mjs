// @ts-check
import eslint from '@eslint/js';
import tseslint from 'typescript-eslint';
import globals from 'globals';

import { boundaryConfigs } from './eslint.boundaries.mjs';

export default tseslint.config(
  {
    ignores: [
      '**/node_modules/**',
      '**/dist/**',
      '**/build/**',
      '**/coverage/**',
      '**/.next/**',
      '**/cdk.out/**',
      'packages/*/dist/**',
      'jobs/*/dist/**',
      // infra/ has its own eslint config (with jest plugin + import/order rules);
      // root lints applications/** + bin/** only to avoid double-linting and
      // cross-config "unknown rule" errors on per-file disable comments.
      'infra/**',
      // Boundary fixtures are deliberately invalid; scripts/check-boundaries.sh
      // lints them on purpose with --no-ignore.
      '**/lint-fixtures/**',
    ],
  },
  eslint.configs.recommended,
  ...tseslint.configs.recommended,
  {
    languageOptions: {
      globals: { ...globals.node, ...globals.jest },
    },
    rules: {
      'complexity':                                 ['error', 10],
      '@typescript-eslint/no-explicit-any':         'error',
      '@typescript-eslint/no-unused-vars':          ['error', { argsIgnorePattern: '^_', varsIgnorePattern: '^_' }],
      '@typescript-eslint/consistent-type-imports': ['error', { prefer: 'type-imports' }],
      'no-unused-vars':                              'off',
    },
  },
  // Package boundaries (platform / db / ai); also enforced on their own,
  // blocking, by scripts/check-boundaries.sh.
  ...boundaryConfigs,
  // CommonJS config files (jest, etc.) legitimately use require() and are not ESM.
  {
    files: ['**/*.cjs', '**/jest.config.js', '**/jest.config.cjs'],
    rules: {
      '@typescript-eslint/no-require-imports': 'off',
    },
  },
);
