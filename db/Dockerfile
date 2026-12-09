# syntax=docker/dockerfile:1
# db-migrate: applies the base DDL and every numbered migration (Cloud Run Job,
# run by CI before each deploy).
# Build from the monorepo root:  docker build -f db/Dockerfile .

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
RUN yarn workspaces focus @tucaken/db
COPY db ./db
RUN yarn workspace @tucaken/db build && test -f db/dist/index.js
RUN yarn workspaces focus @tucaken/db --production

# ── Stage 2: runtime ────────────────────────────────────────────────────────
FROM node:22-alpine AS runtime
RUN addgroup -S appgroup && adduser -S appuser -G appgroup -u 1001
WORKDIR /app
COPY --from=builder --chown=appuser:appgroup /app/node_modules ./node_modules
COPY --from=builder --chown=appuser:appgroup /app/db/package.json ./db/
COPY --from=builder --chown=appuser:appgroup /app/db/dist ./db/dist
COPY --from=builder --chown=appuser:appgroup /app/db/migrations ./db/migrations
USER appuser
WORKDIR /app/db
CMD ["node", "dist/index.js"]
