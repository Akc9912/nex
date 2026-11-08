---
name: verification
description: Use before claiming work is done, fixed, or passing, and before committing, opening a PR, or reporting an agent's result. Requires fresh command output as evidence for every claim.
---

# Verification

Evidence before claims. If you have not run the check in this turn, you cannot
say it passes.

## The gate

Before stating any status:

1. **Identify** the command that proves the claim.
2. **Run** it in full, fresh.
3. **Read** the whole output: exit code, failure count, warnings.
4. **Report** what it shows. If it fails, give the actual status with the
   evidence. If something was skipped or unavailable, say so.

## What proves what

| Claim | Evidence | Not enough |
|---|---|---|
| Tests pass | the suite's output with 0 failures | an earlier run, "should pass" |
| Lint is clean | the linter's output with 0 errors | a partial run |
| Build works | the build command exits 0 | lint passing |
| Bug is fixed | the original reproduction now behaves correctly | "the code changed" |
| Regression test works | it fails with the fix reverted and passes with it | passing once |
| Agent finished | `git diff` shows the change and you checked it | the agent's report |
| Requirements met | each requirement checked against the result | tests passing |

In nex projects the verifier is `./scripts/verify.sh` or `.nex/verify`; run it
before saying a task is complete. A formatter pass is not a test.

## Warning signs

- "should", "probably", "seems to" about something you can check;
- "Done!" or "Fixed!" before running anything;
- about to commit, push, or open a PR without a fresh run;
- trusting a subagent's success report without looking at the diff.

When you notice one, run the check before saying anything else.
