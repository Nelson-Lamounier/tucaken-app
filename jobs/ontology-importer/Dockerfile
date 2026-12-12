# syntax=docker/dockerfile:1
# Ontology importer worker (Cloud Run Job).
# Build from the monorepo root:  docker build -f jobs/ontology-importer/Dockerfile .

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
RUN yarn workspaces focus @tucaken/platform @tucaken/db @tucaken/ai @tucaken/ai-shared @tucaken/ontology-importer
COPY tsconfig.workers.json ./
COPY packages/platform ./packages/platform
COPY db ./db
COPY packages/ai ./packages/ai
COPY packages/ai-shared ./packages/ai-shared
COPY jobs/ontology-importer ./jobs/ontology-importer
# Project references build platform and ai-shared first; fail the image if the entrypoint
# was not emitted.
RUN node_modules/.bin/tsc -b jobs/ontology-importer && test -f jobs/ontology-importer/dist/run-import.js
RUN yarn workspaces focus @tucaken/platform @tucaken/db @tucaken/ai @tucaken/ai-shared @tucaken/ontology-importer --production

# botocore service models: source data for the AWS SDK call-pattern ontology.
FROM alpine/git AS botocore
RUN git clone --depth 1 --branch 1.43.14 https://github.com/boto/botocore /botocore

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
COPY --from=builder --chown=appuser:appgroup /app/jobs/ontology-importer/package.json ./jobs/ontology-importer/
COPY --from=builder --chown=appuser:appgroup /app/jobs/ontology-importer/dist ./jobs/ontology-importer/dist
COPY --from=builder --chown=appuser:appgroup /app/jobs/ontology-importer/data ./jobs/ontology-importer/data
COPY --from=botocore --chown=appuser:appgroup /botocore/botocore/data /opt/botocore/botocore/data
ENV BOTOCORE_DATA_DIR=/opt/botocore/botocore/data
USER appuser
WORKDIR /app/jobs/ontology-importer
CMD ["node", "dist/run-import.js"]
