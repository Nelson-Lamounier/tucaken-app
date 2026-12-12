// Must be rejected: a dynamic import() of the db runtime.
export const loadDb = (): Promise<unknown> => import('@tucaken/db');
