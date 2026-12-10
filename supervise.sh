#!/usr/bin/env bash
# supervise.sh - runs the API so that it can never stay down.
#
# The Node process is restarted automatically if it exits for any reason (crash, OOM,
# an unhandled error, a deploy) and every exit is logged with a timestamp.
#
#   bash supervise.sh          run in the foreground (what a host should use)
#   bash supervise.sh start    detach it into the background and return
#   bash supervise.sh stop     stop the supervisor and the app
#   bash supervise.sh logs     show the last 60 lines
#
# In production (Render/Fly/Railway) the platform does this job itself — they restart a
# crashed process automatically. This script matters for bare VPS use and for local runs.
set -u
ROOT="$(cd "$(dirname "$0")" && pwd)"
RUN="$ROOT/.run"
LOG="$RUN/app.log"
PIDFILE="$RUN/supervisor.pid"
mkdir -p "$RUN"

start_app_loop() {
  cd "$ROOT/server" || exit 1
  local attempt=0
  while true; do
    attempt=$((attempt + 1))
    echo "[$(date -u +%FT%TZ)] starting server (attempt $attempt) pid=$$" | tee -a "$LOG"
    PORT="${PORT:-4000}" node index.js >>"$LOG" 2>&1
    code=$?
    echo "[$(date -u +%FT%TZ)] server exited with code $code; restarting in 2s" | tee -a "$LOG"
    sleep 2
  done
}

case "${1:-run}" in
  run) start_app_loop ;;
  start)
    if [ -f "$PIDFILE" ] && kill -0 "$(cat "$PIDFILE")" 2>/dev/null; then
      echo "supervisor already running (pid $(cat "$PIDFILE"))"; exit 0
    fi
    setsid nohup bash "$ROOT/supervise.sh" run >>"$LOG" 2>&1 < /dev/null &
    echo $! > "$PIDFILE"
    for _ in $(seq 1 20); do
      sleep 1
      curl -s -m 3 -o /dev/null "http://localhost:${PORT:-4000}/api/health" && { echo "app healthy under supervisor (pid $(cat "$PIDFILE"))"; exit 0; }
    done
    echo "app did not become healthy — check $LOG"; exit 1
    ;;
  stop)
    if [ -f "$PIDFILE" ]; then
      kill "$(cat "$PIDFILE")" 2>/dev/null
      rm -f "$PIDFILE"
    fi
    pkill -f "node index.js" 2>/dev/null
    echo "stopped";;
  logs) tail -n 60 "$LOG" ;;
  *) echo "Usage: bash supervise.sh [run|start|stop|logs]"; exit 1;;
esac
