---
name: writing-skills
description: Use when creating, editing, merging, or testing an Agent Skill (SKILL.md), in nex or in any project.
---

# Writing Skills

A skill is a reusable technique, pattern, or reference that an agent loads on
demand. It is not a story about how a problem was solved once.

## When to write one

Write one when the technique was not obvious, applies across projects, and an
agent would otherwise get it wrong. Do not write one for:

- a one-off fix;
- a project-specific convention (put it in that project's `AGENTS.md`);
- a rule a hook, lint rule, or CI check can enforce (automate it instead);
- something a global rule or an existing skill already covers. Extend that
  skill instead of adding an overlapping one.

## Layout

```
shared/skills/<name>/SKILL.md     # nex; other projects use their tool's skills dir
shared/skills/<name>/<file>       # only for heavy reference or reusable scripts
```

Keep everything inline unless a reference runs past roughly 100 lines or a
script is reusable. Call bundled scripts through their interpreter
(`bash scripts/tool.sh`), never by bare path.

## Frontmatter

```markdown
---
name: kebab-case-name
description: Use when <triggering situations and symptoms>.
---
```

The description is all an agent sees before loading the skill. State only when
to use it: situations, symptoms, and the words a user would say. Never
summarize the procedure there; an agent that reads a summary follows it instead
of the skill.

## Body

- Start with the one principle the skill exists to enforce.
- Then a procedure or checklist with concrete commands that exist and are safe.
- One excellent, realistic example beats several generic ones.
- Name the rationalizations an agent uses to skip the rule, and answer them, if
  the skill enforces discipline.
- Refer to other skills by name (`testing`, `verification`) instead of
  repeating them.
- Do not repeat the global rules in `shared/rules/`.
- Aim for under about 150 lines; every line is paid for each time it loads.

## Test it

Treat a skill like code: watch it fail first.

1. **Baseline:** give a subagent a realistic task the skill should change,
   without the skill. For discipline skills, add pressure (time, sunk cost,
   "just this once"). Record exactly what it does wrong and the excuses it uses.
2. **Write** the smallest skill that addresses those failures.
3. **Rerun** the same scenario with the skill loaded and confirm the behavior
   changed.
4. **Close loopholes:** for each new excuse, add an explicit answer and rerun.

Edits to an existing skill follow the same loop on the behavior being changed.

## In nex

After adding, renaming, or removing a skill: `nex link` (it also prunes links to
removed skills), update `docs/skills.md` and the README skill list, then
`nex verify`.
