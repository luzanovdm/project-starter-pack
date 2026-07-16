#!/usr/bin/env bash
set -euo pipefail

command -v swift >/dev/null 2>&1
test -f Package.swift

swift build
swift test
