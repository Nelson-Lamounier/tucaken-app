# syntax=docker/dockerfile:1
# GitHub ingestion worker (Cloud Run Job).
# Build from the monorepo root:  docker build -f jobs/ingestion/Dockerfile .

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
RUN yarn workspaces focus @tucaken/platform @tucaken/db @tucaken/ai @tucaken/ai-shared @tucaken/ingestion
COPY tsconfig.workers.json ./
COPY packages/platform ./packages/platform
COPY db ./db
COPY packages/ai ./packages/ai
COPY packages/ai-shared ./packages/ai-shared
COPY jobs/ingestion ./jobs/ingestion
# Project references build platform and ai-shared first; fail the image if the entrypoint
# was not emitted.
RUN node_modules/.bin/tsc -b jobs/ingestion && test -f jobs/ingestion/dist/run-ingestion.js
RUN yarn workspaces focus @tucaken/platform @tucaken/db @tucaken/ai @tucaken/ai-shared @tucaken/ingestion --production

# syft generates the SBOM the ingestion pipeline reads (SYFT_BIN).
FROM anchore/syft:v1.44.0 AS syft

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
COPY --from=builder --chown=appuser:appgroup /app/jobs/ingestion/package.json ./jobs/ingestion/
COPY --from=builder --chown=appuser:appgroup /app/jobs/ingestion/dist ./jobs/ingestion/dist
COPY --from=syft --chmod=0555 /syft /usr/local/bin/syft
ENV SYFT_BIN=/usr/local/bin/syft
USER appuser
WORKDIR /app/jobs/ingestion
CMD ["node", "dist/run-ingestion.js"]
