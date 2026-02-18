#!/usr/bin/env bash
# Tator run script - start uvicorn backend and ybat-master frontend server

set -e

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$REPO_ROOT"

# Verify installation
if [[ ! -d Tator/.venv ]]; then
    echo "Error: Tator not installed. Run ./install.sh first."
    exit 1
fi

# Verify ybat-master exists
if [[ ! -d Tator/ybat-master ]]; then
    echo "Error: Tator/ybat-master not found."
    exit 1
fi

BACKEND_PORT=8000
FRONTEND_PORT=8080

# Start HTTP server for ybat-master frontend in background using uv run
echo "Starting ybat-master frontend server on port $FRONTEND_PORT..."
cd Tator/ybat-master
uv run --python "$REPO_ROOT/Tator/.venv/bin/python" -m http.server "$FRONTEND_PORT" > /dev/null 2>&1 &
FRONTEND_PID=$!
cd "$REPO_ROOT"

# Cleanup function
cleanup() {
    echo ""
    echo "Stopping servers..."
    kill $FRONTEND_PID 2>/dev/null || true
    exit 0
}
trap cleanup SIGINT SIGTERM

echo "Frontend UI: http://localhost:$FRONTEND_PORT/ybat.html"
echo "Backend API: http://localhost:$BACKEND_PORT"
echo "Press Ctrl+C to stop all servers"
echo ""

# Start uvicorn backend in foreground using uv run with explicit Python path
cd Tator && uv run --python .venv/bin/python python -m uvicorn app:app --host 0.0.0.0 --port "$BACKEND_PORT"
