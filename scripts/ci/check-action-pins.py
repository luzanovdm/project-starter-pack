#!/usr/bin/env python3
from __future__ import annotations

import re
import subprocess
import sys
from pathlib import Path


ROOT = Path(
    subprocess.check_output(
        ["git", "rev-parse", "--show-toplevel"],
        text=True,
    ).strip()
)
ACTION_SHA = re.compile(r"^[0-9a-f]{40}$")
USES_LINE = re.compile(r"^\s*-?\s*uses:\s*([^\s#]+)(?:\s+#.*)?$")


def action_files() -> list[Path]:
    output = subprocess.check_output(
        [
            "git",
            "ls-files",
            "-z",
            ".github/actions/**/*.yml",
            ".github/actions/**/*.yaml",
            ".github/workflows/*.yml",
            ".github/workflows/*.yaml",
        ],
        cwd=ROOT,
    )
    return [
        ROOT / value.decode("utf-8")
        for value in output.split(b"\0")
        if value
    ]


def main() -> int:
    violations: list[str] = []
    files = action_files()

    for path in files:
        for line_number, line in enumerate(
            path.read_text(encoding="utf-8").splitlines(),
            start=1,
        ):
            match = USES_LINE.match(line)
            if not match:
                continue
            reference = match.group(1)
            if reference.startswith("./") or reference.startswith("docker://"):
                continue
            revision = reference.rsplit("@", maxsplit=1)[-1]
            if not ACTION_SHA.fullmatch(revision):
                relative = path.relative_to(ROOT)
                violations.append(f"{relative}:{line_number}: {reference}")

    if violations:
        print(
            "Remote GitHub Actions must use immutable 40-character SHAs:",
            file=sys.stderr,
        )
        for violation in violations:
            print(f"- {violation}", file=sys.stderr)
        return 1

    print(f"Action pin check passed for {len(files)} workflow files.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
