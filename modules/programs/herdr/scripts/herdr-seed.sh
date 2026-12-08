#!/usr/bin/env bash
# herdr-seed.sh — seed a herdr workspace for a project, basic or devenv:
#   basic:  editor(nvim) · shell · git(lazygit) · ai(claude-gh)
#   devenv: editor · shell · processes(devenv up) · git · ai
#   (processes only when the project defines processes or services)
#
# Usage: herdr-seed.sh [project-dir] (default $PWD). Needs a running herdr.
set -euo pipefail

PROJECT_DIR=$(cd "${1:-$PWD}" && pwd)
LABEL=$(basename "$PROJECT_DIR")

# services add processes, so this covers both
has_processes() {
  (cd "$1" && devenv eval processes 2>/dev/null) \
    | jq -e '.processes | length > 0' >/dev/null 2>&1
}

# tabs as "label|command" (empty = plain shell); devenv tabs load direnv
de() { echo "eval \"\$(direnv export zsh)\" && $1"; }
if [ -f "$PROJECT_DIR/devenv.nix" ]; then
  session=devenv
  tabs=("editor|$(de nvim)" "shell|")
  has_processes "$PROJECT_DIR" && tabs+=("processes|$(de 'devenv up')")
  tabs+=("git|$(de lazygit)" "ai|$(de claude-gh)")
else
  session=basic
  tabs=("editor|nvim" "shell|" "git|lazygit" "ai|claude-gh")
fi

# wait until a new pane's shell has painted its prompt; pane run keystrokes sent
# before the shell is ready are silently dropped
wait_pane() {
  for _ in $(seq 1 50); do
    [ -n "$(herdr pane read "$1" --source visible --lines 3 2>/dev/null)" ] && return 0
    sleep 0.1
  done
}

run_in() {
  [ -n "$2" ] || return 0
  wait_pane "$1"
  herdr pane run "$1" "$2"
}

# the workspace comes with a first tab, which becomes the first spec
ws=$(herdr workspace create --cwd "$PROJECT_DIR" --label "$LABEL" --focus)
WS_ID=$(jq -r '.result.workspace.workspace_id' <<<"$ws")
TAB1=$(jq -r '.result.tab.tab_id' <<<"$ws")
herdr tab rename "$TAB1" "${tabs[0]%%|*}" >/dev/null
run_in "$(jq -r '.result.root_pane.pane_id' <<<"$ws")" "${tabs[0]#*|}"

for spec in "${tabs[@]:1}"; do
  pane=$(herdr tab create --workspace "$WS_ID" --cwd "$PROJECT_DIR" --label "${spec%%|*}" --focus \
    | jq -r '.result.root_pane.pane_id')
  run_in "$pane" "${spec#*|}"
done

herdr tab focus "$TAB1" >/dev/null 2>&1 || true  # land back on the first tab
echo "herdr-seed: seeded $session workspace '$LABEL' ($WS_ID)"
