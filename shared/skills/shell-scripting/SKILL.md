---
name: shell-scripting
description: Use when writing or changing Bash or POSIX shell scripts, hooks, installers, or CI shell steps, especially scripts that must run on Linux, macOS, and WSL.
---

# Shell scripting

Shell scripts fail silently and differently on each platform. Make failures
loud, quote everything, and test on the oldest shell you support.

## Header

```bash
#!/usr/bin/env bash
# One line: what this script does.
set -euo pipefail
```

Use `set -uo pipefail` without `-e` only when the script handles each exit
status itself (as nex hooks do), and then check every command that matters.

## Correctness

- Quote every expansion: `"$var"`, `"$@"`, `"$(cmd)"`. Unquoted variables split
  on spaces and expand globs.
- Use `[ ]` or `[[ ]]` consistently with the file; compare strings with `=`,
  numbers with `-eq`/`-gt`.
- Read lines safely: `while IFS= read -r line; do ...; done < file`.
- Build commands as arrays, not strings: `args=(--flag "$value"); cmd "${args[@]}"`.
- Under `set -u`, expand a possibly empty array as `${arr[@]+"${arr[@]}"}`.
- Temporary files: `tmp=$(mktemp)` plus `trap 'rm -f "$tmp"' EXIT`.
- Validate inputs and paths at the top; refuse empty or `/` targets before any
  `rm -rf`.
- Errors go to stderr (`>&2`) with a clear prefix, and the script exits
  non-zero.
- Parse JSON with `jq`, not `grep`/`sed`.

## Portability (Linux, macOS Bash 3.2, WSL)

- No Bash 4+ features: `mapfile`/`readarray`, `declare -A`, `${var,,}`, `|&`.
- No GNU-only flags: `sed -i` (use a temp file), `stat -c`, `date -d`, `date -I`,
  `readlink -f`, `xargs -r`, `grep -P`. Use `wc -c <file` for sizes.
- `timeout`, `sha256sum`, and `flock` may be missing on macOS; fall back
  (`gtimeout`, `shasum -a 256`) or degrade gracefully. In nex, use the helpers in
  `shared/hooks/_lib.sh`.
- `base64 -d` and `mktemp` differ slightly; test both platforms.
- `#!/bin/sh` scripts must stay POSIX: no arrays, `[[`, or `local` assumptions.

## Verify

```bash
bash -n script.sh                       # syntax
shellcheck -x --severity=warning script.sh
```

Then run it: with normal input, empty input, a path with spaces, and a missing
dependency. In nex, CI also runs the hook tests under macOS `/bin/bash` 3.2.
