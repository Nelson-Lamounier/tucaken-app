# AI layer and database layer restructure — design

- **Date:** 2026-12-10
- **Status:** draft, builder-checked, awaiting approval
- **Context:** GCP migration Phase 2 (Bedrock → Claude API + Vertex). This
  restructure runs *before* the provider port so the port lands in the new
  layout.

## 1. Intent

Tucaken's AI code has no home. Model calls, embeddings, prompt plumbing, SQL
and domain logic sit side by side in `packages/ai-shared` (190 source files)
and inside five jobs. `packages/ai-shared/src/rds/` alone holds 71 files that
mix repositories, the embedding provider, an LLM caller and cost tracking.
Every change ripples: swapping the model provider touches database files, and
a schema change touches prompt files.

The owner wants:

1. **All AI/ML code centralised in one place**, split into **inputs** (what
   the models read: embeddings, chunking, retrieval, rerank) and **outputs**
   (what generates: LLM client, agents, verifiers, output schemas), plus
   other sections where they earn their place.
2. **A dedicated database layer** that owns every database handle: pool,
   RLS transactions, retries, and all reads/writes — including the storage
   of generated content (resumes, articles, case studies, pipeline runs).
3. **Isolation**: a change in one layer does not ripple into the other.

## 2. Goals, non-goals, anti-goals

**Goals**

- Two packages with enforced boundaries: `@tucaken/ai` and `@tucaken/db`.
- `@tucaken/ai` never imports `pg`; `@tucaken/db` never imports an LLM or
  embedding SDK. Enforced by package dependencies *and* an ESLint rule, so a
  violation fails CI rather than review.
- One model registry and one pricing table (today there are two that
  disagree: `metrics.ts` `MODEL_PRICING` and `rds/bedrock-cost.ts` `PRICING`).
- The Bedrock → Claude API / Vertex port (Phase 2 steps 1–2) happens inside
  the new structure, touching only `@tucaken/ai`.

**Non-goals (this design)**

- Moving `admin-api`'s 14 repositories and the raw SQL in its route handlers
  into `@tucaken/db`. Planned as a follow-up pass (option C deferred).
- `services/public-api`'s single query file — follows with admin-api.
  (Job SQL is **in** scope — see section 8.)
- Changing any behaviour, prompt text, SQL text or schema during the move.
- Rewriting the 28 test files that mock `runAgent`. Their *contract* is kept;
  only the mocked module name changes (`'@tucaken/ai-shared'` →
  `'@tucaken/ai'`) in the PR that repoints that job.
- Merging the two pricing tables during the move (see section 9).

**Anti-goals (failure even if it compiles)**

- A big-bang PR mixing file moves with behaviour changes — unreviewable and
  un-bisectable.
- A "boundary" that only exists as folder names (that is how `rds/` reached
  71 files).
- Breaking the 396 `from '@tucaken/ai-shared'` imports in one go with no
  green CI in between.
- Leaking `PoolClient` / `pg` types through `@tucaken/ai`'s public API.

## 3. Constraints

- Yarn 4 workspaces; workers build via `tsc -b tsconfig.workers.json`
  (project references, `NodeNext`, CommonJS output). New packages join that
  reference graph. Use `--force` after moves — incremental builds miss them.
- Workers tests run on Jest; each workspace declares its own `jest`,
  `ts-jest`, `@types/jest`.
- `@tucaken/db` today is the migrator only (own `tsconfig.json`,
  `moduleResolution: Node`, Cloud Run Job image built by `db/Dockerfile`).
  It must keep building and running `db-migrate` unchanged.
- Consumers: all 396 imports use the root barrel `@tucaken/ai-shared`
  (no deep imports) — jobs: job-strategist 192, ingestion 70,
  article-pipeline 28, ontology-importer 28, resume-import-processor 17;
  public-api 6. The barrel is a single choke point we can exploit.
- CI matrix (`workers-test`, `workers-docker`, path filter `workers`) must
  include the new package.
- Repo rules: arrow functions for new code, no nested ternaries, no `as any`,
  complexity ≤ 10, UK English, context7 before writing against any library.

## 4. Approaches considered

| | Approach | Trade-off | Verdict |
|---|---|---|---|
| A | **Two packages, enforced boundaries.** `packages/ai` + `db` workspace gains a runtime access layer. Ports and adapters: `db` publishes contracts, `ai` depends on contracts only, jobs wire implementations. | Largest move; every job's wiring changes. Boundary is mechanical, not conventional. | **Chosen** by the owner. |
| B | One package, folders only (`ai-shared/src/ai/{inputs,outputs}`, `ai-shared/src/database`). | Cheap, but separation is convention only — drift returns. | Rejected. |
| C | A plus migrating admin-api repositories + route SQL now. | Total separation, doubles scope, delays the Bedrock port. | Deferred to a follow-up. |

## 5. Target structure

```
packages/ai/                     @tucaken/ai
  src/
    inputs/                      what the models read
      embedding/                 IEmbeddingProvider, provider impls (Titan → Vertex)
      chunking/                  packChunks, groupChunksByFile, assignSkillsToChunks
      retrieval/                 PgVectorRetriever *logic*, query expansion
      rerank/                    IReranker, reranker impls
      enrichment/                chunk enricher (LLM-backed input preparation)
    outputs/                     what generates
      llm/                       LlmClient seam, provider impl, runAgent, BaseAgent
      agents/                    shared agents (clustering, case-study, system-tour…)
      verifiers/                 grounding verifier, prose linter
      schemas/                   output Zod schemas + repair (case-study-schema-repair…)
    models/                      model registry + the single pricing table
    telemetry/                   GenAI spans, cost/usage metrics, invocation log sink
    features/                    domain AI pipelines that compose inputs+outputs
      chatbot/  stage-prep/  projects/
    index.ts                     public barrel

db/                              @tucaken/db
  migrations/                    unchanged
  src/
    migrate/                     bootstrap runner (moved from src/bootstrap.ts, src/index.ts)
    client/                      pool factory, withUserRls, withDbConnectRetry, hydrate env
    contracts/                   record types + repository interfaces (no runtime, no pg)
      inputs/                    chunks, vectors, ontology, profile, career history
      outputs/                   case studies, clusters, stage prep, articles, runs, usage
    repositories/                pg implementations of contracts/
      inputs/
      outputs/
    index.ts                     runtime barrel (client + repositories)
    contracts.ts                 types-only barrel → `@tucaken/db/contracts`

packages/platform/               @tucaken/platform — leaf package, no workspace deps
  logger/ crypto/ (KMS envelope) emf/ config/ (feature flags) errors/
  github/ security/ sbom/ observability (non-GenAI)/ cache/ (Redis)

packages/ai-shared/              @tucaken/ai-shared — transitional FACADE only:
  index.ts re-exports @tucaken/{platform,db,ai}; deleted in the final PR
```

### Job layout (every job)

```
jobs/<job>/src/
  run-*.ts                      composition root: pool, repositories, LlmClient, embedder
  ai/
    inputs/                     job-specific retrieval/context building
    outputs/                    job-specific agents, prompts, output schemas
  ...                           non-AI orchestration (unchanged)
```

- Job agents and prompts stay in their job, under `src/ai/{inputs,outputs}`.
  They reach a model **only** through `@tucaken/ai` (`LlmClient` /
  `runAgent`), never a provider SDK directly — enforced by lint: model SDKs
  are forbidden in `jobs/**`.
- Anything used by **two or more jobs** moves into `@tucaken/ai`.
- Job SQL (about 78 files: ingestion 31, job-strategist 28,
  article-pipeline 7, resume-import-processor 7, ontology-importer 5) moves
  into `db/src/repositories/{inputs,outputs}` behind contracts; `pg` is
  forbidden in `jobs/**` outside `run-*.ts` composition roots.
- Consequence: a prompt change rebuilds and redeploys only its job.
- All 25 `new Pool(...)` sites (jobs, public-api, three ai-shared
  repositories) are replaced by one `createPool()` in `db/src/client/`.

### Out of scope for this restructure (owner, 2026-12-10)

- **No Bedrock → Claude API / Vertex port.** The move keeps Bedrock code
  byte-for-byte; the owner ports it later, step by step, testing each step.
- **Database changes are verified by the owner locally** against the
  `deploy/local` stack as each one is created, not only by CI.

### Model-view-controller (owner requirement, 2026-12-10)

Every job follows model-view-controller on top of the package split:

| Role | Lives in | Does | Never does |
|---|---|---|---|
| **Model** | `@tucaken/db` (`contracts/` + `repositories/`) | Data access and row mapping, behind contract interfaces | Business rules, model calls, formatting |
| **View** | `jobs/<job>/src/views/` (and prompt builders in `src/ai/outputs/prompts/`) | Pure functions: data in, text/JSON/bytes out (resume render, reports, prompt text) | I/O of any kind: no DB, no network, no clock reads |
| **Controller** | `jobs/<job>/src/controllers/` | One use case each: load via models, call AI via `@tucaken/ai`, shape via views, persist via models | SQL, SDK calls, string formatting |

```
jobs/<job>/src/
  run-*.ts         composition root only: read env, createPool, build repositories,
                   build AI clients, call one controller (Dockerfile CMDs unchanged)
  controllers/     use-case orchestration
  views/           pure renderers / formatters
  ai/inputs/       job-specific context building / retrieval
  ai/outputs/      job-specific agents, prompts, output schemas
```

`admin-api` adopts the same split in its own later pass (routes → controllers,
`lib/repositories` → `@tucaken/db`, response serialisers → views).

### Dependency direction

```
jobs/*  ──► @tucaken/ai ──► @tucaken/db/contracts   (types only)
   │            │            ▲
   ├──────► @tucaken/db ─────┘                      (runtime: pool + repositories)
   │            │   │
   └──────► @tucaken/platform ◄┘                    (leaf: logger, crypto, emf, config)

@tucaken/ai-shared (facade, transitional) ──► platform, db, ai   — nothing depends on it except jobs
```

`ai` and `db` both depend on `platform`; `platform` depends on neither.
Because `ai-shared` becomes a pure facade *above* all three, its re-exports
create no project-reference cycle.

- `@tucaken/ai` may import **only** `@tucaken/db/contracts`, and only with
  `import type`. It never sees `pg`, `PoolClient` or a repository class.
- `@tucaken/db` depends on `pg` and `@tucaken/platform` only; never on
  `@tucaken/ai` or any model SDK.
- **Jobs are the composition root**: each `run-*.ts` builds the pool, builds
  repositories, builds the LLM client and embedder, and passes them in.

### How mixed files are split

20 files in `projects/`, `stage-prep/` and `cache/` mix SQL with logic
(`*-loader.ts`, `*-persistence.ts`, and orchestrators that take a `Pool`).
Rule:

- `*-loader.ts` / `*-persistence.ts` → `db/src/repositories/{inputs,outputs}/`
  behind a contract in `db/src/contracts/`.
- Orchestrators stay in `@tucaken/ai/features/*` and receive repository
  contracts instead of a `Pool`.
- `pg-semantic-cache.ts` → `@tucaken/db` repository; `cache/` Redis code goes
  to `@tucaken/platform` (it is platform, not AI).
- **Moved orchestrators keep a `Pool`-accepting shim** in the facade
  (`xxxWithPool(pool, …)` builds the repositories and calls the new
  contract-based function) so job call sites compile unchanged until that
  job's repoint PR deletes the shim usage.
- **Code mixing embeddings and SQL** (`rds/ontology/PhraseSkillResolver.ts`,
  `backfillSkillEmbeddings.ts`, `rds/quality/retrievalProbe.ts`) goes to
  `@tucaken/ai/inputs` and reads/writes through `db` contracts — the AI side
  owns the orchestration, `db` owns the SQL.
- **Cost and budget** (`recordBedrockCost`, monthly cap): the write becomes a
  `UsageSink` contract in `db/contracts/outputs/usage` with a pg
  implementation; the budget *check* lives in `@tucaken/ai/telemetry` and
  reads spend through a `UsageReader` contract. Providers receive the sink by
  injection instead of importing a DB function.

### Inputs vs outputs: classification rule

- **Input** = runs *before* generation to prepare or fetch what a model reads,
  or produces vectors. Embedding, chunking, chunk enrichment, retrieval,
  rerank, ontology resolution that feeds prompts.
- **Output** = calls a generating model or shapes/validates/persists what it
  produced. LLM client, agents, verifiers, output schemas.
- The same split applies to the database contracts, so "where is generated
  resume storage?" has one answer: `db/src/contracts/outputs/`.

## 6. Migration strategy (staged, each PR green)

The barrel choke point lets us move code without touching 396 import sites
in the same PR.

1. **PR 1 — scaffold + platform.** Create `packages/platform`,
   `packages/ai`; extend `db` (contracts/client/repositories folders,
   `exports` map with `./contracts`). `db/tsconfig.json` extends the workers
   base (NodeNext, `composite`) and joins `tsconfig.workers.json`; migrator
   moves to `db/src/migrate/`, `db/Dockerfile` `test -f` and `CMD` repoint to
   `dist/migrate/index.js` (behaviour verified by the `migrations-from-empty`
   CI job). Move logger/crypto/emf/config/github/security/sbom/Redis cache
   into `platform`; `ai-shared` re-exports them. All job and public-api
   Dockerfiles gain `COPY packages/{platform,ai}` + `db` and focus the new
   workspaces — Dockerfiles change from PR 1 on; job *source* does not.
   CI matrix + ESLint boundary rule added.
2. **PR 2 — move database code.** Move `rds/` repositories, `with-user-rls`,
   `withDbConnectRetry`, `hydrate-rds-env`, and split the 20 mixed files
   into `@tucaken/db`. `ai-shared`'s barrel **re-exports** the moved symbols
   so job imports keep compiling. Tests move with their files.
3. **PR 3 — move AI code.** Move inputs/outputs/models/telemetry/features into
   `@tucaken/ai`; `ai-shared` barrel re-exports. Merge the two pricing tables
   into `models/` (the one behaviour-visible change; covered by tests).
4. **PR 4..n — repoint consumers, one job per PR.** Replace
   `@tucaken/ai-shared` imports with `@tucaken/ai` / `@tucaken/db` in a job,
   wire repositories at its composition root, drop its `*WithPool` shim
   usage, rename the module in its `jest.mock(...)` calls, **move the job's
   SQL into `@tucaken/db`**, and regroup its agents/prompts under
   `src/ai/{inputs,outputs}`. A large job may split into two PRs (SQL, then
   AI regroup). Smallest job first (resume-import-processor → ontology-importer
   → article-pipeline → ingestion → job-strategist).
5. **Final PR — remove re-exports.** Delete the transitional re-exports; the
   ESLint rule now forbids `@tucaken/ai-shared` from re-exporting AI/DB code.
6. **Then** Phase 2 provider port lands entirely inside `@tucaken/ai`
   (`outputs/llm` provider swap, `inputs/embedding` Vertex provider).

Verification per PR: `yarn build:workers --force`, workers typecheck, every
workspace's Jest suite, `workers-docker` image smoke tests, root
`yarn typecheck && yarn lint && yarn test`. Moves use `git mv` so history
follows the files.

## 7. Boundary enforcement

- **Package manifests:** `@tucaken/ai` lists no `pg`; `@tucaken/db` lists no
  `@anthropic-ai/sdk` / `@google-cloud/vertexai` / `@aws-sdk/client-bedrock*`.
- **ESLint `no-restricted-imports`** (workers config):
  - in `packages/ai/**`: forbid `pg`, `@tucaken/db` (runtime barrel);
    allow `@tucaken/db/contracts` with `import type` only
    (`@typescript-eslint/consistent-type-imports` + restricted value import).
  - in `db/**`: forbid `@tucaken/ai`, model SDKs.
  - in `packages/ai-shared/**` (after the final PR): forbid both.
- These lint rules are **blocking** for the two new packages even though the
  existing workers lint job is report-only (84 pre-existing errors).

## 8. Decided

- Option A (owner).
- Job SQL moves into `@tucaken/db`, per job, in that job's repoint PR(s)
  (owner).
- Job-specific agents and prompts stay in each job under
  `src/ai/{inputs,outputs}`, reaching models only through `@tucaken/ai`;
  anything two or more jobs share moves into `@tucaken/ai` (owner).
- Both code and generated-content storage are in scope (owner).
- `inputs` / `outputs` top-level sections, plus other sections where they
  earn their place (owner).

## 9. Builder's calls (proposed, correctable)

- Package names `@tucaken/ai` and the existing `@tucaken/db`.
- Contracts live in `@tucaken/db/contracts` (types-only entry point) rather
  than a third package — fewer packages, same guarantee via lint.
- `ai-shared` survives as the non-AI platform package; renaming it (e.g.
  `@tucaken/platform`) is out of scope.
- Domain AI pipelines go under `@tucaken/ai/src/features/` rather than being
  forced into inputs/outputs, because they compose both.
- Staged re-export strategy (section 6) rather than a one-shot import rewrite.
- A fourth package, `@tucaken/platform`, as the dependency leaf; `ai-shared`
  becomes a temporary facade and is deleted (this resolves the cycle the
  facade would otherwise create).
- **Pricing merge deferred to the provider port.** The tables disagree today
  (Haiku 4.5: `metrics.ts` $1/$5 vs `bedrock-cost.ts` $0.80/$4; dollars vs
  cents; only `bedrock-cost.ts` drives the monthly cap). Phase 2 replaces
  every model id anyway, so `models/` gets one table with Claude API and
  Vertex prices in the port, not a reconciled Bedrock table nobody will use.
- `db-migrate` image output path may change (`dist/migrate/`); its behaviour
  may not.

## 10. Open questions

None. Builder check (2026-12-10) answered; remaining calls are in section 9.
