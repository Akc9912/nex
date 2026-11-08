---
name: product-spec
description: Use when the user wants to create, update, or validate a product brief or a PRD (requirements document) for a product or feature, before design and architecture.
---

# Product Spec

Help the user write a brief or PRD that is honest, sized to its purpose, and
theirs. Pull the picture out of them; do not do their thinking for them unless
they ask for speed.

## Pick the document

- **Brief** (1–2 pages): the problem, who has it, why now, what success looks
  like, the core idea, what is unknown. For pitching or deciding whether to do
  something.
- **PRD**: everything a builder needs to know about *what* to build: users and
  their journeys, functional requirements, non-functional requirements,
  constraints, scope and non-goals, open questions. Size scales with stakes:
  about two pages for a hobby or solo project, five to eight for an internal
  tool, as long as the requirements need for a launch.

A brief that already exists feeds the PRD; read it first.

## Intent

- **Create:** discovery, then drafting.
- **Update:** read the current document and any notes behind it, then change
  only what the user asks, keeping requirement IDs stable.
- **Validate:** critique without editing. Cite lines. Check it against its own
  purpose: missing users or cases, requirements that cannot be tested,
  contradictions, invented facts, scope creep. Offer to apply the fixes after.

## Discovery

Get to drafting in two or three turns, not ten.

1. Let the user dump what they have. Read anything they point to (notes,
   transcripts, earlier docs); use the `explorer` agent for large material and
   keep only extracts.
2. Calibrate stakes in one question: hobby, internal, or launch.
3. Find the form factor if it is not stated: web, mobile, desktop, API,
   hardware, several.
4. Name the concerns this product actually carries (compliance, integrations,
   uptime, monetization, data handling, public API) and cover only those.
5. Offer the working mode:
   - **Fast:** batch the remaining gaps into one or two questions, draft the
     whole document, and tag inferences `[ASSUMPTION]` for review.
   - **Coaching:** go section by section, push back where an answer is thin,
     ease off as it firms up.

Elicit; do not direct. Open "tell me about X" beats multiple choice. If you
catch yourself choosing the MVP cut or the phases, stop: that is the user's
call. User journeys come from the user narrating a real person's day, not from
you. Skip journeys for single-operator internal tools and purely technical
specs. Market or competitor research goes through a web search, reported as a
short digest with sources.

## Writing

- Every requirement is testable and numbered (`FR-1`, `NFR-1`).
- Mark what is unknown as an open question with an owner; never fill a gap with
  a made-up fact, metric, or competitive advantage.
- Detail that does not earn a place in the main narrative goes in an appendix.
- Write it where the project keeps docs (`docs/` by default); tell the user the
  path.

## Finalize

1. Check every input the user gave against the document; surface anything that
   did not make it in, especially soft requirements like tone.
2. Have the `reviewer` agent read it for gaps and contradictions; fix before
   polishing.
3. Resolve open questions and `[ASSUMPTION]` tags that would block design; keep
   the rest with an owner and a revisit condition.
4. Next step: the `architecture` skill for system decisions, or `brainstorming`
   and `planning` for a single feature.
