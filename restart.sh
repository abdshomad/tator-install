#!/usr/bin/env bash
# Tator restart script - stop then start

set -e

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$REPO_ROOT"

"$REPO_ROOT/stop.sh"
"$REPO_ROOT/start.sh"
echo "Tator restarted."
