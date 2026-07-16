# Agent instructions

This is the canonical instruction file for coding agents. Tool-specific files
must point here instead of copying the rules.

## Before work

Read:

1. `docs/project/brief.md`
2. `docs/project/stack.md`
3. `docs/project/architecture.md`
4. `docs/project/commands.md`
5. the nearest nested `AGENTS.md` for the files in scope

Choose at most two roles from `roles/` when the task benefits from a clear
perspective. Roles shape the work; they are not a reason to stop before delivery.

## Working rules

- Understand the owner path and existing pattern before editing.
- Keep one logical change per branch and pull request.
- Never push directly to the default branch.
- Preserve unrelated user changes in dirty worktrees.
- Do not add secrets, real credentials, customer data, production values, or
  private infrastructure details.
- Do not commit real `.env` files. Commit `.env.example` files with fake values.
- New dependencies need a documented reason, owner, license check, security
  review, and removal plan.
- Prefer shared mechanisms when the same rule has two or more consumers.
- Do not create a new abstraction until the current code proves the need.
- Treat migrations, auth, billing, destructive operations, and deployment
  changes as high risk. Include rollback and verification.
- Update the relevant docs when behavior, architecture, operations, or public
  contracts change.

## Delivery

For implementation work:

1. inspect the current state
2. write or confirm the task/spec when scope is not trivial
3. implement the smallest complete change
4. cover success, empty, error, and permission states where relevant
5. run `./scripts/ci/check.sh`
6. review the diff for secrets, unrelated changes, and generated artifacts
7. commit, push, open a pull request, and watch required checks when requested

For reviews:

- report findings first, ordered by severity
- include exact file and line evidence
- explain impact and a concrete fix direction
- do not edit files unless the user asked for remediation

## Documentation routing

- feature behavior: `docs/tasks/`
- architecture decision: `docs/adr/`
- operational procedure: `docs/runbooks/`
- project-wide facts: `docs/project/`
- reusable document shape: `docs/templates/`

If a rule only applies to one area, put it in that area's nested `AGENTS.md`.
