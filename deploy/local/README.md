# Local stack

Runs the backing services Tucaken will use on Google Cloud, on your machine,
with no cloud account. It is the test bed for Phase 2 of the
[GCP migration](../../docs/architecture/gcp-migration-strategy-2026.md):
each AWS seam (storage, auth, database) is ported against these emulators
first.

| Service | Stands in for | Host address |
|---|---|---|
| `postgres` (Postgres 18 + pgvector 0.8) | Cloud SQL | `localhost:5433`, db `tucaken`, user/password `postgres` |
| `db-ui` (pgweb 0.17) | Cloud SQL Studio | http://localhost:8081 (`just stack-db-ui`, login `tucaken` / `tucaken-local`): read-only browsing and SELECT queries |
| `db-migrate` (one-shot) | the migrations job | applies `db/` DDL and `db/migrations/*.sql` |
| `gcs` (fake-gcs-server) | Cloud Storage | `http://localhost:4443`; buckets `uploads`, `article-assets`, `batch` |
| `firebase-auth` (Firebase Auth emulator) | Identity Platform | `localhost:9099`, UI at `http://localhost:4000/auth` |

The app services (web, admin-api, public-api, jobs) are not in the stack
yet. They still call AWS and join it as Phase 2 removes that.

## Commands

Run from the repo root:

| Command | What it does |
|---|---|
| `just stack-up` | Build and start everything, then wait for the migrations to finish |
| `just stack-down` | Stop the stack; data is kept |
| `just stack-reset` | Stop and **delete all local data**, then start fresh |
| `just stack-migrate` | Re-run the migrations (already-applied ones are skipped) |
| `just stack-psql` | Open `psql` on the local database |
| `just stack-pgadmin` | Start pgAdmin and open it in the browser |
| `just stack-db-ui` | Start pgweb (read-only) and open it in the browser |
| `just db-it` | Run the `@tucaken/db` integration tests against the local database |
| `just stack-logs` | Follow the logs of every service |

Without `just`: `docker compose -f deploy/local/compose.yml up -d --build`.

## Browsing the database

Both tools run in the stack and are opt-in. Every credential is a local-only
default (override them in `deploy/local/.env`).

| Tool | Start | URL | Login | Access |
|---|---|---|---|---|
| **pgAdmin 4** | `just stack-pgadmin` | http://localhost:5050 | `admin@tucaken.dev` / `tucaken-local` | Full (superuser) |
| **pgweb** | `just stack-db-ui` | http://localhost:8081 | `tucaken` / `tucaken-local` | Read-only |

The pgAdmin login is pgAdmin's own account. Inside it, the server
**tucaken (local docker)** is already registered with the database password
saved, so it connects without asking: expand it to
Databases > tucaken > Schemas > public > Tables. Server definitions load only on
pgAdmin's first start; to reload them, `docker volume rm tucaken-local_pgadmindata`.

Connecting any other client (pgAdmin desktop, TablePlus, DBeaver, `psql`):

| Field | Value |
|---|---|
| Host | `localhost` |
| Port | `5433` |
| Database | `tucaken` |
| Username / password | `postgres` / `postgres` |
| SSL | off |

pgAdmin connects as the superuser: use it to look and to try queries, and make
schema changes through migrations so `just stack-reset` can rebuild them.

Troubleshooting:

- Port **5432** is the default in every Postgres client, and this stack uses
  5433 so it does not clash with a native install. A client left on the default
  reaches the wrong server, or nothing.
- `password authentication failed for user "postgres"` with the right port
  means the client sent a different password (often one saved from a native
  PostgreSQL install). In pgAdmin: right-click the server > Clear Saved
  Password, then reconnect with `postgres`. pgAdmin's own "master password"
  only unlocks pgAdmin's saved passwords; it is not the database password.

## Configuration

Defaults work out of the box. To change a port or credential, copy
`.env.example` to `deploy/local/.env` (gitignored). That file also lists the
variables that point each workspace and the Google SDKs at the stack.

## Notes

- **Migrations from empty.** The stack applies every migration to a blank
  database; CI does the same on each PR, so a migration that only works on
  the old production data fails early.
- **Reference data is partly seeded.** The migrations load about 1,100
  reference rows across 22 tables (`db/migrations/001_reference_data.sql`),
  including 135 skills. The larger ontology the ontology-importer job loads
  is not included, so only 13 `tech_skill_map` mappings resolve until it runs.
- **Auth accounts persist.** The emulator exports its accounts to a volume
  on shutdown and imports them on start. `just stack-reset` clears them.
- **Offline by design.** The Firebase project ID starts with `demo-`, so the
  CLI never contacts a real Firebase project.
