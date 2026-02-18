#!/usr/bin/env bash
# Tator stop script - stop uvicorn backend gracefully

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PID_FILE="$REPO_ROOT/var/tator.pid"

if [[ ! -f "$PID_FILE" ]]; then
    echo "Tator was not running (no PID file)."
    exit 0
fi

PID=$(cat "$PID_FILE")

if ! kill -0 "$PID" 2>/dev/null; then
    echo "Tator was not running (stale PID file removed)."
    rm -f "$PID_FILE"
    exit 0
fi

echo "Stopping Tator (PID $PID)..."
kill -TERM "$PID" 2>/dev/null || true

# Wait up to 10 seconds for graceful shutdown
for _ in $(seq 1 10); do
    if ! kill -0 "$PID" 2>/dev/null; then
        break
    fi
    sleep 1
done

# Force kill if still running
if kill -0 "$PID" 2>/dev/null; then
    echo "Force stopping Tator (PID $PID)..."
    kill -KILL "$PID" 2>/dev/null || true
    sleep 1
fi

rm -f "$PID_FILE"
echo "Tator stopped."
