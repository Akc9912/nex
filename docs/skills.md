# Skills

Skills are on-demand instruction packs in the Agent Skills format:
`shared/skills/<name>/SKILL.md` with `name` and `description` frontmatter. Only
the name and description are visible until the agent loads the skill, so the
global context stays small.

## Installed skills

All skills are nex-owned. Earlier third-party collections (Superpowers,
Ponytail, BMAD) were rewritten into these and removed; see `CHANGELOG.md`.

| Skill | Use when |
|---|---|
| `brainstorming` | a new feature or behavior change whose intent or approach is unclear; ideation sessions |
| `product-spec` | writing, updating, or validating a product brief or PRD |
| `architecture` | architecture documents, ADRs, technology choices |
| `planning` | turning an approved design into an implementation plan |
| `executing-plans` | implementing a plan inline or with delegated agents; parallel dispatch |
| `branch-workflow` | isolating work on a branch or worktree; merging, PRs, cleanup |
| `lean` | any coding task: the smallest complete change; listing `shortcut:` debt |
| `backend-design` | server-side code and API contracts |
| `frontend-design` | UI work; design-system consistency, states, accessibility |
| `database-migrations` | schema changes, migrations, backfills, rollbacks |
| `shell-scripting` | Bash/POSIX scripts that must be correct and portable |
| `technical-writing` | README, setup guides, architecture notes, runbooks |
| `testing` | test-first implementation, test design, e2e/API tests for existing features |
| `debugging` | bugs, failing tests, unexpected behavior, before proposing a fix |
| `code-review` | reviewing a diff or a whole repo, requesting a review, acting on feedback |
| `verification` | before claiming work is done or passing |
| `security-audit` | focused security audit with scanners and manual review |
| `performance` | measuring, profiling, and optimizing; performance metrics |
| `dependency-upgrades` | upgrading, adding, or auditing dependencies |
| `ci-release` | CI workflows, containers, deploys, versioning and releases |
| `linux-troubleshooting` | diagnosing Linux/Arch system problems |
| `project-context` | creating or maintaining a repository's `AGENTS.md` |
| `writing-skills` | creating, editing, or testing a skill |
| `nex-maintenance` | changing this environment itself |

`ls shared/skills` is the authoritative list.

## How they load

- Claude Code discovers `~/.claude/skills/` and invokes a skill when the task
  matches its description. Codex, Cursor, and Copilot read `~/.agents/skills/`;
  Antigravity reads `~/.gemini/config/skills/`. Skills can also be preloaded in a subagent with the
  `skills` frontmatter field, but that puts the full text in context, so use it
  sparingly.
- OpenCode discovers `~/.config/opencode/skills/` and can add directories with
  the `skills` config key. `nex` uses the default directory via symlinks.

The link step creates one symlink per skill in each tool's skills directory and
removes links to skills that no longer exist. The source stays in
`shared/skills/`.

## Adding a skill

```bash
mkdir -p ~/nex/shared/skills/my-skill
$EDITOR ~/nex/shared/skills/my-skill/SKILL.md
nex link
```

```markdown
---
name: my-skill
description: Use when ... (one or two sentences, concrete trigger)
---

# Title

## Procedure
1. ...
```

Guidelines:

- Put the trigger in `description`; that is what the model sees first.
- Keep the body procedural and specific to this environment.
- Do not duplicate global rules or a whole external manual.
- Include commands only if they are installed and safe.
- Re-run `nex verify` after adding a skill to confirm the symlinks exist.
- The `writing-skills` skill covers format and testing in detail.

## What not to install

Do not vendor third-party prompt collections. They add context, overlap with
the rules and with each other, and depend on their own tooling. When an external
skill has a good idea, rewrite it into the matching nex skill (or a new one with
a clear trigger) and record the change in `CHANGELOG.md`.
