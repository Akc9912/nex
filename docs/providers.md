# Providers

nex supports six tools. Claude Code and OpenCode have full adapters. Codex CLI,
Cursor, Antigravity, and GitHub Copilot (VS Code chat) reuse the same rules,
skills, agents, MCP catalog, and hook scripts through the files below.
`nex render` generates them and `nex link` installs them.

Paths and formats were checked against each tool's official docs on
2026-11-08. Of the four new tools, only Codex CLI 0.167 was installed and run
locally. Cursor, Antigravity, and Copilot integrations are checked by the hook
tests and JSON validation only (see [Known gaps](#known-gaps)).

## Coverage

| Concern | Codex CLI | Cursor | Antigravity | Copilot (VS Code) |
|---|---|---|---|---|
| Rules | `~/.codex/AGENTS.md` | project `AGENTS.md` only (see below) | `~/.gemini/AGENTS.md` | `~/.copilot/copilot-instructions.md` |
| Skills | `~/.agents/skills/` | `~/.agents/skills/`, `~/.claude/skills/` | `~/.gemini/config/skills/` | `~/.agents/skills/`, `~/.claude/skills/` |
| Agents | `~/.codex/agents/*.toml` | `~/.cursor/agents/*.md` | `~/.gemini/config/agents/*.md` | `~/.copilot/agents/*.agent.md` |
| MCP | `codex mcp add` (`install-mcp.sh`) | `~/.cursor/mcp.json` | `~/.gemini/config/mcp_config.json` | `~/.copilot/mcp-config.json` |
| Hooks | `~/.codex/hooks.json` | `~/.cursor/hooks.json` | `~/.gemini/config/hooks.json` | `~/.copilot/hooks/nex.json` |
| Commands | — | — | — | — |

Sources in this repository: `codex/`, `cursor/`, `antigravity/`, `copilot/`.
Agent and MCP files there are generated; hook files are hand-written.

Copilot loads user agents from `~/.copilot/agents`. The docs list
`~/.claude/agents` only for the Claude harness, so nex generates native Copilot
agents.

### Rules in Cursor

Cursor keeps user rules in **Customize → Rules**, not on disk, so nex cannot
link them. Projects get the rules through their `AGENTS.md`, which
`nex project init` and `nex project new` create. For rules in every Cursor
session, paste `shared/AGENTS.md` into User Rules and repeat after changing
`shared/rules/`.

### Commands

The `/plan`, `/review`, `/handoff`, and `/usage` commands are Claude Code and
OpenCode only. Codex custom prompts, Cursor commands, Copilot prompt files, and
Antigravity workflows either have no documented user-level folder or are
deprecated in favor of skills. Use the equivalent skill instead.

## Models and free plans

`shared/models.json` maps each profile to a Codex model and an Antigravity
model (`flash`, `pro`, or `inherit`). Profile models apply only to providers
marked `paid` in its `plans` map. The agents of a `free` provider inherit the
session model, which the plan always includes, so no subagent asks for a model
the plan lacks. Cursor and Copilot agents always inherit the chat model,
because their model IDs depend on the plan and are not verifiable here.

`nex plans detect` (also run by `nex update`) fills `plans` and re-renders.
A provider is `paid` only with local evidence:

| Provider | Evidence of a paid plan |
|---|---|
| Claude Code | `claude auth status`: API-key login, or a non-free `subscriptionType` |
| Codex | `~/.codex/auth.json`: API key, or a non-free `chatgpt_plan_type` |
| OpenCode | none exposed locally, so always `free` |
| Antigravity | none exposed locally, so always `free` |

To force a value, set it in `planOverrides`, for example
`"planOverrides": {"opencode": "paid"}`, then run `nex plans detect`.
`nex plans` prints the current map.

## Read-only agents

An agent without `Edit` and `Write` in its canonical tool list is read-only.

- **Cursor**: `readonly: true`.
- **Antigravity**: a tool allowlist mapped from the Claude tools, and
  `commandExecutionPolicy: off` when the agent has no `Bash`.
- **Copilot**: a tool allowlist (`read`, `search`, `execute`, `edit`, `web`)
  mapped from the Claude tools.
- **Codex**: no per-agent sandbox exists. Read-only agents rely on their prompt
  and the parent session's sandbox.

## MCP

`opencode/opencode.jsonc` stays the canonical catalog. Cursor and Copilot have
no per-server disable key, so disabled servers are omitted from their files.
Antigravity keeps them with `"disabled": true`. Codex stores servers in its own
`config.toml`; `scripts/install-mcp.sh` registers the default set with
`codex mcp add`.

## Hooks

Codex uses the same hook contract as Claude Code. It runs `session-start.sh`
and `task-verify.sh` directly. Cursor, Copilot, and Antigravity send different
payloads and expect different replies, so their hook files call
`shared/hooks/adapt.sh <tool> <event>`. The adapter turns the native payload
into the Claude-style JSON the shared scripts read, then turns the result back:

| Event | Codex | Cursor | Copilot | Antigravity |
|---|---|---|---|---|
| Session start | stdout | `additional_context` | `additionalContext` | `injectSteps` |
| Shell guard + pre-commit | exit 2 | `permission: deny` | `permissionDecision: deny` | `decision: deny` |
| Post-edit | exit 2 (files from the patch) | logged only | `additionalContext` | logged only |
| Stop verification | exit 2 | `followup_message` | `decision: block` | `decision: continue` |
| Session end | handoff + usage | handoff + usage | handoff + usage | no event |

Stop verification blocks at most once in a row. Codex and Copilot send
`stop_hook_active`. Cursor sends `loop_count`, and its hook also sets
`loop_limit: 1`. Antigravity sends neither flag, so the adapter writes a
per-conversation marker in `~/.local/state/nex/`.

Codex skips new or changed hooks until you trust them: run `/hooks` in Codex
after `nex link` and after each change to `codex/hooks.json`.

## Known gaps

- **Not tested in the real tools**: Cursor and Antigravity are not installed
  here. The Copilot hooks have not been run inside VS Code. Each adapter path
  is covered by `tests/hooks.sh` with payloads taken from the docs.
- **Cursor shell approval**: `beforeShellExecution` must print JSON, so the
  adapter prints `{"permission":"allow"}` for commands it does not block (the
  same as the docs' own example). The docs do not say whether this skips
  Cursor's approval prompt.
- **Antigravity hooks**: the docs do not say how hook commands are run or how
  exit codes are treated. The hook file uses `$HOME`, which works only if
  commands go through a shell. The adapter always replies in JSON and exits 0.
  The docs list custom subagents for the Antigravity app and CLI, but not for
  the IDE.
- **Copilot**: the VS Code Local harness also reads `~/.claude/CLAUDE.md`, so
  rules can load twice there. A Copilot `preToolUse` hook that crashes denies
  the tool call; the adapter exits 0 on every path to avoid this.
- **Free-plan session model**: a free provider's subagents use whatever model
  the session runs, so the FAST/ADVANCED cost split is lost there. The OpenCode
  default model in `opencode.jsonc` is still a Console model; pick a model your
  plan includes in the TUI.
- **Duplicate skills**: Cursor and Copilot read both `~/.agents/skills/` and
  `~/.claude/skills/`, and both hold the same nex skills. The docs do not say
  how either tool handles a name that appears in both folders.
- **Codex post-edit**: `apply_patch` sends no file list. The adapter reads the
  `*** Add File:` and `*** Update File:` headers from the patch text.
