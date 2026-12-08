#!/usr/bin/env bash
# herdr-seed.sh — seed a herdr workspace for a project, basic or devenv:
#   basic:  editor(nvim) · shell · git(lazygit) · ai(claude-gh)
#   devenv: editor · shell · processes(devenv up) · git · ai
#   (processes only when the project defines processes or services)
#
# Usage: herdr-seed.sh [project-dir] (default $PWD). Needs a running herdr and jq.
set -euo pipefail

PROJECT_DIR=$(cd "${1:-$PWD}" && pwd)
LABEL=$(basename "$PROJECT_DIR")

command -v jq >/dev/null || { echo "herdr-seed: jq is required" >&2; exit 1; }
if ! herdr workspace list >/dev/null 2>&1; then
  echo "herdr-seed: no running herdr server — start one with \`herdr\` first." >&2
  exit 1
fi

# tab sets as "label|command" (empty = plain shell); devenv tabs load direnv
de() { echo "eval \"\$(direnv export zsh)\" && $1"; }
basic_tabs=(
  "editor|nvim"
  "shell|"
  "git|lazygit"
  "ai|claude-gh"
)
# processes tab only when devenv has something to run (services add processes)
has_processes() {
  (cd "$1" && devenv eval processes 2>/dev/null) \
    | jq -e '.processes | length > 0' >/dev/null 2>&1
}

# devenv projects often have no flake.nix, so also match devenv.nix/yaml/.envrc
is_devenv() {
  local d=$1
  if [ -f "$d/devenv.nix" ] || [ -f "$d/devenv.yaml" ]; then return 0; fi
  if [ -f "$d/.envrc" ] && grep -q devenv "$d/.envrc"; then return 0; fi
  if [ -f "$d/flake.nix" ] && grep -q 'cachix/devenv' "$d/flake.nix"; then return 0; fi
  return 1
}
if is_devenv "$PROJECT_DIR"; then
  session=devenv
  tabs=("editor|$(de nvim)" "shell|")
  has_processes "$PROJECT_DIR" && tabs+=("processes|$(de 'devenv up')")
  tabs+=("git|$(de lazygit)" "ai|$(de claude-gh)")
else
  session=basic
  tabs=("${basic_tabs[@]}")
fi

# first value for a field anywhere in the response JSON (envelope-agnostic)
hid() { jq -r --arg k "$1" '[.. | objects | .[$k]? // empty] | first // empty'; }

# wait until a new pane's shell has painted its prompt; pane run keystrokes sent
# before the shell is ready are silently dropped
wait_pane() {
  local p=$1 _
  for _ in $(seq 1 50); do
    [ -n "$(herdr pane read "$p" --source visible --lines 3 2>/dev/null)" ] && return 0
    sleep 0.1
  done
}

# create the workspace (also yields its first tab + root pane)
ws=$(herdr workspace create --cwd "$PROJECT_DIR" --label "$LABEL" --focus)
WS_ID=$(printf '%s' "$ws" | hid workspace_id)
TAB1=$(printf '%s' "$ws" | hid tab_id)
PANE1=$(printf '%s' "$ws" | hid pane_id)
[ -n "$WS_ID" ] || { echo "herdr-seed: workspace create returned no id: $ws" >&2; exit 1; }

# reuse the workspace's initial tab for the first spec, create the rest
first=1
for spec in "${tabs[@]}"; do
  label=${spec%%|*}
  cmd=${spec#*|}
  if [ "$first" -eq 1 ]; then
    herdr tab rename "$TAB1" "$label" >/dev/null
    pane=$PANE1
    first=0
  else
    created=$(herdr tab create --workspace "$WS_ID" --cwd "$PROJECT_DIR" --label "$label" --focus)
    pane=$(printf '%s' "$created" | hid pane_id)
  fi
  if [ -n "$cmd" ] && [ -n "$pane" ]; then
    wait_pane "$pane"
    herdr pane run "$pane" "$cmd"
  fi
done

herdr tab focus "$TAB1" >/dev/null 2>&1 || true  # land back on the first tab
echo "herdr-seed: seeded $session workspace '$LABEL' ($WS_ID)"
