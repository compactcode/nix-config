#!/usr/bin/env bash
# herdr-open.sh — focus the workspace for a dir, or seed one if absent,
# starting the herdr server first if it isn't running. Shared by
# herdr-attach.sh, herdr-pick.sh and the walker project picker.
#
# Usage: herdr-open.sh [project-dir]   (defaults to $PWD)
set -euo pipefail

DIR=$(cd "${1:-$PWD}" && pwd)
LABEL=$(basename "$DIR")
SCRIPTS=$(cd "$(dirname "$0")" && pwd)

command -v jq >/dev/null || { echo "herdr-open: jq is required" >&2; exit 1; }

# start a persistent server so socket calls work
if ! herdr workspace list >/dev/null 2>&1; then
  nohup herdr server >/dev/null 2>&1 &
  disown 2>/dev/null || true
  for _ in $(seq 1 50); do
    herdr workspace list >/dev/null 2>&1 && break
    sleep 0.1
  done
  herdr workspace list >/dev/null 2>&1 \
    || { echo "herdr-open: herdr server did not come up" >&2; exit 1; }
fi

# match the workspace by label (only WorkspaceInfo has tab_count)
WS_ID=$(herdr workspace list \
  | jq -r --arg l "$LABEL" '[.. | objects | select(.label==$l and has("tab_count")) | .workspace_id] | first // empty')
if [ -n "$WS_ID" ]; then
  herdr workspace focus "$WS_ID" >/dev/null
else
  "$SCRIPTS/herdr-seed.sh" "$DIR" >/dev/null
fi
