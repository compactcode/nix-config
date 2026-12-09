#!/usr/bin/env bash
# herdr-next-done.sh — focus the done agent that finished first. Focusing marks
# it seen (no longer done), so repeated presses walk through the rest.
set -euo pipefail

PANE=$(herdr agent list \
  | jq -r '[.result.agents[] | select(.agent_status == "done")] | sort_by(.completion_seq) | first | .pane_id // empty')
if [ -n "$PANE" ]; then herdr agent focus "$PANE" >/dev/null; fi
