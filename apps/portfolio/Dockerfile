# Dockerfile for the portfolio site (Next.js standalone, apps/portfolio)
# Build from the monorepo root:  docker build -f apps/portfolio/Dockerfile .
# Multi-stage build on node:22-slim (Cloud Run; the Amazon Linux 2023
# base existed only for parity with the retired EKS nodes).

# ── Stage 1: Base ──────────────────────────────────────────────────
FROM node:22-slim AS base
RUN corepack enable && corepack prepare yarn@4.12.0 --activate

# ── Stage 2: Install dependencies ─────────────────────────────────
FROM base AS deps
WORKDIR /app

COPY package.json yarn.lock .yarnrc.yml ./
# Vendored motion-plus tarball (root file: dep) — Yarn resolves the whole
# lockfile during focus install, so the tarball must exist even here.
COPY vendor/ ./vendor/
COPY apps/portfolio/package.json ./apps/portfolio/package.json

# Monorepo: install only the portfolio workspace's dependencies.
RUN yarn workspaces focus @tucaken/portfolio \
 && mkdir -p apps/portfolio/node_modules

# ── Stage 3: Build the Next.js application ────────────────────────
FROM base AS builder
WORKDIR /app

# Copy dependencies from deps stage
COPY --from=deps /app/node_modules ./node_modules
COPY --from=deps /app/apps/portfolio/node_modules ./apps/portfolio/node_modules
COPY package.json yarn.lock .yarnrc.yml ./
COPY apps/portfolio ./apps/portfolio

# Select application to build (default to site)
ARG APP_NAME=portfolio
ENV APP_NAME=$APP_NAME

# Inject API URL at build time (Next.js inlines NEXT_PUBLIC_* during build)
ARG NEXT_PUBLIC_API_URL
ENV NEXT_PUBLIC_API_URL=$NEXT_PUBLIC_API_URL

# Set build-time environment variables
ARG NODE_ENV=production
ARG NEXT_TELEMETRY_DISABLED=1
ENV NODE_ENV=$NODE_ENV
ENV NEXT_TELEMETRY_DISABLED=$NEXT_TELEMETRY_DISABLED

# Skip linting and type checking during Docker build
# These checks are performed in CI pipeline
ENV ESLINT_NO_DEV_ERRORS=true

# Use file-based articles during build (API not accessible during Docker build)
# Runtime will use API when NEXT_PUBLIC_API_URL is configured
ENV USE_FILE_FALLBACK=true

# Build Next.js application. Next 16 removed the --no-lint flag (next build
# no longer runs ESLint at all); lint/typecheck are validated in CI.
RUN yarn workspace @tucaken/portfolio build

# ── Stage 4: Production runner ─────────────────────────────────────
FROM node:22-slim AS runner
WORKDIR /app

ARG APP_NAME=portfolio
ENV APP_NAME=$APP_NAME

ENV NODE_ENV=production
ENV NEXT_TELEMETRY_DISABLED=1

# Create non-root user for security
RUN groupadd --system --gid 1001 nodejs && \
  useradd --system --uid 1001 --gid nodejs nextjs

# Set specific application directory as working directory
# Since next output is relative to workspace root inside the standalone folder
WORKDIR /app

# Copy the standalone build output
COPY --from=builder --chown=nextjs:nodejs /app/apps/${APP_NAME}/public ./apps/${APP_NAME}/public
COPY --from=builder --chown=nextjs:nodejs /app/apps/${APP_NAME}/.next/standalone ./
COPY --from=builder --chown=nextjs:nodejs /app/apps/${APP_NAME}/.next/static ./apps/${APP_NAME}/.next/static

# Switch to non-root user
USER nextjs

# Expose port
EXPOSE 3000
ENV PORT=3000
ENV HOSTNAME="0.0.0.0"

# OpenTelemetry configuration (disabled by default, enabled in K8s via pod spec)
ENV OTEL_SDK_DISABLED=true
ENV OTEL_SERVICE_NAME=nextjs-${APP_NAME}
ENV OTEL_EXPORTER_OTLP_ENDPOINT=http://localhost:4317

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD node -e "const port = process.env.PORT || 3000; require('http').get('http://localhost:' + port + '/api/health', (r) => {process.exit(r.statusCode === 200 ? 0 : 1)})" || exit 1

# Start the application (exec form for proper OS signal handling)
CMD ["sh", "-c", "exec node apps/${APP_NAME}/server.js"]