#!/usr/bin/env bash
set -euo pipefail

command -v go >/dev/null 2>&1
test -f go.mod

unformatted="$(gofmt -l .)"
if [[ -n "$unformatted" ]]; then
  echo "Files need gofmt:" >&2
  echo "$unformatted" >&2
  exit 1
fi

go vet ./...
go test ./...
