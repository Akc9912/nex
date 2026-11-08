#!/usr/bin/env bash
# Hook adapter for tools whose hook payloads differ from Claude Code's.
# Reads the tool's native JSON on stdin, runs the shared hook with the
# Claude-style payload it expects, and answers in the tool's native format.
#
# Usage: adapt.sh <codex|cursor|copilot|antigravity> <session-start|pre-shell|post-edit|stop|session-end>
#
# Copilot denies a tool call when a preToolUse hook exits non-zero, so every
# path here exits 0 unless the tool's contract says exit 2 means "block".
# shellcheck disable=SC2016  # $m in the jq filters is a jq variable
set -o pipefail
# shellcheck source=_lib.sh
source "$(dirname "$0")/_lib.sh"
HOOKS="$(cd "$(dirname "$0")" && pwd)"

tool="${1:-}"
event="${2:-}"
case "$tool" in
  codex|cursor|copilot|antigravity) ;;
  *) printf 'nex adapt: unknown tool: %s\n' "$tool" >&2; exit 0 ;;
esac
payload=$(cat 2>/dev/null || true)
field() { hook_field "$payload" "$1"; }

cwd=$(field '.cwd // .toolCall.args.Cwd // .workspace_roots[0] // .workspacePaths[0]')
[ -n "$cwd" ] || cwd="${CURSOR_PROJECT_DIR:-$PWD}"

# Copilot's native toolArgs may arrive as a JSON string; the snake_case alias
# and Codex use tool_input.
tool_args=$(field '(.toolArgs | if type == "string" then (try fromjson catch {}) else . end) // .tool_input // .toolCall.args | tojson')
[ -n "$tool_args" ] || tool_args='{}'

out="" err="" code=0
run_hook() {
  # run_hook <script> <json payload>; sets out, err, code
  local errf
  errf=$(mktemp)
  out=$(printf '%s' "$2" | NEX_HOOK_TOOL="$tool" NEX_CWD="$cwd" "$HOOKS/$1" 2>"$errf")
  code=$?
  err=$(cat "$errf")
  rm -f "$errf"
}

# json <jq filter> <message>: build output with the message as $m. Without jq
# the shared hooks cannot read payloads either, so there is nothing to report.
json() {
  have jq || { printf '{}\n'; return 0; }
  jq -cn --arg m "$2" "$1"
}

case "$event" in
  session-start)
    run_hook session-start.sh "$(jq -cn --arg cwd "$cwd" '{cwd:$cwd}' 2>/dev/null)"
    case "$tool" in
      codex) printf '%s\n' "$out" ;;
      cursor) json '{additional_context:$m}' "$out" ;;
      copilot) json '{additionalContext:$m}' "$out" ;;
      antigravity) json '{injectSteps:[{systemMessage:{systemMessage:$m}}]}' "$out" ;;
    esac
    ;;

  pre-shell)
    cmd=$(field '.command // .toolCall.args.CommandLine')
    [ -n "$cmd" ] || cmd=$(hook_field "$tool_args" '.command')
    reason=""
    if [ -n "$cmd" ]; then
      shell_payload=$(jq -cn --arg cmd "$cmd" --arg cwd "$cwd" '{tool_input:{command:$cmd}, cwd:$cwd}')
      run_hook guard-destructive.sh "$shell_payload"
      [ "$code" = 2 ] && reason="${err:-Blocked by the nex destructive-command guard.}"
      if [ -z "$reason" ] && printf '%s' "$cmd" | grep -Eq '(^|[^[:alnum:]_-])git[[:space:]]+commit([^[:alnum:]_-]|$)'; then
        run_hook pre-commit.sh "$shell_payload"
        [ "$code" = 0 ] || reason="${err:-Blocked by the nex pre-commit checks.}"
      fi
    fi
    if [ -n "$reason" ]; then
      case "$tool" in
        codex) printf '%s\n' "$reason" >&2; exit 2 ;;
        cursor) json '{permission:"deny", user_message:$m, agent_message:$m}' "$reason" ;;
        copilot) json '{permissionDecision:"deny", permissionDecisionReason:$m}' "$reason" ;;
        antigravity) json '{decision:"deny", reason:$m}' "$reason" ;;
      esac
    else
      case "$tool" in
        cursor) printf '{"permission":"allow"}\n' ;;
        copilot) printf '{}\n' ;;
        antigravity) printf '{"decision":"allow"}\n' ;;
      esac
    fi
    ;;

  post-edit)
    files=()
    if [ "$tool" = codex ]; then
      # apply_patch sends the patch text; its file headers name the paths.
      while IFS= read -r path; do
        [ -n "$path" ] && files+=("$path")
      done < <(hook_field "$tool_args" '.command' | sed -n -E 's/^\*\*\* (Add|Update) File: (.*)$/\2/p')
    else
      path=$(field '.file_path')
      [ -n "$path" ] || path=$(hook_field "$tool_args" '.path // .file_path // .TargetFile')
      [ -n "$path" ] && files+=("$path")
    fi
    report=""
    for path in ${files[@]+"${files[@]}"}; do
      case "$path" in /*) ;; *) path="$cwd/$path" ;; esac
      run_hook post-edit.sh "$(jq -cn --arg f "$path" --arg cwd "$cwd" '{tool_input:{file_path:$f}, cwd:$cwd}')"
      [ "$code" = 2 ] && report+="$err"$'\n'
    done
    # Cursor and Antigravity ignore post-edit output; post-edit.sh logs failures.
    case "$tool" in
      codex) [ -n "$report" ] && { printf '%s' "$report" >&2; exit 2; } ;;
      copilot) if [ -n "$report" ]; then json '{additionalContext:$m}' "$report"; else printf '{}\n'; fi ;;
      antigravity) printf '{}\n' ;;
    esac
    ;;

  stop)
    case "$tool" in
      cursor) [ "$(field '.loop_count')" -gt 0 ] 2>/dev/null && active=true ;;
      antigravity)
        # Antigravity sends no stop_hook_active flag. Block at most once in a
        # row per conversation by remembering the last block.
        conversation=$(field '.conversationId' | tr -c 'A-Za-z0-9_-' '_' | cut -c1-64)
        marker="$STATE_DIR/stop-antigravity-${conversation:-unknown}"
        if [ -f "$marker" ]; then active=true; rm -f "$marker"; fi
        ;;
      *) active=$(field '.stop_hook_active') ;;
    esac
    run_hook task-verify.sh "$(jq -cn --arg cwd "$cwd" --arg active "${active:-false}" '{cwd:$cwd, stop_hook_active:($active == "true")}')"
    if [ "$code" = 2 ]; then
      case "$tool" in
        codex) printf '%s\n' "$err" >&2; exit 2 ;;
        cursor) json '{followup_message:$m}' "$err" ;;
        copilot) json '{decision:"block", reason:$m}' "$err" ;;
        antigravity) touch "$marker"; json '{decision:"continue", reason:$m}' "$err" ;;
      esac
    else
      [ "$tool" = codex ] || printf '{}\n'
    fi
    ;;

  session-end)
    session_id=$(field '.session_id // .sessionId // .conversation_id // .conversationId')
    # No transcript_path: session-end.sh would parse it as a Claude transcript.
    run_hook session-end.sh "$(jq -cn --arg tool "$tool" --arg id "$session_id" --arg cwd "$cwd" --arg reason "$(field '.reason')" \
      '{tool:$tool, session_id:$id, cwd:$cwd, reason:$reason}')"
    ;;

  *) printf 'nex adapt: unknown event: %s\n' "$event" >&2 ;;
esac
exit 0
