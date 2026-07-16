#!/usr/bin/env python3
from __future__ import annotations

import re
import subprocess
import sys
from pathlib import Path
from urllib.parse import unquote, urlsplit


ROOT = Path(
    subprocess.check_output(
        ["git", "rev-parse", "--show-toplevel"],
        text=True,
    ).strip()
)
MARKDOWN_LINK = re.compile(r"!?\[[^\]]*\]\(([^)]+)\)")
SCHEMES = {"http", "https", "mailto", "tel", "data"}


def markdown_files() -> list[Path]:
    output = subprocess.check_output(
        ["git", "ls-files", "-z", "*.md"],
        cwd=ROOT,
    )
    return [
        ROOT / value.decode("utf-8")
        for value in output.split(b"\0")
        if value
    ]


def main() -> int:
    errors: list[str] = []
    files = markdown_files()

    for path in files:
        content = path.read_text(encoding="utf-8")
        for match in MARKDOWN_LINK.finditer(content):
            raw_target = match.group(1).strip().strip("<>")
            if not raw_target or raw_target.startswith("#"):
                continue
            parsed = urlsplit(raw_target)
            if parsed.scheme in SCHEMES:
                continue
            target_path = unquote(parsed.path)
            if not target_path:
                continue
            resolved = (
                ROOT / target_path.lstrip("/")
                if target_path.startswith("/")
                else path.parent / target_path
            ).resolve()
            if not resolved.exists():
                line = content.count("\n", 0, match.start()) + 1
                errors.append(
                    f"{path.relative_to(ROOT)}:{line}: missing {raw_target}"
                )

    if errors:
        print("Documentation link check failed:", file=sys.stderr)
        for error in errors:
            print(f"- {error}", file=sys.stderr)
        return 1

    print(f"Documentation link check passed for {len(files)} files.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
