#!/usr/bin/env bash
# Run an app's Playwright suite inside the playwright container.
# The app must be running (app-up.sh). Screenshots/reports land in the app folder.
# Usage: e2e.sh <app-name> [--fresh] [playwright args...]   e.g. e2e.sh my-app --fresh --grep "add task"
#   --fresh          drop and recreate the app database first (use when tests write data)
#   --evidence M<n>  overwrite that milestone's screenshots (existing evidence is otherwise kept)
set -euo pipefail
source "$(dirname "$0")/lib.sh"
load_env
APP="${1:?usage: e2e.sh <app-name> [--fresh] [--evidence M<n>] [playwright args]}"
shift
validate_app_name "$APP"

FRESH=0
EVIDENCE=""
while :; do
  case "${1:-}" in
    --fresh) FRESH=1; shift ;;
    --evidence) EVIDENCE="${2:?--evidence needs a milestone, e.g. M1}"; shift 2 ;;
    *) break ;;
  esac
done

if [ "$FRESH" = 1 ]; then
  # Reset test data: recreate the app database; the API migrates and seeds it on restart.
  "$DEVENV_ROOT/scripts/drop-db.sh" "$APP"
  "$DEVENV_ROOT/scripts/new-db.sh" "$APP"
  docker restart "$APP-api" >/dev/null
  "$DEVENV_ROOT/scripts/wait-healthy.sh" "$APP"
fi

docker compose -f "$DEVENV_ROOT/docker-compose.yml" up -d playwright >/dev/null 2>&1

# Install deps when missing or when package.json / the lockfile changed since the last install.
# Browsers are preinstalled in the image. Extra arguments reach Playwright unchanged.
docker compose -f "$DEVENV_ROOT/docker-compose.yml" exec -T \
  -w "/work/$APP/e2e" \
  -e APP_NAME="$APP" \
  -e DEVNET_TRAEFIK=traefik \
  -e EVIDENCE_MILESTONE="$EVIDENCE" \
  playwright sh -c '
    set -e
    stamp=node_modules/.devenv-installed
    if [ ! -f "$stamp" ] || [ package.json -nt "$stamp" ] || [ package-lock.json -nt "$stamp" ]; then
      if [ -f package-lock.json ]; then
        npm ci --no-audit --no-fund 2>/dev/null || { echo "lockfile out of date: running npm install (commit the updated package-lock.json)"; npm install --no-audit --no-fund; }
      else npm install --no-audit --no-fund; fi
      touch "$stamp"
    fi
    exec npx playwright test "$@"' e2e "$@"
