// @ts-check
// Blocking CI gate: ONLY the package-boundary rules, so carried-over lint debt
// (reported by eslint.workers.config.mjs, non-blocking) cannot mask or block a
// boundary violation. Run via scripts/check-boundaries.sh.
import tseslint from 'typescript-eslint';

import { boundaryConfigs } from './eslint.boundaries.mjs';

export default tseslint.config(
  { ignores: ['**/node_modules/**', '**/dist/**'] },
  {
    files: ['**/*.ts'],
    languageOptions: { parser: tseslint.parser },
    plugins: { '@typescript-eslint': tseslint.plugin },
    linterOptions: { reportUnusedDisableDirectives: 'off' },
  },
  ...boundaryConfigs,
);
