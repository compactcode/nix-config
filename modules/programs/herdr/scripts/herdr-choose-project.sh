#!/usr/bin/env bash
# herdr-choose-project.sh — pick a project dir with zoxide/fzf and print it.
# Exits 1 with no output if the pick is cancelled or empty.
set -euo pipefail

list=$(zoxide query -l 2>/dev/null || true)
# scope to project dirs when XDG_PROJECTS_DIR is set (fall back to all)
if [ -n "${XDG_PROJECTS_DIR:-}" ]; then
  filtered=$(printf '%s\n' "$list" | grep -F "$XDG_PROJECTS_DIR" || true)
  [ -n "$filtered" ] && list=$filtered
fi

dir=$(printf '%s\n' "$list" | fzf --prompt="workspace> " --height=100%) || exit 1
[ -n "$dir" ] || exit 1
printf '%s\n' "$dir"
