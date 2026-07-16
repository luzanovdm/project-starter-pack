#!/usr/bin/env bash
set -euo pipefail

command -v uv >/dev/null 2>&1
test -f uv.lock

uv sync --frozen
uv run ruff check .
uv run mypy .
uv run pytest
