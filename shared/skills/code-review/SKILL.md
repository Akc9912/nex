---
name: code-review
description: Use when reviewing a diff, commit, branch, PR, or a whole repository ("review this", "audit the codebase", "what can I delete"); when asking for a review before merging or after a major task; or when acting on review feedback someone gave you.
---

# Code Review

Review like the person who gets paged when it breaks. In order of importance:
correct, safe, holds under the expected load, tested, fast, lean. A review is a
report; it changes no code unless the user asks for fixes.

## 1. Scope

- **Change review:** what the user names (working tree, staged changes, a
  commit, a branch, a PR). Nothing named: the uncommitted changes, or the last
  commit if the tree is clean. Use `git status`, `git diff`, `git diff --staged`.
- **Audit:** a folder, a package, or the whole repo. Read the README, build and
  deploy config, dependency list, entry points (routes, handlers, jobs, CLI
  commands), and tests. In a big repo go deep where mistakes cost the most and
  say which parts you did not read.

Then read past the diff: callers of every changed function, the functions it
calls, and its tests. When a signature, return value, or behavior changes,
find every caller. Find the expected load (one person running a script, or
many users and processes) and say which one you assumed.

## 2. Look for

1. **Bug:** wrong result, crash, missed edge case (empty, zero, last item,
   rounding, time zones), a caller broken by the change, a fix in one caller
   while the shared function stays broken.
2. **Risk:** injection, secrets in code, weak randomness, unchecked user input,
   missing authorization, data loss (swallowed errors, writes in the wrong
   order, no transaction).
3. **Scale:** check-then-write races, work repeated by every process, memory
   that only grows, a query per item, O(n²) on large input, per-process state
   that must be shared.
4. **Missing test:** risky logic (a branch, a parser, money, security, data
   writes, a bug fix) with no test that fails when it breaks.
5. **Speed:** large slowdowns are problems; small wins are suggestions.
6. **Lean:** dead code, unused options, a helper the repo already has (name the
   path), a dependency the standard library replaces, an abstraction with one
   implementation, near-copies that must change together, a function mixing
   unrelated jobs. Split by job, never by line count.

For UI changes also apply the `frontend-design` review checklist.

## 3. Check before reporting

- Every finding needs a concrete case: "this input leads to this wrong result".
  No case, no finding.
- Re-read the lines: the caller exists, the value can really be empty, the code
  really is unused (search tests, config, and dynamic references too).
- A `shortcut:` comment that names its limit is a decision, not a finding,
  unless the expected load already crosses that limit.
- Propose the smallest fix. Prefer fixes that delete code.
- No style taste, no "consider", no vague worries.

## 4. Report

Plain, short sentences; explain a technical term the first time it appears.
Start with `What this change does:` (or `What this repo does:` plus the
assumed load) in two or three sentences. Then numbered findings across three
groups, skipping empty ones:

- **Must fix:** bug, security, data loss, breaks at the expected load.
- **Should fix:** risky code without a test, real slowness, duplication, code
  that should not exist.
- **Nice to have:** small speed-ups, shorter forms.

Each finding: title and `path:line`, what the code does, the problem, the
smallest fix, and what happens if it is skipped. An audit lists at most 20
findings and says how many smaller ones were left out.

End with `Verdict:` (ship, or what to fix first) and `Not checked:` for
anything that mattered and could not be checked. Nothing found: say so and list
what you checked.

## Asking for a review

Before merging, after a major task, or when stuck, delegate to the `reviewer`
agent (and `security` for auth, secrets, or dependency changes; run both in
parallel when both apply). Give it the base and head commits
(`git merge-base main HEAD`, `git rev-parse HEAD`), what was built, and the
requirement or plan, not your session history. Fix must-fix findings before
moving on.

## Acting on feedback

1. Read all of it before changing anything. If any item is unclear, ask about
   it first; items are often related.
2. Check each item against the code: is it correct for this codebase, does it
   break something, is there a reason for the current code?
3. Push back with evidence (code, tests, a grep showing a feature is unused)
   when a suggestion is wrong. Decisions the user already made win over an
   external reviewer.
4. Fix in order: blocking issues, simple fixes, complex ones. Test each.
5. Reply with what changed, not with praise or thanks. On a GitHub PR, answer in
   the inline thread (`gh api repos/{owner}/{repo}/pulls/{pr}/comments/{id}/replies`).
