---
name: lean
description: Use on any coding task (writing, fixing, refactoring, choosing a dependency) to make the smallest change that fully solves it, and when the user says "keep it simple", "yagni", "be lazy", complains about over-engineering, or asks to list deferred shortcuts.
---

# Lean

The best code is the code you never write. Solve the whole problem with the
least new code, then say in one or two lines what you skipped and any risk the
user must know.

## Before writing

Read the task and the code it touches. List every place the change must reach:
callers, tests, fixtures, config, exports. Check what it could break for users:
data destroyed or exposed, callers that stop working. That list is the scope.
Extra features are not.

## Pick the smallest complete option

Take the first one that fully works:

1. **Does it need to exist?** Skip options and flexibility nobody asked for and
   name them in one line. A vague request gets the smallest version that does
   the core job.
2. **Already in the codebase?** Reuse the helper, component, or pattern the way
   the surrounding code does.
3. **Standard library or platform feature?** Use it, unless the project has its
   own equivalent.
4. **An installed dependency?** Use it. Never add a dependency for a few lines.
5. **One line a reader understands at a glance?** Write one line.
6. Otherwise, the minimum code that works.

## Rules

- Be lazy about the solution, never about finishing it: update every caller,
  test, and fixture the change breaks.
- No wrapper, option, config, conversion, or "for later" code nobody asked for.
  Deleting beats adding. Keep the existing layers and conventions.
- The shortest diff wins once you know everything it must touch. A one-liner
  that needs decoding is not short.
- Bug fix: find every caller of the code you touch, then fix the root cause once
  in the shared code.
- Moved or merged code keeps its error handling and validation.
- Between options of equal size, take the one that is correct on edge cases.
- New non-trivial logic (a branch, loop, parser, money, security, or a new
  script) gets one small test or self-check. Trivial changes need none.
- Comment only the why the code cannot show, in one line.

Never cut: validation at trust boundaries, error handling that prevents data
loss, security, accessibility, or anything the user asked for.

## Strictness

- Default: the rules above.
- When the user wants exactly what they asked: build it, and name the smaller
  option in one line.
- When the user asks you to challenge the request: before building, push back on
  every part the need does not justify.

## Shortcut ledger

Mark a deliberate shortcut with a known limit like this:

```
// shortcut: <the limit>, <when to upgrade>
```

When asked for the debt list, scan without changing anything:

```bash
git grep -nE '(#|//|/[*]) ?shortcut:'
```

Report one row per hit, grouped by file:
`<file>:<line> — <what was simplified>. limit: <limit>. upgrade: <trigger>.`
Tag rows with no upgrade trigger as `no-trigger`; those are the ones that rot.
End with `<N> shortcuts, <M> without a trigger`, or `No shortcut debt.`
