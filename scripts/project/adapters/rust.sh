#!/usr/bin/env bash
set -euo pipefail

command -v cargo >/dev/null 2>&1
test -f Cargo.lock

cargo fmt --check
cargo clippy --all-targets --all-features -- -D warnings
cargo test --all-features
