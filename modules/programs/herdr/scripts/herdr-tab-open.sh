#!/usr/bin/env bash
# herdr-tab-open.sh — focus-or-create a tab by name in the focused workspace.
#
# Usage: herdr-tab-open.sh <label> [command...]
#   e.g. herdr-tab-open.sh git lazygit
set -euo pipefail

LABEL=$1; shift

# scope to the focused workspace so a "git" tab elsewhere never steals the jump
WS_ID=$(herdr workspace list | jq -r '.result.workspaces[] | select(.focused) | .workspace_id')
TAB_ID=$(herdr tab list --workspace "$WS_ID" \
  | jq -r --arg l "$LABEL" '[.result.tabs[] | select(.label == $l) | .tab_id] | first // empty')

if [ -n "$TAB_ID" ]; then
  herdr tab focus "$TAB_ID"
else
  pane=$(herdr tab create --label "$LABEL" --focus | jq -r '.result.root_pane.pane_id')
  if [ $# -gt 0 ]; then herdr pane run "$pane" "$*"; fi
fi
