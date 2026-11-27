#!/usr/bin/env bash
# Run long commands as tracked jobs instead of hand-made background shells + polling loops.
#
#   job.sh start <name> -- <cmd...>   run cmd in its own session; returns immediately
#   job.sh wait  <name> [timeout_s]   block until the job exits (default 900s); prints log tail
#   job.sh tail  <name> [lines]       show the last lines of a job's log
#   job.sh ls                         list jobs and their state
#   job.sh kill  <name>               stop the job's whole process group
#   job.sh clean                      delete finished jobs and their logs
#
# Each job writes .jobs/<name>.log, .jobs/<name>.pid and .jobs/<name>.exit (exit code).
# The log ends with "DONE rc=<n>" when the command finishes.
set -uo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
JOBS="$ROOT/.jobs"
mkdir -p "$JOBS"

cmd="${1:?usage: job.sh start|wait|tail|ls|kill|clean ...}"; shift || true

state_of() { # name -> running | done:<rc> | lost | unknown
  local n="$1"
  if [ -f "$JOBS/$n.exit" ]; then echo "done:$(cat "$JOBS/$n.exit")"
  elif [ -f "$JOBS/$n.pid" ] && kill -0 "$(cat "$JOBS/$n.pid")" 2>/dev/null; then echo running
  elif [ -f "$JOBS/$n.pid" ]; then echo lost
  else echo unknown; fi
}

case "$cmd" in
  start)
    name="${1:?job name required}"; shift
    [ "${1:-}" = "--" ] && shift
    [ "$(state_of "$name")" = running ] && { echo "job '$name' is already running" >&2; exit 1; }
    rm -f "$JOBS/$name.exit"
    export JOB_EXIT="$JOBS/$name.exit"
    # setsid gives the job its own process group, so 'kill' can stop everything it started.
    setsid bash -c '"$@"; rc=$?; echo "$rc" > "$JOB_EXIT"; echo "DONE rc=$rc"' _ "$@" \
      > "$JOBS/$name.log" 2>&1 < /dev/null &
    echo $! > "$JOBS/$name.pid"
    echo "started job '$name' (pid $(cat "$JOBS/$name.pid")); log: $JOBS/$name.log"
    ;;
  wait)
    name="${1:?job name required}"; timeout_s="${2:-900}"
    waited=0
    while [ "$(state_of "$name")" = running ] && [ "$waited" -lt "$timeout_s" ]; do
      sleep 2; waited=$((waited + 2))
    done
    st="$(state_of "$name")"
    tail -n 25 "$JOBS/$name.log" 2>/dev/null
    echo "--- job '$name': $st"
    case "$st" in done:0) exit 0 ;; done:*) exit "${st#done:}" ;; running) echo "still running after ${timeout_s}s"; exit 124 ;; *) exit 1 ;; esac
    ;;
  tail)
    name="${1:?job name required}"; tail -n "${2:-40}" "$JOBS/$name.log"
    ;;
  clean)
    shopt -s nullglob
    for p in "$JOBS"/*.pid; do
      n="$(basename "$p" .pid)"
      [ "$(state_of "$n")" = running ] && continue
      rm -f "$JOBS/$n.pid" "$JOBS/$n.exit" "$JOBS/$n.log"
    done
    rm -f "$JOBS"/verify-*.log "$JOBS"/new-app-*.log "$JOBS"/ng-build-*.log
    echo "removed finished jobs"
    ;;
  ls)
    shopt -s nullglob
    for p in "$JOBS"/*.pid; do
      n="$(basename "$p" .pid)"; printf '%-28s %s\n' "$n" "$(state_of "$n")"
    done
    ;;
  kill)
    name="${1:?job name required}"; pid="$(cat "$JOBS/$name.pid" 2>/dev/null || true)"
    if [ -n "$pid" ] && kill -0 "$pid" 2>/dev/null; then
      kill -TERM -- "-$pid" 2>/dev/null || kill -TERM "$pid" 2>/dev/null
      # Allow cleanup traps (e.g. e2e.sh restoring the database) to finish before forcing.
      n=0; while kill -0 -- "-$pid" 2>/dev/null && [ "$n" -lt 90 ]; do sleep 1; n=$((n + 1)); done
      kill -KILL -- "-$pid" 2>/dev/null || true
      echo "killed job '$name'"
    else
      echo "job '$name' is not running"
    fi
    echo "killed" > "$JOBS/$name.exit"
    ;;
  *) echo "unknown command: $cmd" >&2; exit 2 ;;
esac
