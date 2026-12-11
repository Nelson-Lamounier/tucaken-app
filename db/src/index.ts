/**
 * @format
 * Runtime public API of @tucaken/db: the connection client and (as they move
 * in) Postgres repository implementations. Types-only contracts are exported
 * separately from `@tucaken/db/contracts`. The db-migrate entrypoint lives in
 * `src/migrate/index.ts` and is not part of this barrel.
 */
export { createPool, poolConfigFromEnv, type PoolConfigInput } from './client/create-pool';
export { withUserRls } from './client/with-user-rls';
export {
    withDbConnectRetry,
    isConnectionError,
    type DbConnectRetryOptions,
} from './client/withDbConnectRetry';
export { hydrateRdsEnv } from './client/hydrate-rds-env';
