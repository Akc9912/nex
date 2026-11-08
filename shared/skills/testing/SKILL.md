---
name: testing
description: Use when implementing a feature or bug fix (write the failing test first), adding tests to a weak suite, or adding end-to-end or API tests for a feature that already works.
---

# Testing

If you did not watch a test fail, you do not know it tests the right thing.

## Test-first loop

For new behavior, bug fixes, refactors, and behavior changes:

1. **Red:** write one test for one behavior, with a name that states it. Use
   real code; mock only what you cannot run (network, clock, paid services).
2. **Watch it fail:** run it. It must fail on an assertion, for the reason you
   expect (the feature is missing), not on a typo or import error. If it
   passes, it tests existing behavior: fix the test.
3. **Green:** write the least code that makes it pass. No extra options or
   features.
4. **Watch it pass:** run it, then the project's whole suite or verifier, not
   only your file. Report any failure by name, including ones you did not
   cause.
5. **Refactor** only while green, without adding behavior.

If you wrote production code before its test, set it aside and redo it from
the test; tests written after the code pass immediately and prove nothing.
Exceptions need the user's agreement: throwaway spikes, generated code, plain
config.

## What to test

Write the expectation as "given X, when Y, then Z". If you cannot, the
behavior is not defined yet.

Pick the lowest level that can catch the bug:

- **Unit:** pure logic, parsing, validation, state transitions.
- **Integration:** boundaries between modules, database, filesystem, HTTP.
- **End-to-end:** only critical user flows; keep them few and stable.

Cover, scaled to risk:

- the happy path
- empty, missing, and invalid input
- boundaries: 0, 1, max, overflow, unicode, time zones
- error and retry paths
- permission checks, both allowed and denied
- concurrency or ordering when relevant
- the exact regression that motivated the change

## Rules

- One behavior per test. "and" in the name means two tests.
- Assert observable behavior, never mock calls or private state.
- Before mocking a dependency, understand its side effects; keep test-only code
  in test utilities, not in production classes.
- No sleeps or shared mutable state; use fixed clocks and fixtures.
- A flaky test is a bug: fix it, or quarantine it with an owner and a reason.
- Never edit a test to fit incorrect code, or delete a failing test before
  understanding why it fails.

## Adding e2e or API tests to existing features

1. Find the project's harness first (Playwright, Cypress, pytest + httpx,
   supertest, ...) and follow its structure, fixtures, and naming. Do not add a
   new framework without asking.
2. List the feature's critical flows and its documented error cases; confirm
   the list with the user if it is long.
3. For API tests, cover status codes, response shape, auth (allowed and
   denied), validation errors, and pagination.
4. For UI flows, use stable selectors (roles, labels, test IDs), wait for
   state instead of time, and isolate test data.
5. Run the new tests and the existing suite; report results and any flaky
   behavior you saw.
