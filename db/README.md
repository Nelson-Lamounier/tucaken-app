# @tucaken/db

The database schema and the runner that applies it. The image's entrypoint
(`dist/migrate/index.js` → `runBootstrap`) connects to Postgres and applies, in order:

1. the role DDL in [`src/migrate/bootstrap.ts`](src/migrate/bootstrap.ts): only the
   cluster-level `tucaken_app` role, which a schema dump cannot carry;
2. every file in [`migrations/`](migrations/), in lexical order, through the
   checksummed ledger below.

## Layout

| Path | What it is |
|---|---|
| `migrations/000_baseline.sql` | The full schema, squashed on 2026-12-10 from the original 124 migrations |
| `migrations/001_reference_data.sql` | Seed rows those migrations inserted (22 reference tables) |
| `migrations/002_…` onwards | New migrations |
| `migrations-archive/` | The original 003–123 migrations, kept for history; **never loaded** |

The squash is exact: a database built from the baseline and one built from the
124 originals produce byte-identical `pg_dump` output (schema, data, grants,
RLS policies, triggers). See [`migrations-archive/README.md`](migrations-archive/README.md).

## Adding a migration

Add the next `NNN_description.sql` (starting at `002`) to `migrations/`. It
ships in the image and applies on the next run.

- **Must apply to an empty database.** CI's *Migrations Apply From Empty* job
  runs every migration on a blank Postgres 18 + pgvector, then checks a second
  run applies nothing. Don't seed rows that point at data a job loads later.
- **Expand/contract**, so the previous image keeps working against the new
  schema during a deploy. See [ROLLBACK.md](ROLLBACK.md).
- **Write it idempotently** (`IF NOT EXISTS`, `ON CONFLICT DO NOTHING`) as
  defence in depth.

## Migration ledger

The runner records each applied migration in `schema_migrations`
(`name` primary key + SHA-256 `checksum`), so each runs **exactly once**. Per
migration it either:

- **applies** it (never recorded) and records `(name, checksum)`,
- **skips** it (recorded with the same checksum), or
- **rejects** it (recorded with a **different** checksum) and stops.

> **Applied migrations are immutable.** Editing one changes its checksum and
> fails the run. Change behaviour with a new migration instead.

## Running it

Against the local stack (Postgres 18 + pgvector in Docker):

```bash
just stack-up        # starts the stack and runs the migrations
just stack-migrate   # re-run; already-applied migrations are skipped
just stack-psql      # inspect the result
```

Connection settings come from `PGHOST`, `PGPORT`, `PGDATABASE`, `PGUSER` and
`PGPASSWORD`. Set `PGSSL=disable` for a server without TLS, such as the local
stack.

On Google Cloud this image becomes the `db-migrate` Cloud Run Job, run by CI
before each deploy (Phase 3 of the
[migration strategy](../docs/architecture/gcp-migration-strategy-2026.md)).
`k8s/` and `docs/projects-migration/` describe the retired AWS deployment.

## Tests

```bash
yarn workspace @tucaken/db test
```

Unit tests cover the ledger (apply / skip / reject) and keep the role DDL free
of schema objects, using a mock client.
