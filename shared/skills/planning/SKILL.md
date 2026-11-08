---
name: planning
description: Use when you have an approved design, spec, or clear requirements for a multi-step or multi-file change and need an implementation plan before touching code.
---

# Planning

Write the plan for a capable engineer who has not seen this codebase or spec.
They write idiomatic code once they know the exact interfaces and tests. What
they cannot know is what you decided: which files, which names and signatures,
which values from the spec, which tests prove each task. The plan records those
decisions and nothing else.

Save it to `docs/plans/YYYY-MM-DD-<feature>.md` unless the project or the user
has another place.

## Scope

If the spec covers several independent subsystems, propose one plan per
subsystem; each should produce working, testable software on its own.

## Files first

Before tasks, list the files to create or change and what each is responsible
for. Follow the codebase's existing patterns. One clear responsibility per
file; files that change together live together. Split a file only if one you
must change has become unmanageable.

## Tasks

A task is the smallest unit with its own test cycle that a reviewer could
reject independently of its neighbours. Fold setup, config, and docs into the
task that needs them. Each task ends with something testable.

Template:

````markdown
### Task N: <component>

**Files:** create `path/a.py`; modify `path/b.py:120-145`; test `tests/test_a.py`
**Uses:** `parse_order(raw: str) -> Order` from Task 2
**Provides:** `total(order: Order) -> Decimal`

- [ ] Write the failing test `test_total_applies_discount` asserting
      `total(order) == Decimal("90.00")` for the spec's example.
- [ ] Run `pytest tests/test_a.py::test_total_applies_discount`; expect a failure.
- [ ] Implement `total` in `path/a.py`.
- [ ] Run the test; expect it to pass. Run the project verifier.
- [ ] Commit.
````

Each step lets the implementer write exactly one reasonable thing:

- **Test step:** test name and assertions with the spec's exact values.
- **Code step:** signature, file, and the values the spec pins. A body only for
  an algorithm the signature and tests do not determine.
- **Verification step:** the command and the output that means success.

Lines that decide nothing ("handle edge cases", "add validation", "TBD") are
gaps. A plan longer than the code it describes has written the code instead.

## Header

```markdown
# <Feature> plan

**Goal:** one sentence
**Approach:** two or three sentences
**Spec:** path to the design doc
**Constraints:** project-wide values copied from the spec (versions, limits, naming)
**Risks not covered by task tests:** up to five inputs or failure modes a user
is likely to hit, each assigned a test in the owning task
```

## Self-review

Before handing over, check:

1. Every spec requirement maps to a task.
2. Names and types match across tasks (`clearLayers` in Task 3 is not
   `clearAllLayers` in Task 7).
3. Every step is unambiguous, and none carries code the signature and tests
   already determine.
4. The risks section is filled in, or says it was checked and found nothing.

Fix issues inline.

## Handoff

Link the plan, ask the user to review it, and recommend how to run it with the
`executing-plans` skill: **inline** (cheapest; you implement everything, then
one review of the whole branch) or **delegated** (a fresh agent per task with a
review after each; better when tasks are many or a mistake would be costly).
Say which you recommend and why in one sentence. Wait for approval before
implementing.
