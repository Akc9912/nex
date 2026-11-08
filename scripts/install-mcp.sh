#!/usr/bin/env bash
# Register MCP servers in Claude Code and Codex, which keep MCP in their own
# config. OpenCode servers live in opencode.jsonc; Cursor, Copilot, and
# Antigravity files are rendered from it by `nex render`.
# OAuth servers still require an interactive `/mcp` or `claude mcp auth` flow.
set -euo pipefail
export PATH="$HOME/.local/bin:$PATH"

have() { command -v "$1" >/dev/null 2>&1; }
if ! have claude && ! have codex; then
  printf 'neither claude nor codex is installed; run install-user-tools.sh first.\n' >&2
  exit 1
fi

add_stdio() {
  local name="$1"; shift
  if have claude; then
    if claude mcp get "$name" >/dev/null 2>&1; then
      printf 'claude mcp: %s already registered\n' "$name"
    else
      claude mcp add --scope user "$name" -- "$@"
    fi
  fi
  if have codex; then
    if codex mcp get "$name" >/dev/null 2>&1; then
      printf 'codex mcp: %s already registered\n' "$name"
    else
      codex mcp add "$name" -- "$@"
    fi
  fi
}

add_http() {
  local name="$1" url="$2"
  if have claude; then
    if claude mcp get "$name" >/dev/null 2>&1; then
      printf 'claude mcp: %s already registered\n' "$name"
    else
      claude mcp add --scope user --transport http "$name" "$url"
    fi
  fi
  if have codex; then
    if codex mcp get "$name" >/dev/null 2>&1; then
      printf 'codex mcp: %s already registered\n' "$name"
    else
      codex mcp add "$name" --url "$url"
    fi
  fi
}

# Engram is normally registered by `engram setup claude-code`; keep it idempotent.
add_stdio engram engram mcp --tools=agent
add_stdio codegraph codegraph serve --mcp
add_stdio playwright playwright-mcp
add_http context7 https://mcp.context7.com/mcp

if [ "${1:-}" = "--all" ] || [ "${NEX_MCP_ALL:-0}" = "1" ]; then
  add_http github https://api.githubcopilot.com/mcp/
  add_http sentry https://mcp.sentry.dev/mcp
  add_http supabase https://mcp.supabase.com/mcp
  add_stdio chrome-devtools chrome-devtools-mcp
fi

if have claude; then printf '\nRegistered Claude MCP servers:\n'; claude mcp list; fi
if have codex; then printf '\nRegistered Codex MCP servers:\n'; codex mcp list; fi
printf '\nFor OAuth servers, complete sign-in in Claude Code with /mcp.\n'
printf 'For OpenCode, run `opencode mcp list` after restarting it, then /mcps.\n'
