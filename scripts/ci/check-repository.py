#!/usr/bin/env python3
from __future__ import annotations

import os
import subprocess
import sys
from pathlib import Path


ROOT = Path(
    subprocess.check_output(
        ["git", "rev-parse", "--show-toplevel"],
        text=True,
    ).strip()
)

REQUIRED_FILES = (
    "AGENTS.md",
    "CONTRIBUTING.md",
    "DEPENDENCY_GOVERNANCE.md",
    "SECURITY.md",
    "docs/project/brief.md",
    "docs/project/stack.md",
    "docs/project/architecture.md",
    "docs/project/commands.md",
    "scripts/ci/check.sh",
)

SENSITIVE_SUFFIXES = (
    ".key",
    ".p12",
    ".pfx",
    ".mobileprovision",
)


def tracked_files() -> list[Path]:
    output = subprocess.check_output(
        ["git", "ls-files", "-z"],
        cwd=ROOT,
    )
    return [
        ROOT / value.decode("utf-8")
        for value in output.split(b"\0")
        if value
    ]


def is_real_env(path: Path) -> bool:
    name = path.name
    if name == ".env":
        return True
    return name.startswith(".env.") and not name.endswith(".example")


def main() -> int:
    errors: list[str] = []
    files = tracked_files()

    for relative in REQUIRED_FILES:
        if not (ROOT / relative).is_file():
            errors.append(f"missing required file: {relative}")

    for path in files:
        relative = path.relative_to(ROOT)
        if path.name in {".DS_Store", "Thumbs.db"}:
            errors.append(f"local OS file is tracked: {relative}")
        if is_real_env(path):
            errors.append(f"real environment file is tracked: {relative}")
        if path.suffix.lower() in SENSITIVE_SUFFIXES:
            errors.append(f"sensitive key or certificate file is tracked: {relative}")

    template_mode = (ROOT / ".starter-template").is_file()
    if not template_mode:
        project_check = ROOT / "scripts/project/check.sh"
        if not project_check.is_file():
            errors.append("scripts/project/check.sh is required after bootstrap")
        elif not os.access(project_check, os.X_OK):
            errors.append("scripts/project/check.sh must be executable")

        project_brief = ROOT / "docs/project/brief.md"
        if "{{PROJECT_NAME}}" in project_brief.read_text(encoding="utf-8"):
            errors.append("unresolved project placeholder: docs/project/brief.md")

    if errors:
        print("Repository check failed:", file=sys.stderr)
        for error in errors:
            print(f"- {error}", file=sys.stderr)
        return 1

    print(f"Repository check passed for {len(files)} tracked files.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
