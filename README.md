# Project Starter Pack

A repository skeleton for serious side projects and small teams. It keeps the
useful parts of a mature codebase: agent instructions, engineering docs, CI
contracts, git hooks, dependency policy, and incident templates. It does not
choose a framework for you.

## What is included

- `AGENTS.md` as the canonical instruction file for coding agents
- focused roles for product, architecture, development, review, design, and ops
- templates for tasks, specs, ADRs, RFCs, runbooks, reviews, and post-mortems
- a stack-neutral `scripts/project/check.sh` contract
- CI checks for repository hygiene, workflow syntax, action pinning, links,
  shell scripts, and leaked secrets
- local hooks that block real environment files and direct pushes to the default
  branch
- pull request and issue templates with conventional title labels
- dependency and release policies that can be adapted without rewriting the
  repository

## Start a project

Create a repository from this template:

```bash
gh repo create my-project \
  --template luzanovdm/project-starter-pack \
  --private \
  --clone

cd my-project
./scripts/bootstrap.sh --name "My Project" --stack custom
```

Available check adapters:

- `node-pnpm`
- `python-uv`
- `go`
- `rust`
- `swift`
- `custom`

The bootstrap script copies the selected adapter to
`scripts/project/check.sh`, replaces project placeholders, installs local git
hooks, and leaves the adapter ready for project-specific edits.

## First edits

1. Fill in `docs/project/brief.md`.
2. Record the real toolchain and versions in `docs/project/stack.md`.
3. Replace example commands in `docs/project/commands.md`.
4. Edit `scripts/project/check.sh` until it matches CI exactly.
5. Add stack setup steps to `.github/workflows/ci.yml`.
6. Apply the repository settings in `docs/github-setup.md`.

## Repository contract

Local development and CI use the same entry point:

```bash
./scripts/ci/check.sh
```

Repository checks always run. Project checks run through
`scripts/project/check.sh` after the starter marker has been removed.

Keep framework-specific rules close to the code they govern. Add nested
`AGENTS.md` files for apps, packages, infrastructure, mobile clients, or design
work. The root file should stay short enough to read before every task.

## What this repository does not do

It does not hide missing decisions behind green no-op checks. It does not ship a
generic deployment pipeline, database policy, or architecture that pretends to
fit every project. Those choices belong in `docs/project/` and in the project
check adapter.

## License

MIT
