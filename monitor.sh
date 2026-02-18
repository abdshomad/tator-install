#!/usr/bin/env bash
# Tator monitor script - check status, optionally tail logs

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PID_FILE="$REPO_ROOT/var/tator.pid"
LOG_FILE="$REPO_ROOT/var/tator.log"
PORT=8000

usage() {
    echo "Usage: $0 [--follow] [--gpu]"
    echo "  --follow  Tail tator.log (default: show status only)"
    echo "  --gpu     Show nvidia-smi output"
    exit 0
}

FOLLOW=false
GPU=false
for arg in "$@"; do
    case "$arg" in
        --follow|-f) FOLLOW=true ;;
        --gpu|-g) GPU=true ;;
        -h|--help) usage ;;
    esac
done

if [[ "$FOLLOW" == true ]]; then
    if [[ -f "$LOG_FILE" ]]; then
        tail -f "$LOG_FILE"
    else
        echo "No log file at $LOG_FILE. Start Tator with ./start.sh first."
        exit 1
    fi
    exit 0
fi

# Status
if [[ -f "$PID_FILE" ]]; then
    PID=$(cat "$PID_FILE")
    if kill -0 "$PID" 2>/dev/null; then
        echo "Tator: running (PID $PID)"
        if [[ -d /proc/$PID ]]; then
            START=$(stat -c %Y /proc/$PID 2>/dev/null || true)
            if [[ -n "$START" ]]; then
                UPTIME=$(( $(date +%s) - START ))
                echo "Uptime: $((UPTIME / 60))m $((UPTIME % 60))s"
            fi
        fi
        echo "UI: http://localhost:$PORT"
    else
        echo "Tator: stopped (stale PID file)"
        rm -f "$PID_FILE"
    fi
else
    echo "Tator: stopped (no PID file)"
fi

if [[ "$GPU" == true ]] && command -v nvidia-smi &>/dev/null; then
    echo ""
    nvidia-smi
fi
