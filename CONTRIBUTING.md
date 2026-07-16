# Contributing

## Before opening a pull request

1. Create a feature branch from the current default branch.
2. Keep the change focused.
3. Add or update tests when behavior changes.
4. Update docs when contracts, operations, or architecture change.
5. Run:

   ```bash
   ./scripts/ci/check.sh
   ```

6. Review the staged diff for secrets and unrelated files.

## Pull requests

Use a conventional title:

```text
feat(scope): add import preview
fix(auth): reject expired session
docs: clarify release process
```

The pull request should explain the problem, the chosen change, validation,
risks, and rollback when relevant.

## Dependencies

Follow `DEPENDENCY_GOVERNANCE.md`. Dependency additions without an owner and
reason should not be merged.
