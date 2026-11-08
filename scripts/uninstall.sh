#!/usr/bin/env bash
# Remove nex symlinks from every supported tool's config directory.
# Does not delete the repository or backups.
set -euo pipefail
ROOT="${NEX_ROOT:-$HOME/nex}"
CLAUDE="$HOME/.claude"
OPENCODE="$HOME/.config/opencode"
CODEX="${CODEX_HOME:-$HOME/.codex}"
CURSOR="$HOME/.cursor"
COPILOT="${COPILOT_HOME:-$HOME/.copilot}"
GEMINI="$HOME/.gemini"
removed=0
for dest in \
  "$CLAUDE/CLAUDE.md" "$CLAUDE/settings.json" "$OPENCODE/AGENTS.md" \
  "$OPENCODE/opencode.jsonc" "$OPENCODE/plugins/nex.ts" "$HOME/.local/bin/nex" \
  "$CODEX/AGENTS.md" "$CODEX/hooks.json" \
  "$CURSOR/mcp.json" "$CURSOR/hooks.json" "$CURSOR/hooks/nex" \
  "$COPILOT/copilot-instructions.md" "$COPILOT/mcp-config.json" "$COPILOT/hooks/nex.json" \
  "$GEMINI/AGENTS.md" "$GEMINI/config/mcp_config.json" "$GEMINI/config/hooks.json"; do
  if [ -L "$dest" ]; then
    target=$(readlink "$dest")
    case "$target" in
      "$ROOT"/*) rm -f "$dest"; removed=$((removed+1)); echo "removed $dest";;
    esac
  fi
done
for dir in "$CLAUDE/agents" "$CLAUDE/commands" "$CLAUDE/skills" "$OPENCODE/agents" "$OPENCODE/commands" "$OPENCODE/skills" \
  "$CODEX/agents" "$HOME/.agents/skills" "$CURSOR/agents" "$COPILOT/agents" "$GEMINI/config/agents" "$GEMINI/config/skills"; do
  [ -d "$dir" ] || continue
  for link in "$dir"/*; do
    [ -L "$link" ] || continue
    target=$(readlink "$link")
    case "$target" in
      "$ROOT"/*) rm -f "$link"; removed=$((removed+1)); echo "removed $link";;
    esac
  done
done
echo "nex uninstall: removed $removed symlink(s). Backups and repository are untouched."
echo "Remove PATH blocks from ~/.bashrc, ~/.profile, ~/.zshrc manually if desired."
