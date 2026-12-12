/** @format */

/**
 * Lends a repository bound to one checked-out connection for the duration of
 * `work`, then gives the connection back. Repositories whose methods must
 * share a connection (a transaction, a session setting) are handed to
 * @tucaken/ai this way, so ai never sees a pool or a client.
 */
export type WithRepository<R> = <T>(work: (repo: R) => Promise<T>) => Promise<T>;
