# Archived migrations

The original migrations, `003_cognito_user_provisioning.sql` to
`123_concept_evidence.sql` (124 files; two share the number 095). The runner
**never loads this directory**. The schema now starts from
[`../migrations/000_baseline.sql`](../migrations/000_baseline.sql) and
[`../migrations/001_reference_data.sql`](../migrations/001_reference_data.sql).

They're kept for history: `git log --follow` on any file here still reaches
its original commits.

## How the baseline was made (2026-12-10)

No production data survived the move off AWS, so the history could be
squashed instead of carried forward.

1. Built a database from empty with all 124 migrations on Postgres 18.6 +
   pgvector 0.8.7 (`just stack-reset`).
2. `pg_dump --schema-only --no-owner --exclude-table=public.schema_migrations`
   → `000_baseline.sql`.
3. `pg_dump --data-only --no-owner --column-inserts --rows-per-insert=200
   --exclude-table=public.schema_migrations` → `001_reference_data.sql`.
   Plain INSERTs, because the runner sends SQL through node-pg (no `COPY`).
4. Post-processed both files for the runner and Cloud SQL:
   - removed pg_dump's psql-only `\restrict` / `\unrestrict` lines;
   - removed `COMMENT ON EXTENSION` (needs extension ownership);
   - unpinned `ALTER DEFAULT PRIVILEGES` from the local `postgres` role;
   - appended `RESET ALL` so pg_dump's session settings don't leak into
     later migrations.

   In the data file only:
   - kept the default `search_path`, because the `bump_ontology_version`
     trigger body uses an unqualified table name;
   - loaded `ontology_version` last, so the triggers that bump it during the
     load update nothing.
5. Built a second database from the two new files and diffed full `pg_dump`
   output against the first: identical.
