#!/usr/bin/env bash
set -euo pipefail

version="${ACTIONLINT_VERSION:-1.7.12}"
repo_root="$(git rev-parse --show-toplevel)"
install_dir="$repo_root/.tools/bin"
temp_dir="$(mktemp -d)"
trap 'rm -rf "$temp_dir"' EXIT

case "$(uname -s)" in
  Darwin) os="darwin" ;;
  Linux) os="linux" ;;
  *)
    echo "Unsupported operating system: $(uname -s)" >&2
    exit 1
    ;;
esac

case "$(uname -m)" in
  x86_64|amd64) arch="amd64" ;;
  arm64|aarch64) arch="arm64" ;;
  *)
    echo "Unsupported architecture: $(uname -m)" >&2
    exit 1
    ;;
esac

archive="actionlint_${version}_${os}_${arch}.tar.gz"
base_url="https://github.com/rhysd/actionlint/releases/download/v${version}"

mkdir -p "$install_dir"
curl -fsSL "$base_url/$archive" -o "$temp_dir/$archive"
curl -fsSL "$base_url/actionlint_${version}_checksums.txt" \
  -o "$temp_dir/checksums.txt"

(
  cd "$temp_dir"
  if command -v sha256sum >/dev/null 2>&1; then
    grep "  $archive\$" checksums.txt | sha256sum -c -
  else
    expected="$(grep "  $archive\$" checksums.txt | awk '{ print $1 }')"
    actual="$(shasum -a 256 "$archive" | awk '{ print $1 }')"
    [[ "$actual" == "$expected" ]]
  fi
)

tar -xzf "$temp_dir/$archive" -C "$temp_dir" actionlint
install -m 0755 "$temp_dir/actionlint" "$install_dir/actionlint"
"$install_dir/actionlint" -version
