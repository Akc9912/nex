#!/usr/bin/env bash
# Show or detect which providers have a paid plan.
#   nex plans          print the plans in shared/models.json
#   nex plans detect   detect plans, write them, and re-render agents
# A provider is "paid" only with local evidence of a paid plan or an API key;
# anything else is "free", and its agents inherit the session model instead of
# pinning one the plan may not include. "planOverrides" in models.json wins.
set -euo pipefail
ROOT="${NEX_ROOT:-$HOME/nex}"
MODELS="$ROOT/shared/models.json"
have() { command -v "$1" >/dev/null 2>&1; }

show() {
  jq -r '.plans | to_entries[] | "\(.key)\t\(.value)"' "$MODELS"
  printf 'cursor\tinherits the chat model\ncopilot\tinherits the chat model\n'
}

detect_claude() {
  have claude || { echo free; return; }
  claude auth status --json 2>/dev/null | jq -r '
    if .loggedIn != true then "free"
    elif .authMethod != "claude.ai" then "paid"
    elif ((.subscriptionType // "free") | ascii_downcase) == "free" then "free"
    else "paid" end' 2>/dev/null || echo free
}

detect_codex() {
  local auth="${CODEX_HOME:-$HOME/.codex}/auth.json" claims
  [ -f "$auth" ] || { echo free; return; }
  if jq -e '.auth_mode == "apikey" or ((.OPENAI_API_KEY // "") != "")' "$auth" >/dev/null 2>&1; then
    echo paid
    return
  fi
  # The ChatGPT plan is a claim in the id_token payload (base64url JSON).
  claims=$(jq -r '.tokens.id_token // empty' "$auth" 2>/dev/null | cut -d. -f2 | tr '_-' '/+')
  while [ $(( ${#claims} % 4 )) -ne 0 ]; do claims="$claims="; done
  printf '%s' "$claims" | base64 -d 2>/dev/null | jq -r '
    (."https://api.openai.com/auth".chatgpt_plan_type // "free") | ascii_downcase
    | if . == "free" or . == "" then "free" else "paid" end' 2>/dev/null || echo free
}

case "${1:-show}" in
  show) show ;;
  detect)
    # OpenCode Console and Antigravity expose no plan locally.
    detected=$(jq -n --arg claude "$(detect_claude)" --arg codex "$(detect_codex)" \
      '{claude:$claude, opencode:"free", codex:$codex, antigravity:"free"}')
    tmp=$(mktemp)
    jq --argjson detected "$detected" '.plans = ($detected + (.planOverrides // {}))' "$MODELS" >"$tmp"
    mv "$tmp" "$MODELS"
    chmod 644 "$MODELS"
    show
    node "$ROOT/scripts/render.mjs"
    ;;
  *) printf 'nex plans: unknown subcommand: %s\n' "$1" >&2; exit 2 ;;
esac
