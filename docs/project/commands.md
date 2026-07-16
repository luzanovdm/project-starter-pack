# Commands

CI and local development must use the same commands.

| Purpose | Command |
| --- | --- |
| Install | TBD |
| Format | TBD |
| Lint | TBD |
| Typecheck | TBD |
| Unit tests | TBD |
| Integration tests | TBD |
| Build | TBD |
| Full check | `./scripts/ci/check.sh` |

## Rules

- Pin the toolchain.
- Avoid watch mode in CI.
- Keep commands non-interactive.
- Make failures return a non-zero exit code.
- Do not hide missing tests behind a successful placeholder command.
