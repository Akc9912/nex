---
name: ci-release
description: Use when creating or changing CI workflows (GitHub Actions), container images (Dockerfile), deploy configuration (Vercel and similar), or when versioning, tagging, and publishing a release.
---

# CI and releases

CI is the project's shared verifier: it should run the same checks as
`scripts/verify.sh` locally, fast and deterministic. Releases are outward-facing:
pushing tags, publishing packages, and deploying need the user's go-ahead.

## GitHub Actions

- Mirror the local verifier: install from the lockfile, then lint, typecheck,
  test, build. One command per step so failures are easy to read.
- Pin third-party actions to a full commit SHA with the version in a comment
  (`uses: actions/checkout@<sha> # v7.0.1`), as nex's own CI does.
- Least privilege: top-level `permissions: contents: read`; widen per job only
  when needed (`id-token: write` for OIDC deploys, `contents: write` to release).
- Never print secrets; pass them through `secrets.*` and environment variables,
  not command arguments. Do not run untrusted PR code with secrets
  (`pull_request_target` + checkout of the PR head is a classic hole).
- Cache with the setup action's built-in cache (`actions/setup-node` with
  `cache: pnpm`) before writing custom cache keys.
- Use `concurrency` to cancel superseded runs on the same branch.
- Monorepos: run only affected packages when the build tool supports it
  (`turbo run test --filter=...[origin/main]`), but keep a full run on `main`.
- Validate changes with `actionlint` if installed, and by watching the run:
  `gh run watch` / `gh run view --log-failed`.

## Containers

- Multi-stage builds: install and build in one stage, copy only the output and
  production dependencies into a slim runtime stage.
- Pin the base image by version (and digest for production), run as a non-root
  user, keep `.dockerignore` excluding `.git`, `node_modules`, `.env*`.
- Order layers so dependency installs cache: copy manifests and lockfile, install,
  then copy source.
- Scan the image: `trivy image <image>`.

## Deploys

- Read the platform's project config (`vercel.json`, `fly.toml`, workflow deploy
  jobs) before changing it; keep environment-specific values in the platform's
  environment settings, not the repository.
- Preview deploys for PRs, production from `main` or tags only.
- Migrations run before the code that needs them (see `database-migrations`).
- Every deploy has a rollback path: previous build, previous image tag, or
  revert commit.

## Releases

1. Confirm the version scheme the project uses (semver, calendar, changesets).
2. Decide the bump from the changes since the last tag:
   `git log --oneline $(git describe --tags --abbrev=0)..HEAD`.
3. Update `CHANGELOG.md` (see `technical-writing`) and version fields.
4. Run the full verifier on the release commit.
5. With the user's approval: tag (`git tag -a vX.Y.Z -m "vX.Y.Z"`), push the
   tag, and create the release (`gh release create vX.Y.Z --notes-file ...`).
   Publishing to a registry or deploying to production is a separate,
   explicitly approved step.
