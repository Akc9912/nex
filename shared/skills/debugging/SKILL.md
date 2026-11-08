---
name: debugging
description: Use when hitting any bug, test failure, build failure, performance problem, or unexpected behavior, before proposing a fix; especially after a first fix did not work.
---

# Debugging

Find the root cause before changing code. A fix for a symptom is a failed fix.

## 1. Investigate

- **Read the error completely:** the whole stack trace, line numbers, file
  paths, error codes, and warnings.
- **Reproduce reliably:** exact steps, every time. If it is intermittent,
  collect more data instead of guessing.
- **Check what changed:** `git diff`, recent commits, dependency and config
  changes, environment differences.
- **Locate the failing layer** in multi-part systems (CI → build → deploy,
  API → service → database): log what enters and leaves each boundary, run
  once, and see where the data goes wrong. Never print secrets; print whether
  they are set.
- **Trace backwards** from the bad value: who passed it, and who passed it to
  them, until you reach where it originates. Fix there.

## 2. Compare

Find similar code in the same project that works. If you are following a
reference implementation or docs, read them completely. List every difference
between working and broken, however small, and the config and environment each
depends on.

## 3. Hypothesize and test

- State one hypothesis: "X is the cause because Y."
- Test it with the smallest change, one variable at a time.
- If it is wrong, form a new hypothesis; do not stack another fix on top.
- If you do not understand something, say so and look it up or ask.

## 4. Fix

1. Write a failing test that reproduces the bug (see `testing`); a one-off
   script if the project has no test framework.
2. Make one change that addresses the root cause. No unrelated improvements in
   the same change.
3. Run the test, the suite, and the original reproduction; confirm the issue is
   gone (see `verification`).

## When fixes keep failing

After three failed fixes, stop. If each fix exposes a new problem somewhere
else, or needs a large refactor, the design is the problem, not the latest
hypothesis. Explain what you found to the user and agree on a direction before
trying again.

## Warning signs

Return to step 1 when you notice yourself:

- trying "a quick fix for now" or "just changing X to see";
- making several changes before running tests;
- proposing fixes before tracing where the data goes wrong;
- planning one more attempt after two failures;
- hearing the user ask "is that actually happening?" or "stop guessing".

If the investigation shows the cause is outside your control (a timing issue in
a dependency, an environment problem), document what you ruled out, add
handling or a clear error message, and tell the user.
