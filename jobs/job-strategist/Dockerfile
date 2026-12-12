# syntax=docker/dockerfile:1
# Job strategist worker (Cloud Run Job). One image, two entrypoints:
# dist/run-pipeline.js (default) and dist/run-coach.js (set by the Job's command).
# Build from the monorepo root:  docker build -f jobs/job-strategist/Dockerfile .

# ── Stage 0: workspace manifests only ───────────────────────────────────────
# Yarn needs every workspace's package.json (plus yarn.lock and the vendored
# motion-plus tarball) to resolve the lockfile. Copying only those into /out
# keeps the install layer below cached until a manifest actually changes.
FROM node:22-alpine AS manifests
WORKDIR /src
COPY . .
RUN mkdir /out \
 && find . -name node_modules -prune -o -name package.json -print | tar -cf - -T - | tar -xf - -C /out \
 && cp yarn.lock .yarnrc.yml /out/ \
 && cp -R vendor /out/vendor

# ── Stage 1: build ──────────────────────────────────────────────────────────
FROM node:22-alpine AS builder
WORKDIR /app
RUN corepack enable && corepack prepare yarn@4.12.0 --activate
COPY --from=manifests /out/ ./
RUN yarn workspaces focus @tucaken/platform @tucaken/db @tucaken/ai @tucaken/ai-shared @tucaken/job-strategist
COPY tsconfig.workers.json ./
COPY packages/platform ./packages/platform
COPY db ./db
COPY packages/ai ./packages/ai
COPY packages/ai-shared ./packages/ai-shared
COPY jobs/job-strategist ./jobs/job-strategist
# Project references build platform and ai-shared first; fail the image if the entrypoint
# was not emitted.
RUN node_modules/.bin/tsc -b jobs/job-strategist && test -f jobs/job-strategist/dist/run-pipeline.js
# Prompt content is markdown data: tsc does not emit it, so copy it into dist
# (mirrors the package build script) and fail the build if any prompt is missing.
RUN test -f jobs/job-strategist/dist/run-coach.js \
 && cp -R jobs/job-strategist/src/prompts/content jobs/job-strategist/dist/prompts/ \
 && for f in strategist/analysis-agent strategist/experience-agent strategist/projects-agent \
             strategist/skills-agent strategist/cover-letter-agent strategist/summary jd-extractor-persona; do \
      test -f "jobs/job-strategist/dist/prompts/content/$f.md" || { echo "missing prompt $f"; exit 1; }; \
    done
RUN yarn workspaces focus @tucaken/platform @tucaken/db @tucaken/ai @tucaken/ai-shared @tucaken/job-strategist --production

# ── Stage 2: runtime ────────────────────────────────────────────────────────
FROM node:22-alpine AS runtime
RUN addgroup -S appgroup && adduser -S appuser -G appgroup -u 1001
WORKDIR /app
COPY --from=builder --chown=appuser:appgroup /app/node_modules ./node_modules
COPY --from=builder --chown=appuser:appgroup /app/packages/platform/package.json ./packages/platform/
COPY --from=builder --chown=appuser:appgroup /app/packages/platform/dist ./packages/platform/dist
COPY --from=builder --chown=appuser:appgroup /app/db/package.json ./db/
COPY --from=builder --chown=appuser:appgroup /app/db/dist ./db/dist
COPY --from=builder --chown=appuser:appgroup /app/packages/ai/package.json ./packages/ai/
COPY --from=builder --chown=appuser:appgroup /app/packages/ai/dist ./packages/ai/dist
COPY --from=builder --chown=appuser:appgroup /app/packages/ai-shared/package.json ./packages/ai-shared/
COPY --from=builder --chown=appuser:appgroup /app/packages/ai-shared/dist ./packages/ai-shared/dist
COPY --from=builder --chown=appuser:appgroup /app/jobs/job-strategist/package.json ./jobs/job-strategist/
COPY --from=builder --chown=appuser:appgroup /app/jobs/job-strategist/dist ./jobs/job-strategist/dist
USER appuser
WORKDIR /app/jobs/job-strategist
CMD ["node", "dist/run-pipeline.js"]
