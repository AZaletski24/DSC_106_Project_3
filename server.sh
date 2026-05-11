#!/usr/bin/env bash
# Usage:
#   ./server.sh start [port]   — start dev server (default port 8080)
#   ./server.sh stop  [port]   — kill server on that port (or all common ports)
#   ./server.sh restart [port] — stop then start
#   ./server.sh status         — show what's currently listening

DEFAULT_PORT=8080
COMMON_PORTS=(3000 5000 5173 8000 8080 8888)

CMD=${1:-start}
PORT=${2:-$DEFAULT_PORT}

kill_port() {
  local p=$1
  local pids
  pids=$(lsof -ti :"$p" 2>/dev/null)
  if [ -n "$pids" ]; then
    kill $pids 2>/dev/null && echo "  Killed port $p (PID $pids)"
  fi
}

case "$CMD" in

  start)
    kill_port "$PORT"
    python3 -m http.server "$PORT" &
    sleep 0.4
    echo "Server running at http://localhost:$PORT"
    open "http://localhost:$PORT"
    ;;

  stop)
    if [ -n "${2:-}" ]; then
      # Specific port given
      kill_port "$PORT"
    else
      # No port — kill all common dev ports
      for p in "${COMMON_PORTS[@]}"; do kill_port "$p"; done
    fi
    echo "Done"
    ;;

  restart)
    kill_port "$PORT"
    sleep 0.3
    python3 -m http.server "$PORT" &
    sleep 0.4
    echo "Server restarted at http://localhost:$PORT"
    open "http://localhost:$PORT"
    ;;

  status)
    echo "Listening ports:"
    found=0
    for p in "${COMMON_PORTS[@]}"; do
      pids=$(lsof -ti :"$p" 2>/dev/null)
      if [ -n "$pids" ]; then
        echo "  port $p  →  PID $pids"
        found=1
      fi
    done
    if [ $found -eq 0 ]; then echo "  (none)"; fi
    ;;

  *)
    echo "Usage: $0 {start|stop|restart|status} [port]"
    exit 1
    ;;

esac
