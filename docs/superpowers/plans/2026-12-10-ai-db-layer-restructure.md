# AI and Database Layer Restructure — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Move all database access into `@tucaken/db`, all shared AI code into `@tucaken/ai`, platform helpers into `@tucaken/platform`, and give every job a model-view-controller layout — with zero behaviour change and CI green after every PR.

**Architecture:** Four packages with one-way dependencies (`ai → db/contracts (types) → platform`, `db → platform`). `@tucaken/ai-shared` becomes a temporary facade that re-exports the new packages so the 396 existing imports keep compiling; jobs are repointed one per PR, then the facade is deleted. Lint rules make every boundary a CI failure.

**Tech Stack:** Yarn 4.12 workspaces, TypeScript project references (`tsc -b tsconfig.workers.json`, NodeNext, CommonJS output), Jest 29 + ts-jest, ESLint flat config (`eslint.workers.config.mjs`), `pg` 8, Docker (Cloud Run Jobs), local stack in `deploy/local/compose.yml` (Postgres on `localhost:5433`, db `tucaken`, user/password `postgres`).

**Spec:** `docs/superpowers/specs/2026-12-10-ai-db-layer-restructure-design.md`

## Global Constraints

- **No Bedrock → Claude API / Vertex port in this plan.** Bedrock code moves byte-for-byte; no SDK, model id, prompt or pricing change. The owner ports later, step by step.
- **No behaviour change.** No SQL text, schema, prompt text, or output change. File moves use `git mv` so history follows.
- **Owner checkpoints.** Every task that moves or creates database code ends with a STOP: the owner runs it locally against `deploy/local` before the next task starts. Do not batch past a checkpoint.
- Dependency rules (lint-enforced, blocking):
  - `packages/ai/**`: no `pg`, no `@tucaken/db` runtime import; `@tucaken/db/contracts` with `import type` only.
  - `db/**`: no `@tucaken/ai`, no model SDKs (`@aws-sdk/client-bedrock*`, `@anthropic-ai/sdk`, `@google-cloud/vertexai`).
  - `packages/platform/**`: no `@tucaken/{ai,db,ai-shared}`, no `pg`.
  - `jobs/**`: no model SDKs; `pg` only in `run-*.ts` composition roots (enabled per job as it is repointed).
- MVC in jobs: Model = `@tucaken/db`; View = pure functions in `src/views/` (and prompt builders in `src/ai/outputs/prompts/`); Controller = `src/controllers/`, one use case each; `run-*.ts` = composition root only. Dockerfile `CMD` paths do not change.
- Yarn 4 only (`yarn`, `yarn dlx`); never npm/npx. Arrow functions for new code; no nested ternaries; no `as any`; complexity ≤ 10; UK English; no `console.*` outside scripts.
- Commits: Conventional Commits, no `Co-Authored-By` trailer. `git fetch origin` before every push/PR.
- Before any PR: `yarn build:workers --force && yarn lint:workers && yarn typecheck && yarn lint && yarn test`, plus every touched workspace's Jest suite. Use `--force` — incremental `tsc -b` misses moved files.

## Review Focus

1. **A symbol silently drops out of the facade** (a moved file forgotten in a re-export): jobs still typecheck only if they use it. Pinned by the facade export-surface snapshot test (Task 2), run in every later task.
2. **A Docker image builds but cannot resolve a new package at runtime** (missing `COPY packages/platform` or `focus`). Pinned by extending the CI `workers-docker` smoke to `require` every new package (Task 4).
3. **RLS context lost when a query moves behind a repository** (a function that ran inside `withUserRls(client, …)` now gets a fresh pool connection). Pinned by repository integration tests that assert `current_setting('app.current_user_id', true)` inside the call (Task 6, then each repository task).
4. **Two `pg` copies / two pools** after the move (a job builds its own pool and a repository builds another), exhausting `max` connections — the 2026-07-05 outage pattern. Pinned by a `createPool` test that the repositories accept an injected pool and never construct one (Task 6), and by removing the three `pool ?? new Pool(...)` fallbacks.
5. **`db-migrate` image behaviour changes** when the migrator moves to `dist/migrate/`. Pinned by the existing `migrations-from-empty` CI job plus an owner checkpoint running `just stack-reset && just stack-up` (Task 3).

---

## Phase 1 — Scaffold and platform (PR 1)

### Task 1: Create the three new package skeletons

**Files:**
- Create: `packages/platform/{package.json,tsconfig.json,jest.config.cjs,src/index.ts}`
- Create: `packages/ai/{package.json,tsconfig.json,jest.config.cjs,src/index.ts}` with empty folders `src/{inputs,outputs,models,telemetry,features}/` (each with a `README.md` stating its rule from the spec)
- Modify: `db/package.json`, `db/tsconfig.json`, `tsconfig.workers.json`, `package.json` (root workspaces if needed)
- Create: `db/src/{client,contracts/inputs,contracts/outputs,repositories/inputs,repositories/outputs}/` (README per folder), `db/src/contracts.ts`

**Interfaces:**
- Produces: workspaces `@tucaken/platform`, `@tucaken/ai`, and `@tucaken/db` with `exports` `{ ".": "./dist/index.js", "./contracts": "./dist/contracts.js" }` (plus `types` conditions). All three are `composite` project references in `tsconfig.workers.json`, ordered `platform, db, ai, ai-shared, jobs…`; `paths` gains entries for each mapping to `src/index.ts` (and `@tucaken/db/contracts` → `db/src/contracts.ts`).

- [ ] **Step 1:** Write `packages/platform/package.json` and `packages/ai/package.json` mirroring `packages/ai-shared/package.json` (CommonJS, `main: dist/index.js`, scripts `test/build/typecheck`, devDeps `jest@^29.7.0 ts-jest@^29.2.6 @types/jest@^29.5.11 typescript@^5.8.3`). Dependencies start empty except: `@tucaken/ai` → `"@tucaken/db": "workspace:*"`, `"@tucaken/platform": "workspace:*"`; `@tucaken/db` → add `"@tucaken/platform": "workspace:*"`.
- [ ] **Step 2:** Each new `tsconfig.json` extends `../../tsconfig.workers.json` like `packages/ai-shared/tsconfig.json` (composite, `rootDir: src`, `outDir: dist`), with `references` to its dependencies. Switch `db/tsconfig.json` to the same base (`extends: ../tsconfig.workers.json`, composite, NodeNext) — keep `rootDir: src`, `outDir: dist`.
- [ ] **Step 3:** `yarn install` then `yarn build:workers --force`. Expected: exit 0, `packages/platform/dist/index.js`, `packages/ai/dist/index.js`, `db/dist/contracts.js` exist.
- [ ] **Step 4:** Commit `chore(workspace): scaffold platform, ai and db access packages`.

### Task 2: Facade export-surface snapshot (safety net for every later task)

**Files:**
- Create: `packages/ai-shared/src/facade-surface.test.ts`, `packages/ai-shared/src/__snapshots__/facade-surface.test.ts.snap`

**Interfaces:**
- Produces: test `ai-shared facade › exports the same runtime names` — later tasks run it; it must stay green until Phase 5 deliberately deletes the facade.

- [ ] **Step 1:** Write the test:
  ```ts
  import * as shared from './index';
  it('exports the same runtime names', () => {
    expect(Object.keys(shared).sort()).toMatchSnapshot();
  });
  ```
- [ ] **Step 2:** `yarn workspace @tucaken/ai-shared test facade-surface` → writes snapshot, PASS. Open the `.snap`; it must list the current names (≈ several hundred). Commit it.
- [ ] **Step 3:** Commit `test(ai-shared): snapshot the facade export surface`.

### Task 3: Move the migrator to `db/src/migrate/` and add `createPool`

**Files:**
- Move: `db/src/bootstrap.ts` → `db/src/migrate/bootstrap.ts`; `db/src/bootstrap-ledger.test.ts` → `db/src/migrate/bootstrap-ledger.test.ts`; `db/src/index.ts` → `db/src/migrate/index.ts`
- Create: `db/src/client/create-pool.ts`, `db/src/client/create-pool.test.ts`, `db/src/index.ts` (runtime barrel, exports `client/*` only for now)
- Modify: `db/Dockerfile` (`test -f db/dist/migrate/index.js`; runtime `CMD ["node", "dist/index.js"]` → `CMD ["node", "dist/migrate/index.js"]`; `db/package.json` `start` script likewise). Compose and CI invoke the image, not the path — no change there.

**Interfaces:**
- Produces: `createPool(config: PoolConfigInput): Pool` and `type PoolConfigInput = { host: string; port: number; database: string; user: string; password: string; ssl: boolean; max?: number; applicationName: string }` in `db/src/client/create-pool.ts`; `poolConfigFromEnv(env: NodeJS.ProcessEnv): PoolConfigInput` reading `RDS_HOST`, `RDS_PORT`, `RDS_DB_NAME`, `RDS_USER`, `RDS_PASSWORD`, `RDS_SSL` (`'true'` → true), default `max: 5`.

- [ ] **Step 1:** Failing tests in `create-pool.test.ts`: `poolConfigFromEnv` maps the six vars and `RDS_SSL='false'` → `ssl: false`; throws `Error('RDS_HOST is required')` when `RDS_HOST` is unset; `createPool` passes `max` through and sets `application_name`.
- [ ] **Step 2:** Run `yarn workspace @tucaken/db test create-pool` → FAIL (module not found).
- [ ] **Step 3:** Implement both in `create-pool.ts` (`ssl: true` → `{ rejectUnauthorized: true }`, matching the existing `jobs/job-strategist/src/lib/db/pg.ts` behaviour — read it first and copy its ssl/timeouts exactly).
- [ ] **Step 4:** `git mv` the migrator files; fix relative imports; update Dockerfile/compose/CI paths.
- [ ] **Step 5:** `yarn workspace @tucaken/db test` → all 9 ledger tests + new tests PASS. `docker build -f db/Dockerfile .` → succeeds.
- [ ] **Step 6: STOP — owner checkpoint.** Owner runs `just stack-reset && just stack-up && just stack-psql -c 'select count(*) from schema_migrations'` → db-migrate exits 0, count = 2. Wait for the owner's OK.
- [ ] **Step 7:** Commit `refactor(db): move migrator under src/migrate and add createPool`.

### Task 4: Move platform helpers out of ai-shared

**Files (all `git mv` from `packages/ai-shared/src/` to `packages/platform/src/`, tests travel with them):**
- Move: `logger.ts`, `emf.ts`, `github-errors.ts`, `mcp-client.ts`, `crypto/`, `github/`, `security/`, `sbom/`, `config/`, `observability/{index,k8s,lambda,logger,pushgateway,workflow-trace,xray-trace-id}.ts`, `cache/{cache-types,redis-client,redis-exact-cache,redis-read-cache}.ts`
- Stay for later tasks: `metrics.ts` (holds `MODEL_PRICING` — AI, Task 9), `observability/{bedrock,genai}.ts` (AI telemetry, Task 9), `cache/pg-semantic-cache.ts` (DB, Task 7)
- Modify: `packages/ai-shared/src/index.ts` (re-export moved names from `@tucaken/platform`), `packages/platform/src/index.ts`, both `package.json`s (move the dependencies those files import: `pino`, `ioredis`, `prom-client`, `@aws-sdk/client-kms`, `@aws-sdk/client-comprehend` etc. — move each dep only if no remaining ai-shared file imports it), all six Dockerfiles, `.github/workflows/ci.yml` (`workers-test` matrix + `workers-docker` smoke)

**Interfaces:**
- Consumes: Task 1 workspace, Task 2 snapshot.
- Produces: `@tucaken/platform` exporting exactly the names the moved files exported (same names, no renames).

- [ ] **Step 1:** Run the inventory: `git grep -l -E "from '\.\./?(logger|emf|crypto|github|security|sbom|config)" packages/ai-shared/src` and fix every importer to `from '@tucaken/platform'` as files move.
- [ ] **Step 2:** `git mv` the files; build `packages/platform/src/index.ts` from the moved `index.ts` files' export lists.
- [ ] **Step 3:** In `ai-shared/src/index.ts` replace the moved export blocks with `export * from '@tucaken/platform';` (use named re-exports where a name collides).
- [ ] **Step 4:** `yarn build:workers --force` → exit 0. `yarn workspace @tucaken/ai-shared test facade-surface` → PASS with **unchanged** snapshot. `yarn workspace @tucaken/platform test` → all moved suites PASS.
- [ ] **Step 5:** Dockerfiles: in each of the six, add `@tucaken/platform @tucaken/db @tucaken/ai` to both `yarn workspaces focus` lines, `COPY packages/platform`, `COPY packages/ai`, `COPY db` (source) in the builder stage, and copy their `package.json` + `dist` into the runtime stage alongside ai-shared's.
- [ ] **Step 6:** CI: add `platform`, `ai` to the `workers-test` matrix; extend the `workers-docker` smoke `-e` to `Promise.all(['@tucaken/ai-shared','@tucaken/platform','@tucaken/db','@tucaken/ai'].map(m=>import(m)))`. Add `packages/platform/**`, `packages/ai/**` to the `workers` path filter if it is not already a `packages/**` glob.
- [ ] **Step 7:** Build every image locally: `for d in jobs/* services/public-api; do docker build -f $d/Dockerfile . || break; done` → all succeed.
- [ ] **Step 8:** Commit `refactor(platform): move logger, crypto, github, security and redis cache into @tucaken/platform`.

### Task 5: Boundary lint rules

**Files:**
- Modify: `eslint.workers.config.mjs`
- Create: `packages/ai/src/__lint_fixtures__/forbidden-pg.ts`, `db/src/__lint_fixtures__/forbidden-ai.ts`, `packages/platform/src/__lint_fixtures__/forbidden-db.ts` (each a one-line forbidden import), excluded from `tsc` and Jest
- Create: `scripts/check-boundaries.sh`
- Modify: `.github/workflows/ci.yml` — new blocking job step `bash scripts/check-boundaries.sh` in `workers-typecheck`

**Interfaces:**
- Produces: `scripts/check-boundaries.sh` — (a) runs ESLint on the three packages excluding fixtures, must exit 0; (b) runs ESLint on each fixture, must exit **non-zero** (proves the rule fires). Exit 1 if either expectation fails.

- [ ] **Step 1:** Write the three fixtures and the script; run it → FAIL (rules don't exist yet, fixtures lint clean).
- [ ] **Step 2:** Add `no-restricted-imports` blocks per the Global Constraints, scoped by `files:` globs; for `packages/ai/**` allow `@tucaken/db/contracts` but forbid value imports via `@typescript-eslint/consistent-type-imports` (`prefer: 'type-imports'`) plus `no-restricted-imports` `paths: [{ name: '@tucaken/db/contracts', allowTypeImports: true }]`.
- [ ] **Step 3:** Run the script → PASS.
- [ ] **Step 4:** Commit `build(lint): enforce ai, db and platform package boundaries`.
- [ ] **Step 5:** Open **PR 1** (Tasks 1–5). Body per impact-commits; CI must be green including `migrations-from-empty` and all docker builds.

---

## Phase 2 — Database code into `@tucaken/db` (PR 2, may split into 2a/2b)

**Repository recipe (used by Tasks 6–8).** For each data-access unit:
1. Contract in `db/src/contracts/{inputs|outputs}/<name>.ts`: record types + `interface I<Name>Repository`. No runtime code, no `pg` import.
2. Implementation in `db/src/repositories/{inputs|outputs}/Pg<Name>Repository.ts`: constructor `(pool: Pool)` or method-level `(client: PoolClient)` exactly as today; SQL text copied verbatim. **No `pool ?? new Pool()` fallbacks.**
3. Integration test `Pg<Name>Repository.integration.test.ts` against the local stack (`DATABASE_*` from `deploy/local/.env.example`), one happy path per method; if the original ran under `withUserRls`, assert `current_setting('app.current_user_id', true)` equals the user id inside the call.
4. Facade: `ai-shared/src/index.ts` re-exports the moved names from `@tucaken/db`; snapshot test stays green.
5. Classification: **input** = feeds a model (chunks, vectors, ontology, profile, career history, repo facts, sync state); **output** = stores what a model produced or its accounting (case studies, clusters, system tours, stage-prep evidence/stories, article topics, usage/cost).

### Task 6: DB client helpers + integration-test harness

**Files:**
- Move: `ai-shared/src/rds/{with-user-rls,withDbConnectRetry,hydrate-rds-env}.ts` (+ tests) → `db/src/client/`
- Create: `db/jest.integration.config.cjs` (base config without the `*.integration.test.ts` ignore), `db/src/client/test-pool.ts` (`testPool(): Pool` from `STACK_PG_*` env with defaults `localhost/5433/tucaken/postgres/postgres`), `db/src/client/with-user-rls.integration.test.ts`
- Modify: `db/package.json` script `"test:integration": "jest -c jest.integration.config.cjs --runInBand"`; root `justfile` recipe `db-it: yarn workspace @tucaken/db test:integration`

**Interfaces:**
- Produces: `withUserRls`, `withDbConnectRetry`, `hydrateRdsEnv` from `@tucaken/db` (unchanged signatures); `testPool()` for integration tests only (not exported from the barrel).

- [ ] **Step 1:** Write `with-user-rls.integration.test.ts`: inside `withUserRls(client, userId, fn)`, `select current_setting('app.current_user_id', true)` returns `userId` and `select current_user` returns `tucaken_app`; after it returns, the same client sees `''`/null and `postgres` (both are `SET LOCAL`, transaction-scoped).
- [ ] **Step 2:** `just stack-up && just db-it` → FAIL (module not found).
- [ ] **Step 3:** `git mv` the three helpers; fix imports; add to `db/src/index.ts`; facade re-exports.
- [ ] **Step 4:** `just db-it` → PASS. `yarn build:workers --force` → 0. Facade snapshot unchanged.
- [ ] **Step 5: STOP — owner checkpoint.** Owner runs `just db-it` locally and confirms.
- [ ] **Step 6:** Commit `refactor(db): move RLS, retry and env helpers into @tucaken/db`.

### Task 7: Move the `rds/` repositories

**Files:** for every file in `ai-shared/src/rds/implementations/` whose name starts with `Rds` or ends with `Repository.ts`, plus `rds/interfaces/{ICareerHistoryReadRepository,IDiagnosticInputsReadRepository,IOAuthConnectionsRepository,ISyncStateRepository,IUserProfileRollupRepository,IVectorStore}.ts`, `rds/types.ts`, `rds/types/`, `rds/ontology/OntologyGapRecorder.ts`, `cache/pg-semantic-cache.ts`, `rds/{backfillGithubRepoId,backfillOAuthTokenEnvelope,reconcileRepoName,portfolioOwner}.ts`.
- **Stay in ai-shared for Phase 3** (AI, not DB): `rds/implementations/{BedrockChunkEnricher,TitanEmbeddingProvider,canonicalVocabExtraction,extractionBody}.ts`, `rds/interfaces/{IEmbeddingProvider,IChunkEnricher}.ts`, `rds/enrichment/`, `rds/ontology/*` except the gap recorder, `rds/quality/`, `rds/profile/`, `rds/diagnostic/`, `rds/summary-cost.ts`, `rds/bedrock-cost.ts` (split in Task 8).
- Interfaces → `db/src/contracts/{inputs|outputs}/`; implementations → `db/src/repositories/{inputs|outputs}/` per the recipe's classification. Keep class names (`RdsVectorStore` stays `RdsVectorStore`) — renames are not part of this plan.
- Remove the `pool ?? new Pool(...)` / `new Pool(...)` fallbacks in `RdsExperienceVectorStore`, `RdsSyncStateRepository`, `RdsVectorStore`: the pool becomes a required constructor argument; every caller is found with `git grep -n "new RdsVectorStore\|new RdsExperienceVectorStore\|new RdsSyncStateRepository"` and passes its existing pool (if a caller relied on the fallback, construct with `createPool(poolConfigFromEnv(process.env))` at that call site).

- [ ] **Step 1:** Write `RdsVectorStore.integration.test.ts`, `RdsSyncStateRepository.integration.test.ts`, `SkillOntologyRepository.integration.test.ts` (the three highest-traffic stores) per recipe step 3 → FAIL.
- [ ] **Step 2:** `git mv` in batches of ~8 files; after each batch `yarn build:workers --force` and fix imports. Existing unit tests move with their files.
- [ ] **Step 3:** `yarn workspace @tucaken/db test && just db-it && yarn workspace @tucaken/ai-shared test` → PASS; facade snapshot unchanged; every job's `yarn workspace <job> test` → PASS.
- [ ] **Step 4: STOP — owner checkpoint.** Owner runs `just db-it`, then one non-LLM job locally against the stack, e.g. `yarn workspace @tucaken/ingestion build && RDS_HOST=localhost RDS_PORT=5433 RDS_DB_NAME=tucaken RDS_USER=postgres RDS_PASSWORD=postgres RDS_SSL=false node jobs/ingestion/dist/run-rollup.js` → exits 0 (empty DB: no users to roll up).
- [ ] **Step 5:** Commit `refactor(db): move rds repositories and contracts into @tucaken/db`.

### Task 8: Split the mixed SQL+logic files

**Files (persistence → db; orchestration stays for Phase 3):**

| Source (ai-shared/src) | Contract (db/src/contracts/…) | Implementation (db/src/repositories/…) |
|---|---|---|
| `projects/case-study/case-study-persistence.ts` (`upsertArchitecture`, `persistCaseStudy`) | `outputs/case-study.ts` `ICaseStudyRepository` | `outputs/PgCaseStudyRepository.ts` |
| `projects/clustering/clustering-persistence.ts` (`persistClusteringResult`) | `outputs/clustering.ts` `IClusteringRepository` | `outputs/PgClusteringRepository.ts` |
| `projects/system-tour/system-tour-persistence.ts` (`RdsSystemTourRepository`) | `outputs/system-tour.ts` | `outputs/RdsSystemTourRepository.ts` |
| `projects/evidence/apply-evidence-stamp.ts` (`stampUserEvidenceMetadata`) | `outputs/evidence-stamp.ts` | `outputs/PgEvidenceStampRepository.ts` |
| `projects/grounding/confirmed-project-refresh.ts` SQL parts | `outputs/confirmed-project.ts` | `outputs/PgConfirmedProjectRepository.ts` |
| `stage-prep/{ai-evidence,dsa-evidence,project-evidence}.ts` `Rds*EvidenceRepository` classes | `inputs/stage-prep-evidence.ts` | `inputs/Rds{Ai,Dsa,Project}EvidenceRepository.ts` |
| `stage-prep/{ai-topics,dsa-topics}.ts` `Rds*TopicRepository` | `inputs/stage-prep-topics.ts` | `inputs/Rds{Ai,Dsa}TopicRepository.ts` |
| `stage-prep/story-mining-persistence.ts` (`RdsStoryCandidateRepository`) | `outputs/story-candidates.ts` | `outputs/RdsStoryCandidateRepository.ts` |
| `projects/case-study/case-study-loader.ts`, `projects/clustering/clustering-loader.ts`, `projects/grounding/repo-role-signals.ts` (`loadRepoRoleSignals`) SQL | `inputs/project-context.ts` `IProjectContextReader` | `inputs/PgProjectContextReader.ts` |
| `rds/bedrock-cost.ts` (`recordBedrockCost`, `recordInvocationToRds` SQL) | `outputs/usage.ts` `IUsageSink { record(entry: UsageEntry): Promise<void> }`, `IUsageReader { monthToDateCents(userId: string): Promise<number> }` | `outputs/PgUsageRepository.ts` (implements both) |

- Pure-function halves (`computeCostCents`, `resolveRole`-style helpers, `*Resolver` classes in stage-prep) stay in ai-shared for Phase 3.
- **Shims:** the original exported functions keep their exact names and signatures in ai-shared as thin wrappers: they build the Pg repository from the `pool`/`client` argument they already receive and delegate. Job call sites do not change in this PR. Mark each shim `/** @deprecated transitional — removed when <job> is repointed */`.
- Detect SQL with `git grep -n -E "\.query[<(]" <file>` — `case-study-loader.ts` and `clustering-loader.ts` use `query<T>(` generics.

- [ ] **Step 1:** One integration test per new Pg repository (recipe step 3) → FAIL.
- [ ] **Step 2:** Extract each row of the table: contract, Pg implementation (SQL verbatim), shim. One commit per row group (case-study, clustering, system-tour+evidence+grounding, stage-prep, usage).
- [ ] **Step 3:** After each group: `yarn build:workers --force`, `yarn workspace @tucaken/ai-shared test`, `just db-it`, facade snapshot unchanged, all job suites PASS.
- [ ] **Step 4: STOP — owner checkpoint** after the usage group (it drives the monthly spend cap): owner inserts a usage row via `just db-it` output or psql and confirms `monthToDateCents` matches `select sum(cost_cents) …` for that user.
- [ ] **Step 5:** Open **PR 2** (Tasks 6–8). Split into 2a (6–7) and 2b (8) if the diff exceeds ~2,000 lines excluding moves.

---

## Phase 3 — AI code into `@tucaken/ai` (PR 3)

### Task 9: Move AI code by section

**Destination map (`git mv`, tests travel, Bedrock code byte-for-byte):**

| From `packages/ai-shared/src/` | To `packages/ai/src/` |
|---|---|
| `rds/interfaces/IEmbeddingProvider.ts`, `rds/implementations/TitanEmbeddingProvider.ts` | `inputs/embedding/` |
| `rds/enrichment/*` | `inputs/chunking/` |
| `rds/interfaces/IChunkEnricher.ts`, `rds/implementations/{BedrockChunkEnricher,extractionBody,canonicalVocabExtraction}.ts`, `bedrock/BedrockBatchEnrich.ts` | `inputs/enrichment/` |
| `retrieval/*` (incl. `PgVectorRetriever` — its SQL goes to `db/repositories/inputs/PgVectorSearchRepository.ts` behind `IVectorSearch`; the retriever keeps scoring/merging logic) | `inputs/retrieval/`, `inputs/rerank/` (`IReranker`, `BedrockReranker`) |
| `rds/ontology/*` (except gap recorder), `rds/quality/*`, `rds/profile/*`, `rds/diagnostic/*`, `rag/croissant.ts` | `inputs/ontology/`, `inputs/quality/`, `inputs/profile/`, `inputs/diagnostic/`, `inputs/rag/` |
| `agent-runner.ts`, `base-agent.ts`, `types.ts` | `outputs/llm/` |
| `grounding/*`, `prose-quality/*` | `outputs/verifiers/grounding/`, `outputs/verifiers/prose-quality/` |
| `projects/case-study/case-study-schema-repair.ts` and other `*-schema*.ts` / `*-types.ts` output shapes | `outputs/schemas/` |
| `metrics.ts` (`MODEL_PRICING`), `rds/bedrock-cost.ts` pure half (`computeCostCents`, pricing table), `rds/summary-cost.ts` | `models/` — **both tables moved unchanged, not merged** |
| `observability/{bedrock,genai}.ts` | `telemetry/` |
| `chatbot/*`, `stage-prep/*` (remaining), `projects/*` (remaining: agents, orchestrators, signals) | `features/chatbot/`, `features/stage-prep/`, `features/projects/` |
| `strategist-types.ts`, `repo-entities.ts` | `features/projects/` if only projects/strategist use them; otherwise `outputs/schemas/` — decide by `git grep -l` of importers |

- Orchestrators that took a `Pool` and called a now-moved persistence function get a second, contract-based export (e.g. `runClusteringOrchestration(deps: { clustering: IClusteringRepository; context: IProjectContextReader; … }, input)`); the old `Pool`-taking signature stays as the Task 8 shim in ai-shared.
- `PhraseSkillResolver`, `backfillSkillEmbeddings`, `retrievalProbe`: take repository contracts (`import type` from `@tucaken/db/contracts`) instead of `Pool`/`PoolClient`; facade shim keeps the old signature.
- `recordBedrockCost` callers (`TitanEmbeddingProvider`, `BedrockChunkEnricher`, prose linter) receive an `IUsageSink` by constructor/option injection; the facade shim builds `PgUsageRepository` from the pool they already get. Budget check (`DEFAULT_MONTHLY_LIMIT_CENTS` logic) → `packages/ai/src/telemetry/budget.ts` reading `IUsageReader`.

- [ ] **Step 1:** Move one section at a time in this order: `models` → `telemetry` → `inputs` → `outputs` → `features`. After each: `yarn build:workers --force`, `yarn workspace @tucaken/ai test`, `yarn workspace @tucaken/ai-shared test` (facade snapshot unchanged), `bash scripts/check-boundaries.sh`.
- [ ] **Step 2:** `git grep -n -E "from 'pg'|PoolClient|\.query[<(]" packages/ai/src` → no output (excluding `import type` from `@tucaken/db/contracts`).
- [ ] **Step 3:** All job suites PASS; all docker images build.
- [ ] **Step 4: STOP — owner checkpoint** (only DB-touching change in this phase is the `PgVectorSearchRepository` extraction): owner runs `just db-it`.
- [ ] **Step 5:** Commit per section (`refactor(ai): move <section> into @tucaken/ai`), open **PR 3**.
- [ ] **Step 6:** After PR 3 merges, `packages/ai-shared/src` contains only `index.ts`, the shims, and `facade-surface.test.ts`. Verify: `find packages/ai-shared/src -name '*.ts' | grep -v -E 'index|shims|facade'` → empty (put shims in `packages/ai-shared/src/shims/`).

---

## Phase 4 — Repoint jobs, one per PR (PR 4–8)

### Task 10: Job repoint recipe (applies to Tasks 11–15)

For job `<job>`:

1. **Imports:** replace `from '@tucaken/ai-shared'` with `@tucaken/ai` / `@tucaken/db` / `@tucaken/platform` per symbol (the facade's `index.ts` says where each comes from). Update `package.json` deps and `tsconfig.json` references; remove `@tucaken/ai-shared`.
2. **Mocks:** in every `jest.mock('@tucaken/ai-shared', …)` change the module to the one the job now imports that symbol from; split a mock across modules when it mocked symbols from both. Assertions unchanged.
3. **Job SQL → `@tucaken/db`:** list with `git grep -l -E "\.query[<(]|from 'pg'" jobs/<job>/src | grep -v test`. Each becomes a contract + Pg repository per the Phase 2 recipe (inputs/outputs classification), with an integration test. SQL verbatim.
4. **Pools:** every `new Pool(` in the job → `createPool(poolConfigFromEnv(process.env))` in `run-*.ts` only; delete `src/lib/pg.ts`-style singletons (they become one `createPool` call in the root).
5. **MVC layout:**
   - `src/controllers/<use-case>.controller.ts`: `run<UseCase> = async (deps: <UseCase>Deps, input: <UseCase>Input): Promise<<UseCase>Result>` — the orchestration body moved out of `run-*.ts`. `deps` holds repository contracts, AI clients, views it needs.
   - `src/views/`: existing pure formatters/renderers (e.g. job-strategist `render/`) move here unchanged; any formatting found inline in a controller is extracted into a view function with a unit test of input → output.
   - `src/ai/inputs/`, `src/ai/outputs/` (agents → `outputs/agents/`, prompts → `outputs/prompts/`, output Zod schemas → `outputs/schemas/`).
   - `run-*.ts`: read env, `createPool`, build repositories, build AI deps, call one controller, close the pool. Dockerfile `CMD` unchanged.
6. **Shims:** delete this job's use of the ai-shared shims; delete a shim when no job uses it.
7. **Lint:** add `jobs/<job>/**` to the job rules (no model SDKs anywhere; `pg` only in `src/run-*.ts`).
8. **Verify:** `yarn build:workers --force`, `yarn workspace @tucaken/<job> test`, `yarn workspace @tucaken/db test`, `just db-it`, `bash scripts/check-boundaries.sh`, `docker build -f jobs/<job>/Dockerfile .`.
9. **STOP — owner checkpoint:** owner runs the job's non-LLM entry points locally against the stack (listed per task) and any LLM entry points up to the first Bedrock call (they will fail there until the later provider port — expected; the DB reads before it must succeed).
10. Commit in three steps (`refactor(<job>): move SQL into @tucaken/db`, `refactor(<job>): MVC layout`, `refactor(<job>): import from ai/db/platform`) and open one PR (split SQL into its own PR if > ~1,500 lines).

### Task 11: resume-import-processor
- SQL files: `run-import.ts`, `run-enrichment.ts`, `enrichment.ts`, `embed.ts`, `career-persist.ts`, `tools/*` (7). `src/bedrock/` → `src/ai/outputs/agents/` (unchanged code). `baseline-embed.ts`, `embed.ts` → `src/ai/inputs/`.
- Owner local run: `run-import.js` with a non-PII sample (no committed fixtures — owner supplies) up to the first Bedrock call.

### Task 12: ontology-importer
- SQL files: `sources/*`, `run-tag-aliases-prose-safe.ts` + the four `new Pool` roots. `categorization/` → `src/ai/outputs/` (`BedrockBatchClassifier`, `ProseSafeTagger` unchanged).
- Owner local run: `run-import.js` against the stack (pure import path, no LLM).

### Task 13: article-pipeline
- SQL files: `lib/*` (incl. `lib/pg.ts` singleton), `evals/*`. `agents/` → `src/ai/outputs/agents/`, `prompts/` → `src/ai/outputs/prompts/`, `lint/` + `qa-gate.ts` → `src/views/` only if pure (else `src/controllers/`). `research-agent.ts` (Bedrock KB retrieve) → `src/ai/inputs/`.
- Owner local run: `run-pipeline.js` up to the first Bedrock call.

### Task 14: ingestion (largest SQL surface: ~31 files)
- Split into two PRs: 14a SQL (`persistence/*`, `util/*`, `facts/*`, `knowledge/*`, 13 `new Pool` roots), 14b MVC + imports (`RepoIngestionOrchestrator.ts` → `src/controllers/ingest-repo.controller.ts`; `narrative/` → `src/ai/outputs/`; `facts/`, `acquisition/` stay as non-AI domain code).
- Owner local run: `run-rollup.js`, `run-build-repo-facts.js`, `run-stamp-doc-types.js` against the stack.

### Task 15: job-strategist (192 imports, ~28 SQL files)
- Split into two PRs: 15a SQL (`lib/db/*` singleton, `ats/*`, `lib/*`, `evals/*`), 15b MVC + imports (`agents/` → `src/ai/outputs/agents/`, `prompts/` → `src/ai/outputs/prompts/`, `render/` → `src/views/`, `services/` → `src/controllers/` where they orchestrate).
- The 28 `runAgent` mocks change module name to `@tucaken/ai` here.
- Owner local run: `run-pipeline.js`, `run-coach.js`, `run-clustering.js`, `run-case-study.js` up to the first Bedrock call.

### Task 16: public-api
- `src/lib/pg.ts` → `createPool`; its one query file → `db/src/repositories/outputs/PgPublishedArticleRepository.ts` (published articles read). Imports → `@tucaken/platform` / `@tucaken/db`. (Route MVC for services follows with admin-api.)
- Owner local run: `yarn workspace @tucaken/public-api dev` against the stack, `curl localhost:<port>/health` → 200.

---

## Phase 5 — Remove the facade (PR 9)

### Task 17: Delete `@tucaken/ai-shared`

- [ ] **Step 1:** `git grep -n "@tucaken/ai-shared" -- ':!docs' ':!yarn.lock'` → only `packages/ai-shared/`, `tsconfig.workers.json`, CI, Dockerfiles.
- [ ] **Step 2:** Delete `packages/ai-shared/`; remove it from `tsconfig.workers.json` references + `paths`, the CI matrix + docker smoke, every Dockerfile, root workspaces; `yarn install` (lockfile regenerates via yarn).
- [ ] **Step 3:** Add to boundaries lint: `@tucaken/ai-shared` forbidden everywhere (guards against resurrection).
- [ ] **Step 4:** Full verification block from Global Constraints + all images build + `bash scripts/check-boundaries.sh`.
- [ ] **Step 5: STOP — owner checkpoint:** `just stack-reset && just stack-up && just db-it`.
- [ ] **Step 6:** Commit `refactor: remove the ai-shared facade`, open PR.

## Not in this plan (owner-led, later)

- Bedrock → Claude API (`@tucaken/ai/outputs/llm` provider) and Vertex embeddings (`inputs/embedding`), pricing merge in `models/` — owner ports and tests step by step.
- `admin-api` repositories + route SQL → `@tucaken/db`, and admin-api MVC.
