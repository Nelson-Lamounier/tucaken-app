// Must be rejected: a lazy require() of AI code from the db package.
/* eslint-disable @typescript-eslint/no-require-imports */
export const loadAi = (): unknown => require('@tucaken/ai');
