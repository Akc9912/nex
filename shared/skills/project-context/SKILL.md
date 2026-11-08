---
name: project-context
description: Use when setting up, refreshing, or auditing a repository's agent instructions (AGENTS.md), or when recording a mistake an agent made in that repository so it is not repeated.
---

# Project context

A repository's `AGENTS.md` tells agents what they would get wrong without it.
Keep it small and verified. Everything the code, config, or CI already states
stays out. Nothing is written until the user approves it; nothing is committed.

`nex project init` creates a starting `AGENTS.md` (stack, commands, `CLAUDE.md`
symlink). This skill fills and maintains it.

## Intents

- **Setup:** a repository with no instructions, or only the `nex project init`
  skeleton.
- **Adopt / refresh:** existing instructions to improve. They are the baseline,
  never raw material to throw away.
- **Record:** add one pitfall from a mistake an agent just made here.
- **Audit:** check every line still holds; change nothing without approval.

## Steps

1. **Assess.** Read `AGENTS.md`, `CLAUDE.md`, other agent rule files
   (`.cursor/rules`, `.github/copilot-instructions.md`, `.agents/rules`), and
   docs. List each existing instruction and mark it keep, rewrite, or drop, with
   the reason.
2. **Ask what the user brings:** rules that apply regardless of the code
   (security, compliance, coding standards, frozen areas) and outside documents
   worth reading.
3. **Discover and verify.** Use the `explorer` agent on build files, CI config,
   tests, and source to learn the real commands, layout, and conventions.
   Check that every path and command you plan to write exists and works.
4. **Interview the gaps** only for what no scan can find: what agents keep
   getting wrong here, what is off limits, what a domain term means, why a
   constraint exists. At most eight questions per round. When the repository
   contradicts the user, show the evidence and ask.
5. **Show the full proposed block and the keep/rewrite/drop list, then write**
   after approval. For each rule, ask whether a hook, lint rule, or CI check
   would enforce it better than prose; propose the check if so. Fix any other
   instruction file that now contradicts the block.

## What goes in

- **Commands:** test, build, lint, verify, exactly as they run here.
- **Where things are:** only what is not obvious from the tree.
- **Conventions** an agent would break: naming, error handling, layering.
- **Boundaries:** generated files, frozen areas, things never to touch.
- **Pitfalls:** each one an observed mistake, with what to do instead.
- **Decisions** with the reason, when the reason still holds.

Leave out generic advice the global rules already cover, anything a config file
states, and guesses. A command that does not exist yet is written as an
explicit `TODO` naming the decided stack, never a guessed invocation.

## Record

Add a pitfall only from a mistake actually observed in this repository: what
the agent did, why it was wrong, and what to do instead. Remove it once the
cause is gone (for example, a check now catches it).

## Refresh and audit

Re-verify every path and command. Use `git log --diff-filter=DR --name-only`
since the last update to find deleted or renamed files the instructions still
mention. Ask of every line whether removing it would change agent behavior; if
not, propose removing it.
