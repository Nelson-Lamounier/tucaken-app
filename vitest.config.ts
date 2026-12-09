/**
 * @format
 * Vitest configuration for tucaken-app server function tests.
 *
 * Uses the same path aliases as vite.config.ts so that shared package
 * imports resolve correctly in the test environment.
 */

import { defineConfig } from 'vitest/config'
import { fileURLToPath } from 'node:url'

/**
 * happy-dom 21 rejects `Animation.finished` with an AbortError on cancel()
 * but, unlike browsers, does not mark that rejection handled as the Web
 * Animations spec requires. Motion cancels WAAPI animations whenever a value
 * is interrupted, so each interrupted animation surfaces as an "unhandled
 * rejection". Ignore exactly that error; every other unhandled error still
 * fails the run.
 */
const isHappyDomAnimationCancel = (error: { name?: string; message?: string }): boolean =>
  error.name === 'AbortError' && error.message === 'The animation was canceled.'

export default defineConfig({
  resolve: {
    alias: {
      '@/': fileURLToPath(new URL('./src/', import.meta.url)),
    },
  },
  test: {
    globals: true,
    environment: 'node',
    onUnhandledError: (error) => !isHappyDomAnimationCancel(error),
    include: ['src/__tests__/**/*.test.ts', 'src/__tests__/**/*.test.tsx'],
    env: {
      STRATEGIST_TABLE_NAME: 'test-strategist-table',
      ARTICLES_TABLE_NAME: 'test-articles-table',
      AWS_REGION: 'eu-west-1',
    },
    coverage: {
      provider: 'v8',
      include: ['src/server/**/*.ts'],
      exclude: ['src/server/security-headers.ts'],
    },
  },
})
