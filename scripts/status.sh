#!/usr/bin/env bash
# One-screen health check: shared services, running apps, tracked jobs, stray build processes.
# Run it at the start and end of every session.
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
echo "== shared services"
docker ps --filter name=devenv- --format '  {{.Names}}\t{{.Status}}' || true
echo "== app containers"
docker ps --filter name=-api --filter name=-web --format '  {{.Names}}\t{{.Status}}' 2>/dev/null | grep -v devenv || echo "  none"
echo "== tracked jobs"
"$ROOT/scripts/job.sh" ls | sed 's/^/  /' ; [ -d "$ROOT/.jobs" ] || echo "  none"
echo "== stray build/test processes (not tracked as jobs)"
ps -eo pid,etime,args | grep -E 'dotnet( |$)|MSBuild|VBCSCompiler|npm (install|ci|run)|ng (serve|test|build)|playwright test|docker (compose|run|build|pull)' \
  | grep -vE 'grep|status\.sh|dotnet /app/' | cut -c1-130 | sed 's/^/  /' || true
echo "  (end)"
