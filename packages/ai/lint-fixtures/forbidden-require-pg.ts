// Must be rejected: a lazy require() of pg still crosses the boundary.
/* eslint-disable @typescript-eslint/no-require-imports */
export const loadPg = (): unknown => require('pg');
