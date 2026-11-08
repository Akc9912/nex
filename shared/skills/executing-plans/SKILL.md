---
name: executing-plans
description: Use when implementing an approved plan task by task, either inline or by delegating each task to a fresh agent, and when two or more independent tasks can be dispatched to agents in parallel.
---

# Executing Plans

The plan already did the thinking. Execute it exactly, prove each step with a
test you watched fail and then pass, and keep a record that survives context
compaction.

## Setup

1. Work on a feature branch or worktree (`branch-workflow`), never directly on
   `main` without the user's consent.
2. Read the plan and the spec it names. The spec is the authority; the plan
   argues from it.
3. Keep a ledger in `.nex/state/plans/<plan-name>.md` (git-ignored). First line:
   `# Ledger: <plan path>`. If the ledger exists, tasks marked complete are done:
   trust the ledger and `git log` over your memory and resume at the first open
   task.
4. Before Task 1, check every place one task consumes what another produces
   (names, signatures, types). Rule on conflicts using the spec and record them.
5. Load `testing`; its TDD loop governs every step.

## Rules while running

- Do not stop to ask "should I continue?" between tasks.
- Decide conflicts, ambiguities, and plan defects yourself, and record each one
  in the ledger: `Ruling: <decision>, <why>, <cost if wrong>`. Deviating from
  the plan without a ruling is a hidden decision.
- Stop and ask only for: an irreversible or destructive operation, a
  security-sensitive action, a side effect outside the branch (merge, push to a
  shared branch, publish), or a plan so broken that every path is a guess.
- Keep context small: redirect long test output to a file and read its tail.

## Mode A: inline

You implement every task.

For each task:
1. Note the base commit, mark the task in progress.
2. Work the steps in order: failing test, watch it fail, implement, watch it
   pass, run the verifier. If an output does not match the plan's expectation,
   decide whether the plan is wrong (rule and record) or the code is wrong
   (`debugging`).
3. Commit as the plan says. Append `Task N: complete <sha>` to the ledger.

After the last task, have the `reviewer` agent review the whole branch against
the plan and spec (base: `git merge-base main HEAD`).

## Mode B: delegated

A fresh agent implements each task; you coordinate.

For each task:
1. Record the base commit. Brief the implementer with only what it needs: the
   task text, the interfaces it uses and provides, global constraints, the
   verifier command, and the rule to commit when done. Never your session
   history.
2. Pick the agent and profile by difficulty: `backend-developer` or
   `frontend-developer` (STANDARD) for normal tasks; `tester` for test-only
   work; escalate to an ADVANCED model for tasks needing design judgment.
3. When it reports, have the `reviewer` agent check the task's diff for spec
   compliance and quality. Send must-fix findings back to the implementer;
   after two failed rounds, take the task over or escalate the model.
4. Append `Task N: complete <sha>` to the ledger.

After the last task, run one whole-branch review with the `reviewer` agent.

## Parallel dispatch

Use it when two or more tasks or investigations share no files, state, or
order (for example, separate failing test files with different causes).

- One agent per independent problem, each with a self-contained brief: goal,
  exact scope, constraints ("do not change production code", "only files under
  `src/auth`"), and the expected output (summary of root cause and changes).
- Do not parallelize tasks that edit the same files or depend on each other's
  output; run those in order.
- When they return, read each summary, check for conflicting edits, and run the
  full test suite before continuing.

## Finish

Fix must-fix review findings (each with a failing test first), record the rest
in the ledger, delete the ledger once the branch is reviewed clean, then use
`branch-workflow` to integrate.
