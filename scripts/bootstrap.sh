#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
project_name=""
stack="custom"
owner=""
default_branch="main"

usage() {
  cat <<'EOF'
Usage:
  ./scripts/bootstrap.sh --name "Project Name" [options]

Options:
  --stack <node-pnpm|python-uv|go|rust|swift|custom>
  --owner <github-login>
  --default-branch <branch>
  --help
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --name)
      project_name="${2:-}"
      shift 2
      ;;
    --stack)
      stack="${2:-}"
      shift 2
      ;;
    --owner)
      owner="${2:-}"
      shift 2
      ;;
    --default-branch)
      default_branch="${2:-}"
      shift 2
      ;;
    --help|-h)
      usage
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      usage >&2
      exit 2
      ;;
  esac
done

if [[ -z "$project_name" ]]; then
  echo "--name is required." >&2
  exit 2
fi

if [[ ! "$default_branch" =~ ^[A-Za-z0-9._/-]+$ ]]; then
  echo "Invalid default branch: $default_branch" >&2
  exit 2
fi

adapter="$repo_root/scripts/project/adapters/$stack.sh"
if [[ ! -f "$adapter" ]]; then
  echo "Unknown stack adapter: $stack" >&2
  exit 2
fi

if [[ ! -f "$repo_root/.starter-template" ]]; then
  echo "This repository has already been bootstrapped." >&2
  exit 1
fi

command -v python3 >/dev/null 2>&1 || {
  echo "python3 is required for one-time placeholder replacement." >&2
  exit 1
}

cp "$adapter" "$repo_root/scripts/project/check.sh"
chmod +x "$repo_root/scripts/project/check.sh"

PROJECT_NAME="$project_name" \
DEFAULT_BRANCH="$default_branch" \
OWNER="$owner" \
REPO_ROOT="$repo_root" \
python3 - <<'PY'
import os
from pathlib import Path

root = Path(os.environ["REPO_ROOT"])
project_name = os.environ["PROJECT_NAME"]
default_branch = os.environ["DEFAULT_BRANCH"]
owner = os.environ["OWNER"]

replacements = {
    root / "docs/project/brief.md": {
        "{{PROJECT_NAME}}": project_name,
    },
    root / ".project": {
        "default_branch=main": f"default_branch={default_branch}",
    },
    root / ".github/workflows/ci.yml": {
        "branches: [main]": f"branches: [{default_branch}]",
    },
}

if owner:
    replacements[root / ".github/CODEOWNERS.example"] = {
        "@YOUR_GITHUB_LOGIN": f"@{owner}",
    }

for path, values in replacements.items():
    content = path.read_text(encoding="utf-8")
    updated = content
    for source, target in values.items():
        updated = updated.replace(source, target)
    if updated != content:
        path.write_text(updated, encoding="utf-8")
PY

if [[ -n "$owner" ]]; then
  cp "$repo_root/.github/CODEOWNERS.example" "$repo_root/.github/CODEOWNERS"
fi

rm "$repo_root/.starter-template"
"$repo_root/scripts/git/install-hooks.sh"

cat <<EOF
Bootstrapped "$project_name" with the "$stack" check adapter.

Next:
  1. Edit docs/project/*.md.
  2. Edit scripts/project/check.sh.
  3. Add the exact toolchain setup to .github/workflows/ci.yml.
  4. Run ./scripts/ci/check.sh.
EOF
