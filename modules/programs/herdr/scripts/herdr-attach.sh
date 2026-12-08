#!/usr/bin/env bash
# herdr-attach.sh — attach to herdr if it is running, otherwise pick a
# project, open its workspace (starting the server) and attach.
#
# Usage: herdr-attach.sh
set -euo pipefail

SCRIPTS=$(cd "$(dirname "$0")" && pwd)

if [ "${HERDR_ENV:-}" = 1 ]; then
  echo "h: already inside herdr" >&2
  exit 1
fi

if herdr workspace list >/dev/null 2>&1; then
  exec herdr
fi

dir=$("$SCRIPTS/herdr-choose-project.sh") || exit 0
"$SCRIPTS/herdr-open.sh" "$dir"
exec herdr
