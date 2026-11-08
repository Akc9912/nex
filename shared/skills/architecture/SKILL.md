---
name: architecture
description: Use when creating, updating, or validating an architecture document or ADR, choosing between technologies, or deciding the rules that keep separately built parts of a system consistent.
---

# Architecture

Record only the decisions that keep independently built parts from diverging:
the design paradigm, boundaries and dependency rules, how state changes, who
owns shared data, contracts between parts. Everything a builder can read off
compliant code (the folder tree, the full schema) is a starting point, not an
architecture decision.

The test for every candidate decision:

> Could two parts built independently choose incompatibly here? Record it only
> if yes, the choice is not obvious, and it is a real trade-off. Otherwise list
> it under **Deferred**.

Size the document to the job: a few decisions for a small tool, more for a
platform; the whole system or only the slice a feature touches.

## Working mode

Offer before drafting:

- **Coaching** (default): ask open questions ("how are you thinking about
  X?"), pull the decisions out of the user, push back where one is thin.
- **Fast:** infer from the requirements and code, draft, and tag each inferred
  decision `[ASSUMPTION]` for review.

Ask what the document is for and who reads it. A build guide for agents and
developers should be short and binding; a document to align people should lead
with open questions.

## Inputs

- Read the requirements (PRD, brief, issue) in full.
- Existing code: map what is already decided (language, framework, data
  store, boundaries) with the `explorer` agent. Those are constraints, not new
  decisions.
- A parent architecture document: its decisions are binding; list them as
  inherited and do not re-decide them.
- Before naming a library, framework, or service, confirm its current version
  and fit with the docs (Context7 or the web). Never bind a version from memory.

## Decision format

Number decisions and never reuse an ID:

```markdown
### AD-3: Orders are written only by the orders service
- **Binds:** every component that changes order state
- **Prevents:** two writers applying different validation
- **Rule:** other components call the orders API; no direct table writes
- **Alternatives:** shared table with triggers (rejected: hidden coupling)
```

Use a diagram (Mermaid) for shape instead of prose. Keep rationale short; the
alternatives line carries the trade-off.

## Document outline

1. Context and scope (one paragraph)
2. Inherited decisions (if any)
3. Decisions (`AD-n`)
4. Starting structure: stack, top-level layout, key data shapes (brief)
5. Deferred: what this document deliberately does not decide
6. Open questions, each with an owner

Write it to `docs/architecture.md` or the project's equivalent.

## Update and validate

- **Update:** amend a rule in place or add the next `AD-n`; never renumber.
- **Validate:** critique without editing: decisions that fail the test above,
  missing decisions where parts could diverge, contradictions with the
  requirements or code, unverified versions. Offer to apply fixes after.

Before handing over a new or updated document, have the `reviewer` agent check
it against the requirements, then resolve blockers. Next step: `planning`.
