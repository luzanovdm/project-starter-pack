# Dependency governance

The default is to use the language standard library and dependencies already in
the project. A new package is allowed when it removes more risk or maintenance
than it adds.

## Required record

Every new runtime dependency must document:

- the problem it solves
- why existing code or platform APIs are insufficient
- the maintainer responsible for updates and removal
- license and redistribution terms
- security and privacy impact
- version pinning and lockfile behavior
- exit plan if the package is abandoned

## Review rules

- Pin direct dependencies according to the ecosystem's reproducible-build
  practice.
- Commit lockfiles for applications.
- Do not merge dependencies with unresolved critical advisories.
- Prefer packages with active maintenance, clear ownership, and a narrow API.
- Avoid two packages that solve the same problem.
- Remove unused dependencies in the same change that removes their last use.
