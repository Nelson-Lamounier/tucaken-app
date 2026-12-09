# GCP Rebuild Strategy — Tucaken (AWS → Google Cloud, monorepo + Terraform)

> **Date:** 2026-12-06 · **Status:** proposal, nothing changed yet
> **Starting point:** every AWS resource is deleted, including RDS, S3, Cognito and all data. Nothing is serving.
> **Goal:** rebuild the whole product on Google Cloud, with Terraform for infrastructure and **tucaken-app as the single monorepo** for all deployable code.
> **Evidence:** read-only review on 2026-12-06 of tucaken-app (`origin/main` 36348b53), ai-applications, tucaken-infra, tucaken-infra-prod, cdk-scripts, kubernetes-bootstrap (`origin/main` f642125), kubernetes-platform, frontend-portfolio, tucaken-quota-app, tucaken-signal and `TSE-Projects/portfolio-app` (existing GCP Terraform).

---

## 1. What the review found (the facts that drive the plan)

1. **This is a rebuild, not a migration.** No data survived, so there is no replication, cutover window, user migration or re-embedding. That removes the riskiest half of any normal cloud migration.
2. **EKS was already retired before deletion.** The last running shape was **one EC2 host running Docker Compose + Caddy** (`tucaken-infra-prod/deploy/`). admin-api already has a **backend-agnostic job dispatcher** (`admin-api/src/lib/jobs/dispatch.ts`, `JOB_BACKEND=k8s|docker`, PR #289), and a small `job-runner.js` mimics the Kubernetes Job API. A third backend (`cloudrun`) fits the same seam.
3. **Reusable GCP Terraform already exists.** `TSE-Projects/portfolio-app/infra/terraform` has `bootstrap/` + `modules/{project_services,github_oidc,artifact_registry,cloud_sql,cloud_run}` + `envs/prod`, with keyless GitHub deploys (WIF, repo-ID and owner-ID pinned, `production` environment only), a Postgres 18 Cloud SQL module and a no-traffic-tag → smoke → promote deploy workflow. Copy these modules rather than writing from scratch.
4. **The AI layer is mostly centralised.** `runAgent` (`ai-applications/applications/shared/src/agent-runner.ts`) is the single Bedrock Converse wrapper (~37 callers). Outside it: 8 direct Converse sites, a few InvokeModel sites (already Anthropic Messages JSON), Titan embeddings, `amazon.rerank-v1:0`, Bedrock batch inference, Textract (fallback only), and **~85 hard-coded model-ID literals** plus `cachePoint` prompt-caching blocks in ~20 prompt files.
5. **The schema is portable.** It is plain Postgres 18 with `vector` + `uuid-ossp`, no RDS-only roles or extensions, RLS via `SET LOCAL ROLE tucaken_app`, and every vector column is `vector(1024)` HNSW cosine. **`gemini-embedding-001` supports output dimensionality 128–3072**, so 1024 keeps the schema unchanged. (`text-embedding-005` maxes at 768, so avoid it.)
6. **Several pieces only work on Kubernetes or AWS:** `platform-job-watcher` (watches the k8s Jobs API to mark failed runs), Pushgateway metrics from jobs, the file-mounted job-image map (`/etc/admin-api/images` from SSM), the Cognito M2M client-credentials flow (created by hand, not in IaC), the KMS envelope encryption of OAuth tokens, `self-healing` (EC2/kubeadm remediation), the chatbot Lambdas behind API Gateway, and the SES subscription Lambdas.
7. **Identity is shared.** One Cognito pool and client served tucaken-app, admin-api **and** the portfolio admin (NextAuth). The app uses the hosted-UI authorization-code flow (social) and server-side `InitiateAuth` (password).
8. **There is a lot of dead weight to drop:** EKS/Karpenter/ALB/WAF/ExternalDNS stacks, all kubeadm leftovers, Step Functions pipelines, DynamoDB content tables (data gone; Postgres is canonical), the Bedrock KB/Agent path, redis-broker (unused), Crossplane, ARC runners, Headlamp, OpenCost, YACE/Steampipe, cdk-scripts, synthetic-monitor (disabled).

---

## 2. Target architecture (cost-first, serverless containers)

**Choice: Cloud Run (services + Jobs), not GKE and not a VM.** It costs nothing while idle, has no cluster to run, and the free tier covers low traffic. The dispatcher seam already exists. GKE would keep the k8s dispatcher unchanged, but its pod costs are always on. A Compute Engine VM with Compose would be the fastest lift, but that means patching an OS and managing a single host again.

### 2.1 Cloud Run vs GKE Autopilot

Both run the same container images, so the choice can be reversed later without rewriting application code.

| | Cloud Run | GKE Autopilot |
|---|---|---|
| Operating model | Fully managed containers; no cluster, nodes or manifests | Managed Kubernetes; Google runs the nodes, you write manifests (Helm/ArgoCD, Ingress, quotas) |
| Idle cost | Scales to zero; pay per request/instance-second | Pods run 24/7; pay per pod vCPU/memory-hour |
| Cluster fee | None | $0.10/cluster/hour (~$73/month), covered by the GKE free tier credit ($74.40/month per billing account, one zonal or Autopilot cluster) |
| Compute, 4 always-on services at low traffic | ~$0–15/month (free allowance, then per use) | ~$100–150/month (x86 pod vCPU $0.0561/hour on demand, plus memory) |
| Load balancer | Included (domain mappings) | ~$18+/month |
| Estimated infrastructure total, before LLM tokens | **~$15–60/month** | **~$150–220/month** |
| Batch / pipeline work | Cloud Run Jobs + Cloud Scheduler | Kubernetes Jobs + CronJobs (the existing `JOB_BACKEND=k8s` path) |
| What must be rebuilt | Dispatcher backend, run reconciler | ArgoCD, ingress controller, ExternalSecrets equivalent, job watcher, observability stack, node/cluster upgrades |
| Limits | No GPUs on the default path, narrower Job overrides, no service mesh, per-instance in-memory caches | Few; full Kubernetes feature set |

GKE prices are from the GKE pricing page (December 2026); verify both columns in the pricing calculator before committing.

**Decision:** launch on Cloud Run. It is roughly 3–5x cheaper at Tucaken's traffic and removes the platform work that a single maintainer paid for on EKS.

**Move to GKE Autopilot when any of these becomes true:**

- Cloud Run compute stays above ~$150/month because traffic keeps instances warm all day (scale-to-zero no longer saves anything).
- A workload needs GPUs, a service mesh, sidecar-heavy pods, or per-run resource sizing that one-Job-per-profile cannot express.
- Many tightly coupled long-running workers need to talk to each other inside one network.

The move is a Terraform module swap (`cloud_run_service`/`cloud_run_job` → a GKE cluster + manifests) plus `JOB_BACKEND=k8s`, which already exists in `dispatch.ts`.

| Concern | Target | Notes |
|---|---|---|
| Web app (tucaken-app SSR) | Cloud Run service `web` | `tucaken.io`, `tucaken.com` (+www) |
| admin-api (BFF) | Cloud Run service `admin-api` | Public ingress (GitHub webhook) + app-level auth |
| public-api (portfolio read API, chatbot) | Cloud Run service `public-api` | `api.nelsonlamounier.com` |
| Portfolio site (Next.js 16, ISR) | Cloud Run service `portfolio` | `nelsonlamounier.com`; ISR cache is per instance, acceptable |
| Worker pipelines | **Cloud Run Jobs**, one per (image, profile) | Up to 7-day task timeout; admin-api dispatches via `RunJob` with env/args overrides |
| Cron jobs | **Cloud Scheduler → Cloud Run Jobs** | account-sweep, reconcile-github-installations, ontology import/follow-up, rag-eval, run-reconciler |
| DB migrations | Cloud Run Job `db-migrate` (existing checksummed ledger runner) | Run by CI before each deploy |
| Database | **Cloud SQL for PostgreSQL 18** + pgvector, Cloud SQL connector | No PgBouncer: Cloud Run cannot host plain TCP. Budget connections instead (section 6) |
| Cache | **None at first.** Add Memorystore for Valkey only if measured | Usage is DEL-invalidation and an AI-gen exact cache; confirm every caller fails open |
| Object storage | **Cloud Storage** (V4 signed URLs) | Buckets: `uploads`, `article-assets` (public read via CDN or public-api), `batch` |
| Identity | **Identity Platform** (email/password + Google + GitHub) | Fresh start, so no user migration |
| Service-to-service auth | **Google-signed ID tokens** (runtime service account, audience = callee URL), verified with `jose` | Replaces the Cognito M2M client secret |
| LLM | **Claude API, direct from Anthropic** (`@anthropic-ai/sdk`, Messages API) | Not Bedrock, not Vertex. Billed by Anthropic, separate from Google billing. API key in Secret Manager (Workload Identity Federation later, if a keyless setup is wanted). Native `cache_control` prompt caching |
| Embeddings | Vertex `gemini-embedding-001`, `outputDimensionality: 1024` | Schema unchanged. Anthropic has no embedding model, so this (and rerank, if re-enabled) is the only Vertex dependency |
| Rerank | Vertex AI Ranking API, or disable at first | Only one caller (strategist research agent) |
| OCR fallback | Document AI OCR, deferred | `pdf-parse` stays primary |
| Batch inference | **Claude Message Batches API** (50% of standard price, asynchronous) | Replaces Bedrock batch inference for ontology and enrichment; `ENRICH_BATCH=0` / online classification until ported |
| Token encryption | **Cloud KMS** (same envelope pattern) | Fresh DB, so nothing to re-encrypt |
| Secrets/config | **Secret Manager**, injected as env per Cloud Run revision | Replaces SSM + Secrets Manager + ESO + render-env.sh |
| Registry | Artifact Registry (one Docker repo, cleanup policy) | |
| CI/CD | GitHub Actions → WIF (no keys) | Reuse portfolio-app's `github_oidc` module |
| Observability | Cloud Logging (pino JSON), Cloud Trace (OTLP), Cloud Monitoring uptime checks + alerts, Error Reporting | Self-hosted Grafana stack dropped; Grafana Cloud free tier is an optional add-on later |
| Edge | Cloud Run domain mappings at first; global external ALB + Cloud Armor later if abuse or scale needs it | ALB costs ~$18+/month even when idle |
| DNS | **Cloud DNS** zones for tucaken.io, tucaken.com, nelsonlamounier.com | Recreate ImprovMX MX records for tucaken.com |
| Email (portfolio subscriptions) | Third-party transactional email (Resend/Postmark/SendGrid) | GCP has no SES; Identity Platform sends its own auth emails |

---

## 3. Monorepo layout (tucaken-app becomes the monorepo)

The root stays the web app, so the large `src/` tree doesn't move and CLAUDE.md paths stay valid. Everything else becomes a Yarn 4 workspace (all repos already use yarn@4.12.0).

```text
tucaken-app/
  src/                         # web (TanStack Start) — unchanged
  admin-api/                   # unchanged location
  services/public-api/         # ← ai-applications/api/public-api
  apps/portfolio/              # ← frontend-portfolio/apps/site
  jobs/
    ingestion/                 # ← ai-applications/applications/ingestion
    job-strategist/            # ← …/job-strategist  (pipeline, coach, case-study, clustering, rag-eval)
    article-pipeline/
    resume-import-processor/
    ontology-importer/
  packages/
    ai-shared/                 # ← @bedrock/shared, renamed @tucaken/ai-shared
    script-utils/              # if still needed after AWS removal
  db/                          # ← platform-rds-bootstrap + migrations (now a workspace)
  infra/terraform/
    bootstrap/                 # project, APIs, state bucket, WIF, budget (local state)
    modules/                   # copied from portfolio-app + new ones
    envs/prod/                 # (envs/dev later)
  deploy/local/compose.yml     # Postgres+pgvector, fake-gcs-server, Firebase Auth emulator
  .github/workflows/           # path-filtered per workspace
```

- **Keep the history.** Import each repo with `git subtree add --prefix=<path>` (or `git filter-repo --to-subdirectory-filter` then merge `--allow-unrelated-histories`), so blame and the case-study evidence survive. Archive the source repos read-only on GitHub afterwards.
- **Don't import:** self-healing, chatbot Lambdas, `infra/` CDK, synthetic-monitor, platform-job-watcher (logic is rebuilt as a reconciler job), tucaken-infra(-prod), kubernetes-bootstrap/platform, cdk-scripts.
- **Stay separate products:** tucaken-quota-app and tucaken-signal (no runtime link to Tucaken).
- **Per-workspace test runners are fine.** Jest stays in admin-api, the jobs, public-api and portfolio; Vitest stays in web. Converge later only if it pays off.
- **Normalise DB env names to one scheme (`PG_*`).** Today there are three: `PG_*`, `RDS_*` and libpq `PG*`.

---

## 4. Keep / rebuild / drop (component decisions)

| Component | Decision | Work |
|---|---|---|
| Job dispatch (`dispatch.ts`) | **Rebuild**: add `JOB_BACKEND=cloudrun` | Map builder output → `RunJob` overrides (env, args, timeout). Resources are fixed per Cloud Run Job, so define one Job per profile. Drop the image map: CI sets each Job's image, and admin-api dispatches by Job **name** |
| Per-Job GitHub token Secret | **Rebuild** | Don't pass tokens as env overrides (they are visible in execution metadata). The job mints its own installation token from the GitHub App key in Secret Manager, given `installation_id` |
| platform-job-watcher | **Replace** with a `run-reconciler` Cloud Run Job every 5 min | Store `execution_name` on `pipeline_runs` / `resume_imports` at dispatch; reconciler checks execution status and marks rows failed (same linked-table logic) |
| Strategist concurrency cap (ResourceQuota 25 pods) | **Replace** | Extend the existing `strategist-dispatch-gate.ts` to count running rows in the DB |
| Pushgateway metrics | **Replace** | Structured log line per run → log-based metrics, or OTLP metrics push |
| `runAgent` + direct Converse sites | **Port** to the Claude API (`@anthropic-ai/sdk`) | Own the `SystemContentBlock` type (drop the Bedrock types), `cachePoint` → `cache_control`, Converse tool format → Messages `tools`, thinking via `thinking: {type: "adaptive"}` + `output_config.effort` (fixed `budget_tokens` is rejected on current models). Current models reject forced `tool_choice` (`any`/`tool`): use `auto` + `strict: true` tools or structured outputs (`output_config.format`). Handle `stop_reason: "refusal"`. Log `usage.cache_read_input_tokens` per call to prove caching works (it read 0 on Bedrock for the resume writer) |
| Model IDs (~85 literals) | **Centralise** in one `models.ts` registry + env overrides | Default tiers: `claude-sonnet-5-5` for strategist/writer, `claude-haiku-5-5` for guards and classifiers, `claude-opus-5-5` only where measured quality needs it. Re-key the cost ledger (`bedrock-cost.ts` → `llm-cost.ts`) on Claude API model IDs and prices |
| Titan embeddings | **Replace** with `gemini-embedding-001` @1024 | `TitanEmbeddingProvider` → `VertexEmbeddingProvider` behind the same interface |
| Rerank, Textract, KB retrieve | **Defer / drop** | KB retrieve and DynamoDB lookups are dead code, so delete them |
| Bedrock batch inference | **Port** to the Claude Message Batches API | Results come back in any order: key by `custom_id`, never by position |
| S3 usage (admin-api, jobs, public-api) | **Port** behind one `ObjectStore` interface | Browser uploads go **directly** to signed URLs (fixes the 50 MB in-memory buffering) |
| Cognito (auth, admin ops, M2M) | **Replace** | Firebase Auth JS SDK for sign-in UI → server session cookie (firebase-admin) → `jose` verify against securetoken JWKS; admin disable/delete via Admin SDK; M2M via ID tokens. Rename `users.cognito_sub` → `auth_subject` |
| Cost Explorer / CloudWatch finops page | **Rebuild later** | Cloud Billing export → BigQuery; hide the page until then |
| KMS envelope (`kmsEnvelope.ts`) | **Port** to Cloud KMS | Same interface |
| Migrations (125 files, duplicate numbers) | **Squash to a baseline** | No data exists: generate `000_baseline.sql` from a schema-only dump after applying all migrations locally, archive the originals, keep the ledger and checksum runner going forward |
| EMF / X-Ray emitters, `observability/k8s.ts` | **Replace** | Pino → Cloud Logging severity mapping; OTel exporter → Cloud Trace |
| Portfolio site | **Port** | Drop the ECS/X-Ray OTel detectors, SSM metrics token and S3 static sync; base image `node:22-slim` |
| Chatbot (portfolio) | **Rebuild** as a public-api route calling the Claude API (streaming) | Replaces the two Lambdas + API Gateway |
| Email subscriptions (portfolio) | **Rebuild** in public-api + Postgres table + email provider | Replaces DynamoDB + SES Lambdas |

---

## 5. Phases

### Phase 0 — Safeguards and decisions (days 1–3) ⚠ do first

These steps cost money or assets if skipped:

1. **Domains.** Check where `tucaken.io`, `tucaken.com` and `nelsonlamounier.com` are registered. They were in the AWS *management* account (Route 53 Domains). If that account is closed or suspended, renewal and transfer are at risk. Confirm expiry dates; transfer to a registrar you control, or keep them in AWS with auto-renew on.
2. **Stripe (live mode).** The DB is gone but Stripe still has the customers and subscriptions. List active subscriptions and pause or cancel them, so nobody is charged for a service that is down. Disable the dead webhook endpoint.
3. **GitHub App** (`tucaken`). Its webhook points at a dead URL: disable it or set it inactive. Rotate its private key at rebuild time (the old one lived in Secrets Manager).
4. **Secrets inventory.** List every external credential that must be re-issued: Anthropic API key (Claude Console), Stripe keys + price IDs, GitHub App ID/key/webhook secret, Tavily, Intercom, ImprovMX, revalidation secret. Nothing AWS-hosted survives, so each comes from its provider.
5. **Billing, two accounts.** Google Cloud: check eligibility for the $300 trial (an account that has ever paid for Firebase/GCP is ineligible) and set a budget from day one. Anthropic: check the credit balance and expiry in the Claude Console (Settings → Billing), set a monthly spend limit, and note that Google credits never pay for Claude API usage. A Claude.ai subscription does not include API credit.
6. **ADR.** `docs/decisions/NNNN-rebuild-on-gcp-cloud-run.md`: Cloud Run over GKE Autopilot/VM (section 2.1), Identity Platform, Claude API direct (no Bedrock/Vertex for LLM), Vertex for embeddings only, monorepo, Terraform.
7. **MVP scope.** Recommended first go-live: sign-up/in, onboarding, GitHub connect + ingestion, resume import, job strategist (resume tailoring + coach), billing. Second wave: portfolio, public-api, article pipeline, chatbot, ontology, finops page.

**Exit:** domains safe, no live billing, secrets list complete, ADR merged.

### Phase 1 — Monorepo consolidation (week 1–2, no cloud yet)

- Import repos with history into the layout above, dropping dead apps at import.
- Wire up workspaces: rename `@bedrock/shared` → `@tucaken/ai-shared`, merge root `resolutions`, make `db/` a workspace (it uses npm today), and rewrite job Dockerfiles for the new paths (`yarn workspaces focus`). Fix the `tsc -b … || true`-style tolerated build errors.
- CI: path-filtered workflows per workspace (lint/typecheck/test/build only, no deploy yet).
- `deploy/local/compose.yml`: Postgres 18 + pgvector, fake-gcs-server and the Firebase Auth emulator, so Phase 2 can be tested end to end locally.
- Squash migrations to a baseline (section 4).

**Exit:** `yarn install` once at root; every workspace builds and tests green in CI; the local stack boots and `db-migrate` applies the baseline.

### Phase 2 — Remove AWS from the code (weeks 2–4)

Work through the code a seam at a time, tested against the local stack and emulators:

1. `LlmClient` on the Claude API (`@anthropic-ai/sdk`) → port `runAgent`, the 8 direct sites, the InvokeModel sites and the model registry; tests against recorded responses so CI spends no tokens.
2. `Embedder` → Vertex `gemini-embedding-001` @1024.
3. `ObjectStore` → GCS; browser direct upload.
4. Auth: Identity Platform sign-in, session cookie, `jose` verifier, admin ops; M2M via ID tokens.
5. `JOB_BACKEND=cloudrun` + `run-reconciler` + DB concurrency gate + self-minted GitHub tokens.
6. Cloud KMS envelope; pino → Cloud Logging format; OTel → Cloud Trace.
7. Delete leftovers: DynamoDB/SFN/Lambda deps, EMF/X-Ray, `@kubernetes/client-node` (if k8s mode is dropped), CSP entries for `*.amazonaws.com` / `*.amazoncognito.com`.

**Exit:** `rg "@aws-sdk|amazonaws|cognito|bedrock" -g '!docs'` returns nothing (or only intentional historical names); the golden path passes locally.

### Phase 3 — Terraform foundation (weeks 3–4, in parallel with Phase 2)

- `bootstrap/` (local state, run once): project `tucaken-prod` (separate from `tucaken-sites` and the studios project), APIs, `tucaken-prod-tfstate` bucket, WIF pool pinned to the tucaken-app repo ID + owner ID, `github-deployer` / `github-terraform` service accounts, budget alerts.
- `envs/prod` modules: `artifact_registry`, `cloud_sql` (PG 18, pgvector flag, backups + PITR, deletion protection), `storage_bucket`, `kms`, `secret` (definitions only; values added out-of-band), `cloud_run_service` ×4, `cloud_run_job` ×N, `scheduler`, `identity_platform` (providers, authorised domains), `dns` (3 zones + records), `monitoring` (uptime checks, alert policies, log metrics), plus a runtime service account per workload with least-privilege IAM (Vertex user for embeddings only, `secretAccessor` on the Anthropic key only for workloads that call Claude, its buckets only, `cloudsql.client`, `run.invoker` on admin-api only from web).
- Name the environment **`prod`** deliberately. The AWS estate ran production in an account called "development", and that confusion should end here.

**Exit:** `terraform plan` clean in CI; apply from the `production` environment only; nothing public yet.

### Phase 4 — MVP go-live on tucaken.io (weeks 5–6)

1. CI deploy flow (from portfolio-app): build → push to Artifact Registry → `db-migrate` job → `gcloud run deploy --no-traffic --tag` → smoke test the tagged URL → promote → clear tags. Jobs: `gcloud run jobs update --image`.
2. Seed: tier config, owner/admin user, ontology (run the import job once).
3. Point DNS at Cloud Run domain mappings; set the Identity Platform authorised domains, Stripe webhook (new secret), and GitHub App webhook URL + permissions.
4. Run the golden path in production with a real account; then switch Stripe to live mode.

**Exit:** a new user can sign up, connect GitHub, ingest a repo, import a resume, run the strategist and pay. Uptime checks green for 7 days.

### Phase 5 — Second wave (weeks 6–7)

public-api (+ chatbot route on the Claude API, subscriptions on Postgres + email provider), portfolio site on `nelsonlamounier.com` with on-demand revalidation via `PORTFOLIO_REVALIDATE_URL`, article pipeline, case study and clustering jobs, rag-eval schedule, finops page on BigQuery billing export.

### Phase 6 — Hardening and deferred features (ongoing)

- Alerting parity: port the SLO intent (admin-api 99.9% / 500 ms, web 99.5% / 1 s) to Cloud Monitoring SLOs; job-failure alert from the reconciler's log metric.
- Restore-test a Cloud SQL backup.
- Move ontology and enrichment onto Claude Message Batches if not done in Phase 2; add rerank, Document AI OCR, Faro RUM (Grafana Cloud free tier) and Cloud Profiler when needed.
- Add a `dev` environment (`envs/dev`, scale-to-zero, smallest SQL tier) once there are users to protect.
- Global LB + Cloud Armor only when abuse or traffic justifies it. Port the old WAF intent then: rate-limit 2000/5 min per IP, and an IP allow-list for admin paths.
- Rewrite the root README (the case-study generator reads its first ~1,400 characters) and the runbooks for the GCP estate; archive the AWS-era docs.

---

## 6. Risks and how to handle them

| Risk | Mitigation |
|---|---|
| **Cloud SQL connection exhaustion** (no PgBouncer; ingestion alone creates ~12 pools; `db-f1-micro` allows few connections) | Single pool factory in `ai-shared`; pool `max` 2–3 for jobs, 5 for services; cap Cloud Run `max-instances`; pick the SQL tier from Σ(max instances × pool max) + headroom; check managed connection pooling availability on the chosen edition |
| Claude API rate limits (new account starts on a low usage tier) | Check the organisation's tier and limits in the Claude Console before launch; buy credit early to move up tiers; the SDK retries 429s (default 2 retries), and the dispatch gate caps concurrent strategist runs |
| Claude API spend runs away (retry loops, large contexts) | Console monthly spend limit; per-run token budget in the cost ledger; alert from a log-based metric on cost per run |
| Data residency (EU users, data sent outside GCP) | Use the `inference_geo` request parameter if inference must stay in a region; record Anthropic as a sub-processor in the privacy policy |
| Cloud Run Job overrides are narrower than k8s Jobs (no per-run resources or labels) | One Job per resource profile; correlate by stored `execution_name`, not labels |
| ISR cache is per instance on Cloud Run (portfolio) | Acceptable at this traffic; on-demand revalidation hits one instance, so keep `revalidate=3600` as the backstop, or set `max-instances=1` for the portfolio |
| Fail-open assumption for Redis is wrong somewhere | Grep every `ioredis` caller in Phase 2; any that throws gets a no-op cache |
| Secrets in env are fixed per revision (no Reloader) | Rotation = new revision via CI; document it in a runbook |
| Free-tier expectations | Budget alerts at 50/90/100% from bootstrap; Cloud SQL and Claude API tokens are the real costs |

---

## 7. Expected monthly cost (low traffic, verify in the pricing calculator)

| Item | Estimate |
|---|---|
| Cloud Run services + jobs | ~$0–5 (free tier: 2M requests, 180k vCPU-s, 360k GiB-s) |
| Cloud SQL PG 18 (smallest tier that fits the connection budget) | ~$10–50 depending on tier |
| Cloud Storage, Artifact Registry, Secret Manager, KMS, Scheduler, Cloud DNS (3 zones) | ~$3–6 |
| Logging / Trace / Monitoring | ~$0 within free allotments |
| **Infrastructure total** | **~$15–60/month** |
| Claude API (billed by Anthropic) | Per token, the main variable cost. Sonnet 5.5 $2/$10, Haiku 5.5 $0.10/$0.50, Opus 5.5 $4/$20 per 1M input/output tokens; cache reads ~10% of input price; Message Batches 50% off |
| Vertex embeddings | Small; per token on `gemini-embedding-001` |

GKE Autopilot instead of Cloud Run would put infrastructure at roughly $150–220/month (section 2.1).

For comparison, the AWS estate cost about $200–450/month on EKS and about $50–80/month in its final Compose-host form.

---

## 8. Decisions needed from the owner

1. MVP scope as proposed in Phase 0, step 7?
2. Domain registrar: keep in AWS (management account still alive?) or transfer?
3. Keep the portfolio (`nelsonlamounier.com`) in this monorepo, as proposed, or leave frontend-portfolio standalone?
4. Email provider for portfolio subscriptions (Resend / Postmark / SendGrid)?
5. Single `prod` environment at first, with `dev` added later (recommended), or both from day one?
