---
name: branch-workflow
description: Use when starting feature work that should be isolated from the current branch (a branch or git worktree), and when implementation is finished and the branch must be merged, turned into a PR, kept, or discarded.
---

# Branch workflow

Never start implementation on `main` or `master` without the user's consent,
and never commit, push, merge, or delete a branch unless the user asked for it.

## Start: isolate the work

1. **Check where you are.**

   ```bash
   git branch --show-current
   git rev-parse --git-dir --git-common-dir
   git rev-parse --show-superproject-working-tree   # prints a path in a submodule
   ```

   Different `--git-dir` and `--git-common-dir` (outside a submodule) means you
   are already in a linked worktree: do not create another one.

2. **Choose the isolation**, honoring any preference the user already stated:
   - a feature branch in place (`git switch -c <branch>`) for small work;
   - a worktree when the current checkout must stay untouched. Prefer the
     harness's own worktree tool if it has one. Otherwise:

     ```bash
     git check-ignore -q .worktrees || echo ".worktrees/ is not ignored"
     git worktree add ".worktrees/<branch>" -b "<branch>"
     ```

     Add `.worktrees/` to `.gitignore` before creating it if it is not ignored.
     If the sandbox blocks worktree creation, say so and work on a branch.

3. **Set up and baseline.** Install dependencies the way the project does
   (lockfile-based: `npm ci`, `pnpm install --frozen-lockfile`, `uv sync`,
   `cargo build`, `go mod download`), then run the verifier. If the baseline
   already fails, report it and ask before continuing; otherwise every later
   failure is ambiguous.

## Finish: integrate the work

1. Run the full suite or verifier (see `verification`). If it fails, stop and
   report; the options below come after a green run.
2. Confirm the base branch ("this branch split from `main`, correct?").
3. Offer exactly these options and wait for the answer:
   1. merge into the base branch locally;
   2. push and open a pull request;
   3. keep the branch as it is.
4. Carry out the choice:
   - **Merge:** from the main checkout, update the base, merge, and run the
     verifier on the merged result. If it fails, stop; nothing is pushed yet.
     When green, remove the worktree (`git worktree remove <path>`) and delete
     the branch with `git branch -d`.
   - **PR:** `git push -u origin <branch>`, then `gh pr create` against the base,
     following the repository's PR template. Keep the worktree for review
     fixes. Report the PR URL.
   - **Keep:** report the branch name and worktree path.

Discarding work happens only when the user asks for it. List the branch, its
commits, and the worktree path, ask them to confirm, and only then remove the
worktree and run `git branch -D`. Remove only worktrees you created; leave
externally managed ones in place.
