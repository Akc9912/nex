---
name: dependency-upgrades
description: Use when upgrading, adding, removing, or auditing project dependencies (npm/pnpm/yarn, pip/uv, cargo, go modules), fixing a vulnerable package, or resolving lockfile and version conflicts.
---

# Dependency upgrades

Upgrade in small, verified steps. One package (or one tightly coupled group)
per change, so a failure points at its cause.

## Before adding a dependency

Prefer what the project or the standard library already has (see `lean`). If a
new one is justified, check: maintained recently, license compatible, size,
transitive dependencies, install scripts, and that the name is the real package
(typosquatting).

## Inventory

```bash
pnpm outdated -r          # pnpm workspaces (npm outdated / yarn outdated elsewhere)
uv pip list --outdated    # or: pip list --outdated
cargo outdated            # if cargo-outdated is installed
go list -m -u all
trivy fs --scanners vuln .  # known vulnerabilities, any ecosystem
```

Group results: security fixes first, then patch and minor updates, then major
versions one at a time.

## Upgrade one

1. Read the changelog or release notes between the current and target versions,
   especially "breaking", "deprecated", and migration guides. For majors, check
   the docs with Context7 or the project site; do not rely on memory.
2. Search the codebase for the APIs that changed.
3. Update with the package manager, never by hand-editing the lockfile:
   `pnpm up <pkg>@<version> --filter <workspace>` (or `-r` for all workspaces),
   `uv add <pkg>==<version>`, `cargo update -p <pkg>`, `go get <mod>@<version>`.
4. Keep versions aligned across a monorepo when packages share a dependency
   (one React, one TypeScript).
5. Apply the code changes the release notes require.
6. Run install from the lockfile (`pnpm install --frozen-lockfile`), then
   typecheck, lint, tests, and build. Fix or revert before the next package.
7. Commit the manifest, lockfile, and code changes together, naming the package
   and versions.

## Vulnerabilities

- Confirm the vulnerable code path is reachable before treating it as urgent.
- If the fix is in a transitive dependency, upgrade the direct parent first; use
  an override (`pnpm.overrides`, `resolutions`) only when no parent release
  exists, with a comment naming the advisory and when to remove it.
- Never silence an audit finding without a reason recorded next to the
  ignore entry.

## Conflicts

For peer dependency or resolution errors, read which packages require which
ranges (`pnpm why <pkg>`), and find the version set that satisfies all. Do not
use `--force` or `--legacy-peer-deps` to hide a real incompatibility.
