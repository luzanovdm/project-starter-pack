# GitHub setup

Repository files are copied from a template. Repository settings are not.

## Default branch

Create a ruleset for the default branch:

- require pull requests
- require approvals when the project has more than one maintainer
- dismiss stale approvals after new commits
- require conversation resolution
- require `repository and project checks`
- block force pushes and branch deletion

Do not require the dependency review job in a private repository unless GitHub
Advanced Security is available.

## Security

Enable:

- Dependabot alerts
- secret scanning
- push protection
- private vulnerability reporting

Keep workflow token permissions read-only by default. Grant write permissions to
individual jobs only when they need them.

## Merge policy

Choose one merge strategy and document it in `docs/project/conventions.md`.
Delete merged branches automatically.

## Template repository

If this repository is maintained as a reusable source, enable the Template
repository setting so GitHub shows the "Use this template" action.

References:

- [Managing rulesets](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets)
- [Secret scanning](https://docs.github.com/en/code-security/secret-scanning)
- [Private vulnerability reporting](https://docs.github.com/en/code-security/security-advisories/working-with-repository-security-advisories/configuring-private-vulnerability-reporting-for-a-repository)
