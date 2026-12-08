#!/usr/bin/env bash
# herdr-pick.sh — pick a project, then focus-or-create its workspace.
# Meant to run in a temporary herdr pane (a keybind command).
set -euo pipefail

SCRIPTS=$(cd "$(dirname "$0")" && pwd)

dir=$("$SCRIPTS/herdr-choose-project.sh") || exit 0
exec "$SCRIPTS/herdr-open.sh" "$dir"
