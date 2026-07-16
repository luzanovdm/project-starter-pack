#!/usr/bin/env bash
set -euo pipefail

command -v corepack >/dev/null 2>&1
test -f pnpm-lock.yaml

corepack pnpm install --frozen-lockfile

for script in lint typecheck test build; do
  corepack pnpm run "$script"
done
