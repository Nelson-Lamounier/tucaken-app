#!/usr/bin/env bash
# Package-boundary gate for the platform / db / ai split
# (docs/superpowers/specs/2026-12-10-ai-db-layer-restructure-design.md).
#
# Uses eslint.boundaries.config.mjs (boundary rules only), so carried-over
# lint debt in the moved sources neither blocks nor masks this gate.
#
#   1. The real sources of the three packages must respect the boundaries.
#   2. Every lint-fixtures/forbidden-*.ts must be rejected BY THE BOUNDARY
#      RULE (not by a parse error), proving each
#      no-restricted-imports rule actually fires (a typo in a glob would
#      otherwise silently disable a boundary).
#   3. Every lint-fixtures/allowed-*.ts must PASS.
set -uo pipefail
cd "$(dirname "$0")/.."

ESLINT=(yarn eslint -c eslint.boundaries.config.mjs --max-warnings=0)
status=0

if ! "${ESLINT[@]}" packages/platform/src packages/ai/src db/src jobs/resume-import-processor/src jobs/ontology-importer/src; then
  echo "boundaries: package sources cross a package boundary" >&2
  status=1
fi

for fixture in packages/*/lint-fixtures/forbidden-*.ts db/lint-fixtures/forbidden-*.ts jobs/*/lint-fixtures/forbidden-*.ts; do
  # Capture first: grep -q exits early, and under pipefail the SIGPIPE'd
  # eslint would turn a match into a failure.
  out=$("${ESLINT[@]}" --no-ignore "$fixture" 2>&1)
  if ! grep -qE 'no-restricted-(imports|syntax)' <<<"$out"; then
    echo "boundaries: $fixture was not rejected by a boundary rule" >&2
    status=1
  fi
done

for fixture in packages/*/lint-fixtures/allowed-*.ts db/lint-fixtures/allowed-*.ts jobs/*/lint-fixtures/allowed-*.ts; do
  [ -e "$fixture" ] || continue
  if ! "${ESLINT[@]}" --no-ignore "$fixture"; then
    echo "boundaries: $fixture must lint clean" >&2
    status=1
  fi
done

[ "$status" -eq 0 ] && echo "boundaries: OK"
exit "$status"
