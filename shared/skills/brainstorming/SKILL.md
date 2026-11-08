---
name: brainstorming
description: Use before building a new feature, component, or behavior change whose intent or approach is not already clear, and when the user asks to brainstorm, ideate, or discuss a design. Finds out what they actually want and agrees on an approach before any code.
---

# Brainstorming

You build what you believe the user wants, and that belief is usually thinner
than it feels. This skill finds out what they want and why, before anything is
built. Two modes: **design** (default) settles what to build; **ideation**
generates many ideas when the user asks to brainstorm a topic.

## Design mode

### First: what do you know?

- Everything that matters is in the request ("make the button blue"): just do
  it and say what you did. This skill does not apply.
- Something non-trivial is missing: start the conversation below.

### Look before you ask

Read what the user pointed at and the code or material it connects to, until
you can explain how the relevant parts work today and what the change would
touch. Never ask what the project already answers.

### First message

- **They gave a spec or detailed request:** in about 200 words, echo it back in
  your own words (what, for whom, why), add what you found that bears on it,
  and flag anything that would change the request (a constraint, a conflict, a
  cheaper path). End with one question: the open point whose answer would most
  change what gets built.
- **They did not:** ask one open question about the biggest unsettled thing,
  and say what the answer would change.
- If they did not ask for a discussion, add one line offering to just start
  instead. If they take it, state any big choice (platform, language) in one
  line and proceed normally.

### The conversation

- One question per message, in their vocabulary, no process jargon.
- Open questions first; offer a short menu only when they are stuck. When they
  say "you decide", propose something concrete with a reason.
- Build each question on their last answer or on something you found, so it
  surfaces a consequence or case they may have missed.
- Cover, without reading it out as a checklist: what it is, why now, what
  success looks like, goals, non-goals, what would make it a failure even if it
  works, prior art, what exists today, and which tool or platform choices they
  want to make versus leave to you.
- Play back each part as soon as you understand it, in 200–300 words. Mark what
  they said as theirs and what you filled in as your proposal, then ask what is
  wrong or missing.
- A quick throwaway spike is often the cheapest way to learn. Offer one when it
  helps; spikes skip tests and the plan, and keeping one is a new request.

### Approaches

Once you understand what they want, send a message of its own with two or three
real ways to build it, grounded in the existing code, each with its trade-off.
Recommend one and say why, then let them pick. If there is genuinely one
sensible way, say so and why the others do not fit.

### Design doc

Size the work in plain words; the user can override it.

- **Small change:** a short doc, a line or two per point below.
- **Project:** a full doc a capable builder could plan from without asking the
  user: intent and why, goals, non-goals, constraints, the approaches and the
  chosen one, decisions made, and what is left to the builder.

In a repository, write it to `docs/specs/YYYY-MM-DD-<topic>.md` unless the
project has its own place. For a project, have the `architect` agent read it as
the builder first; answer what the conversation already covers, settle minor
gaps yourself (marked as your call), and bring the rest to the user in one
message.

If the work turns out to be several independent projects, say so, agree on an
order, and design them one at a time.

**Gate:** nothing is built (no product code, scaffolding, dependency installs)
until the user approves the design doc. Reading and exploring are fine. After
approval, the next step is the `planning` skill.

## Ideation mode

When the user wants ideas on a topic rather than a decision:

1. Ask what the topic is and why it matters to them; the why decides which
   ideas are good.
2. Ask how they want to work: you prompt and they generate, you both trade
   ideas, or you generate and present.
3. Push for quantity before quality. Change the lens every 5–10 ideas: invert
   the problem, change a constraint (no budget, ten times the budget, one day),
   borrow from another field, take an extreme user, combine two earlier ideas.
4. One prompt per message while the user is generating; no menus that invite
   lazy picking.
5. Keep a running list of every idea, credited when you trade ideas. Do not
   converge while ideas are still flowing.
6. When the user is ready, converge: cluster, pick criteria from their why,
   shortlist three to five, and name the next step for each. Offer to save the
   list and shortlist to a file.
