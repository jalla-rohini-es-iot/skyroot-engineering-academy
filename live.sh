#!/usr/bin/env bash
# live.sh - keeps the Skyroot Academy app + public tunnel running and tells you the current URL.
#
#   bash live.sh status     show what is up and what the current public URL is
#   bash live.sh start      start anything that is down, then print the URL
#   bash live.sh restart    restart the tunnel to get a fresh URL (app keeps running)
#   bash live.sh url        print just the working public URL
#
# Nothing here touches your data: the database lives in server/data/academy.db and is never deleted.

set -u
ROOT="$(cd "$(dirname "$0")" && pwd)"
RUN="$ROOT/.run"
APP_LOG="$RUN/app.log"
TUNNEL_LOG="$RUN/tunnel.log"
URL_FILE="$ROOT/LIVE_URL.txt"
CF=/tmp/cloudflared
PORT=4000
mkdir -p "$RUN"

green() { printf '\033[32m%s\033[0m' "$1"; }
red()   { printf '\033[31m%s\033[0m' "$1"; }
dim()   { printf '\033[2m%s\033[0m' "$1"; }

app_ok() { curl -s -m 5 -o /dev/null "http://localhost:$PORT/api/health"; }

ensure_app() {
  if app_ok; then echo "  app:      $(green 'running') on port $PORT"; return 0; fi
  echo "  app:      $(red 'down') - starting it"
  cd "$ROOT/server" || return 1
  PORT=$PORT setsid nohup node index.js >>"$APP_LOG" 2>&1 < /dev/null &
  cd "$ROOT" || return 1
  for _ in $(seq 1 20); do sleep 1; app_ok && { echo "  app:      $(green 'running') on port $PORT"; return 0; }; done
  echo "  app:      $(red 'failed to start') - see $APP_LOG"; return 1
}

current_url() { [ -f "$URL_FILE" ] && head -1 "$URL_FILE" || echo ""; }

url_ok() {
  local u="$1"
  [ -z "$u" ] && return 1
  [ "$(curl -s -m 12 -o /dev/null -w '%{http_code}' "$u/api/health")" = "200" ]
}

tunnel_running() { pgrep -f 'cloudflared tunnel' >/dev/null; }

start_tunnel() {
  # cloudflared quick tunnels are rate limited per IP; retry, then fall back to localhost.run.
  for attempt in 1 2 3 4 5; do
    echo "  tunnel:   requesting a trycloudflare URL (attempt $attempt)"
    : > "$TUNNEL_LOG"
    setsid nohup "$CF" tunnel --url "http://localhost:$PORT" --no-autoupdate --protocol http2 --metrics 127.0.0.1:0 \
      >>"$TUNNEL_LOG" 2>&1 < /dev/null &
    for _ in $(seq 1 25); do
      sleep 2
      local u
      u=$(grep -oE 'https://[a-z0-9-]+\.trycloudflare\.com' "$TUNNEL_LOG" | head -1)
      if [ -n "$u" ]; then
        # New quick tunnels need 20-60 s of DNS + edge propagation before they answer.
        echo "$u" > "$URL_FILE"
        for _ in $(seq 1 15); do
          sleep 4
          if url_ok "$u"; then echo "  tunnel:   $(green 'running')  $u"; return 0; fi
        done
      fi
      grep -q 'status 429' "$TUNNEL_LOG" && break
    done
    pkill -f 'cloudflared tunnel' >/dev/null 2>&1
    sleep 20
  done

  echo "  tunnel:   trycloudflare is rate limiting this machine; using localhost.run instead"
  : > "$RUN/lhr.log"
  setsid nohup ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ServerAliveInterval=30 \
    -R 80:localhost:$PORT nokey@localhost.run >>"$RUN/lhr.log" 2>&1 < /dev/null &
  for _ in $(seq 1 20); do
    sleep 2
    local u
    u=$(grep -oE 'https://[a-z0-9]+\.app\.lhr\.life' "$RUN/lhr.log" | head -1)
    if [ -n "$u" ]; then
      echo "$u" > "$URL_FILE"
      for _ in $(seq 1 12); do
        sleep 4
        url_ok "$u" && { echo "  tunnel:   $(green 'running (backup provider)')  $u"; return 0; }
      done
    fi
  done
  echo "  tunnel:   $(red 'could not open a tunnel') - see $TUNNEL_LOG and $RUN/lhr.log"
  return 1
}

kill_tunnels() { pkill -f 'cloudflared tunnel' >/dev/null 2>&1; pkill -f 'nokey@localhost.run' >/dev/null 2>&1; sleep 2; }

case "${1:-start}" in
  status)
    echo "Skyroot Engineering Academy - live status"
    app_ok && echo "  app:      $(green 'running') on port $PORT" || echo "  app:      $(red 'down')"
    u=$(current_url)
    if url_ok "$u"; then echo "  tunnel:   $(green 'running')"; echo "  URL:      $u"
    else echo "  tunnel:   $(red 'not working')"; [ -n "$u" ] && echo "  stale URL: $u"; fi
    ;;
  url)
    u=$(current_url)
    if url_ok "$u"; then echo "$u"; else echo "No working URL right now. Run: bash live.sh start"; exit 1; fi
    ;;
  restart)
    echo "Restarting the tunnel (your app and data stay untouched)"
    kill_tunnels
    ensure_app && start_tunnel
    ;;
  start|"")
    echo "Starting the academy"
    ensure_app || exit 1
    if tunnel_running && url_ok "$(current_url)"; then
      echo "  tunnel:   $(green 'already running')  $(current_url)"
    else
      kill_tunnels
      start_tunnel || exit 1
    fi
    echo
    echo "  Open:     $(current_url)"
    ;;
  *)
    echo "Usage: bash live.sh [status|start|restart|url]"; exit 1;;
esac
