# Project checks

`scripts/project/check.sh` is the stack-specific CI contract. The starter does
not create it until `scripts/bootstrap.sh` runs.

Adapters are starting points, not universal truths. Edit the selected adapter to
match the actual manifest, toolchain, test layers, generated artifacts, and
build rules.

The script must:

- be non-interactive
- fail on the first invalid state
- use pinned project tools
- avoid watch mode
- run the same checks locally and in CI
