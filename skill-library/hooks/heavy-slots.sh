#!/usr/bin/env bash
# Lets at most HEAVY_SLOTS test, typecheck and build commands run at once on this machine, across all sessions.
# "acquire" runs before a Bash call and waits for a free slot. "release" runs after it. HEAVY_SLOTS=0 turns it off.
set -uo pipefail

SLOT_COUNT="${HEAVY_SLOTS:-2}"
SLOTS_DIR="${HEAVY_SLOTS_DIR:-$HOME/.claude/heavy-slots}"
LEASE_SECONDS="${HEAVY_LEASE_SECONDS:-3600}"
MAX_WAIT_SECONDS="${HEAVY_MAX_WAIT_SECONDS:-1500}"
POLL_SECONDS=3
RESERVED_CORES=2

COMMAND_START='(^|[;&|(][[:space:]]*|(npx|bunx|pnpm|yarn|bun|exec|dlx|run|-m)[[:space:]]+|node_modules/\.bin/)'
HEAVY_PATTERN="${COMMAND_START}(jest|vitest|pytest|tsc|vue-tsc|svelte-check|xcodebuild|mvn|gradlew?|\./gradlew)([[:space:]]|\$)"
HEAVY_PATTERN+="|${COMMAND_START}(playwright[[:space:]]+test|go[[:space:]]+(test|build)|cargo[[:space:]]+(test|build|clippy))"
HEAVY_PATTERN+="|${COMMAND_START}(next|vite|nuxt|astro|remix|medusa)[[:space:]]+build|${COMMAND_START}(turbo|nx)[[:space:]]+run"
HEAVY_PATTERN+="|(^|[;&|(][[:space:]]*)(npm|pnpm|yarn|bun)[[:space:]]+(run[[:space:]]+)?(test|build|typecheck|check|e2e)([:a-z-]*)([[:space:]]|\$)"
RUNNER_PATTERN="${COMMAND_START}(jest|vitest)([[:space:]]|\$)"
WORKER_FLAG_PATTERN='--maxWorkers|--max-workers|--runInBand|(^|[[:space:]])-i([[:space:]]|$)|--pool|--no-file-parallelism|--threads'

mode="${1:-}"
input="$(cat)"
[ "$SLOT_COUNT" -gt 0 ] 2> /dev/null || exit 0
command -v jq > /dev/null || exit 0

tool_use_id="$(printf '%s' "$input" | jq -r '.tool_use_id // empty')"
[ -n "$tool_use_id" ] || exit 0
mkdir -p "$SLOTS_DIR"

release() {
  for slot in "$SLOTS_DIR"/slot-*; do
    [ -f "$slot/owner" ] || continue
    [ "$(head -n 1 "$slot/owner")" = "$tool_use_id" ] && rm -rf "$slot"
  done
}

is_stale() {
  local started
  started="$(stat -f %m "$1" 2> /dev/null || stat -c %Y "$1" 2> /dev/null)" || return 1
  [ $(($(date +%s) - started)) -gt "$LEASE_SECONDS" ]
}

try_take_slot() {
  local slot index
  for index in $(seq 1 "$SLOT_COUNT"); do
    slot="$SLOTS_DIR/slot-$index"
    if mkdir "$slot" 2> /dev/null; then
      printf '%s\n' "$tool_use_id" > "$slot/owner"
      return 0
    fi
    is_stale "$slot" && rm -rf "$slot"
  done
  return 1
}

cap_workers() {
  local cores workers
  cores="$(sysctl -n hw.ncpu 2> /dev/null || nproc 2> /dev/null || echo 4)"
  workers=$(((cores - RESERVED_CORES) / SLOT_COUNT))
  [ "$workers" -lt 1 ] && workers=1
  printf '%s' "$1" | sed -E "s#${COMMAND_START}(jest|vitest([[:space:]]+(run|watch|related|bench))?)([[:space:]]|\$)#\1\3 --maxWorkers=$workers\6#"
}

if [ "$mode" = "release" ]; then
  release
  exit 0
fi
[ "$mode" = "acquire" ] || exit 0

command_text="$(printf '%s' "$input" | jq -r '.tool_input.command // empty')"
printf '%s' "$command_text" | grep -Eq "$HEAVY_PATTERN" || exit 0

waited=0
until try_take_slot; do
  [ "$waited" -ge "$MAX_WAIT_SECONDS" ] && break
  sleep "$POLL_SECONDS"
  waited=$((waited + POLL_SECONDS))
done

if printf '%s' "$command_text" | grep -Eq "$RUNNER_PATTERN" && ! printf '%s' "$command_text" | grep -Eq -- "$WORKER_FLAG_PATTERN"; then
  printf '%s' "$input" | jq --arg command "$(cap_workers "$command_text")" \
    '{hookSpecificOutput: {hookEventName: "PreToolUse", updatedInput: (.tool_input + {command: $command})}}'
fi
exit 0
