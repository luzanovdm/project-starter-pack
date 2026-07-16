#!/usr/bin/env bash
set -euo pipefail

repo_root="$(git rev-parse --show-toplevel)"
tools_bin="$repo_root/.tools/bin"
export PATH="$tools_bin:$PATH"

cd "$repo_root"

python3 scripts/ci/check-repository.py
python3 scripts/ci/check-action-pins.py
python3 scripts/ci/check-doc-links.py

shell_files="$(git ls-files '*.sh' '.githooks/*')"
if command -v shellcheck >/dev/null 2>&1; then
  if [[ -n "$shell_files" ]]; then
    # shellcheck disable=SC2086
    shellcheck $shell_files
  fi
else
  echo "SKIP: shellcheck is not installed."
fi

if command -v actionlint >/dev/null 2>&1; then
  actionlint
else
  echo "SKIP: actionlint is not installed."
fi

if command -v gitleaks >/dev/null 2>&1; then
  gitleaks git --redact --no-banner "$repo_root"
else
  echo "SKIP: gitleaks is not installed."
fi

git diff --check

if [[ -f "$repo_root/.starter-template" ]]; then
  echo "SKIP: project checks are disabled in template mode."
else
  "$repo_root/scripts/project/check.sh"
fi

echo "All configured checks passed."
