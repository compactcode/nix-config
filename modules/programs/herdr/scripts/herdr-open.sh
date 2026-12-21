#!/usr/bin/env bash
# herdr-open.sh — focus the workspace for a dir, or seed one if absent,
# starting the herdr server first if it isn't running. Shared by
# herdr-attach.sh, herdr-pick.sh and the walker project picker.
# the server starts from a clean login env: panes inherit it, not the caller's.
#
# Usage: herdr-open.sh [project-dir]   (defaults to $PWD)
set -euo pipefail

DIR=$(cd "${1:-$PWD}" && pwd)
LABEL=$(basename "$DIR")
SCRIPTS=$(cd "$(dirname "$0")" && pwd)

running() { herdr workspace list >/dev/null 2>&1; }

# start a persistent server so socket calls work
if ! running; then
  nohup env -i HOME="$HOME" USER="$USER" LOGNAME="${LOGNAME:-$USER}" \
    TERM="${TERM:-xterm-256color}" SHELL="$SHELL" \
    "$SHELL" -lc 'cd ~ && exec herdr server' >/dev/null 2>&1 &
  disown 2>/dev/null || true
  for _ in $(seq 1 50); do
    running && break
    sleep 0.1
  done
  running || { echo "herdr-open: herdr server did not come up" >&2; exit 1; }
fi

WS_ID=$(herdr workspace list \
  | jq -r --arg l "$LABEL" '[.result.workspaces[] | select(.label == $l) | .workspace_id] | first // empty')
if [ -n "$WS_ID" ]; then
  herdr workspace focus "$WS_ID" >/dev/null
else
  "$SCRIPTS/herdr-seed.sh" "$DIR" >/dev/null
fi
