#!/usr/bin/env bash
set -euo pipefail

blocked=""

while IFS= read -r -d '' path; do
  case "$path" in
    .env|*/.env|.env.*|*/.env.*)
      case "$path" in
        *.example)
          ;;
        *)
          blocked="${blocked}${path}"$'\n'
          ;;
      esac
      ;;
    *.key|*.p12|*.pfx|*.mobileprovision|*.DS_Store)
      blocked="${blocked}${path}"$'\n'
      ;;
  esac

  if git cat-file -e ":$path" 2>/dev/null; then
    if git show ":$path" 2>/dev/null \
      | grep -Eq -- '-----BEGIN ([A-Z0-9 ]+ )?PRIVATE KEY-----'; then
      blocked="${blocked}${path} (private key content)"$'\n'
    fi
  fi
done < <(git diff --cached --name-only --diff-filter=ACMR -z)

if [[ -n "$blocked" ]]; then
  echo "Refusing to commit sensitive or local-only files:" >&2
  printf '%s' "$blocked" >&2
  exit 1
fi

git diff --cached --check
