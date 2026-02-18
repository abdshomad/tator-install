#!/usr/bin/env bash
# Tator start script - start uvicorn backend in background

set -e

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$REPO_ROOT"

PID_FILE="$REPO_ROOT/var/tator.pid"
LOG_FILE="$REPO_ROOT/var/tator.log"
PORT=8000

# Verify installation
if [[ ! -d Tator/.venv ]]; then
    echo "Error: Tator not installed. Run ./install.sh first."
    exit 1
fi

# Check if already running
if [[ -f "$PID_FILE" ]]; then
    OLD_PID=$(cat "$PID_FILE")
    if kill -0 "$OLD_PID" 2>/dev/null; then
        echo "Tator is already running (PID $OLD_PID). Use ./stop.sh to stop it first."
        exit 1
    else
        rm -f "$PID_FILE"
    fi
fi

# Check port in use
if command -v lsof &>/dev/null && lsof -i ":$PORT" &>/dev/null; then
    echo "Error: Port $PORT is already in use. Stop the conflicting process or choose another port."
    exit 1
fi

# Create var directory
mkdir -p "$REPO_ROOT/var"

# Start uvicorn in background (exec so we get uvicorn's PID for stop)
# Use explicit Python path to ensure we use the venv with installed dependencies
(cd Tator && exec uv run --python .venv/bin/python python -m uvicorn app:app --host 0.0.0.0 --port "$PORT" >> "$LOG_FILE" 2>&1) &
PID=$!

echo "$PID" > "$PID_FILE"
echo "Tator started (PID $PID). UI: http://localhost:$PORT"
