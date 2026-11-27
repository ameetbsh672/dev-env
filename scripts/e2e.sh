#!/usr/bin/env bash
# Run an app's Playwright suite inside the playwright container.
# The app must be running (app-up.sh). Screenshots/reports land in the app folder.
# Usage: e2e.sh <app-name> [--evidence M<n>] [playwright args...]   e.g. e2e.sh my-app --grep "add task"
#   Every run uses a freshly created <app>_e2e_db; your <app>_db is left alone.
#   While tests run, http://<app>.localhost shows the test data.
#   --evidence M<n>  overwrite that milestone's screenshots (existing evidence is otherwise kept)
set -euo pipefail
source "$(dirname "$0")/lib.sh"
load_env
APP="${1:?usage: e2e.sh <app-name> [--evidence M<n>] [playwright args]}"
shift
validate_app_name "$APP"

EVIDENCE=""
while :; do
  case "${1:-}" in
    --fresh) shift ;;   # kept for compatibility: every run already starts from a fresh e2e database
    --evidence) EVIDENCE="${2:?--evidence needs a milestone, e.g. M1}"; shift 2 ;;
    *) break ;;
  esac
done

# Tests never touch your data: the API is switched to a throwaway database for the run,
# then switched back, also when tests fail or the job is killed.
APP_DIR="$WORK_DIR/$APP"
DB="$(app_db_name "$APP")"
E2E_DB="${DB%_db}_e2e_db"
docker inspect "$APP-api" >/dev/null 2>&1 || { echo "$APP is not deployed: run app-up.sh $APP first" >&2; exit 1; }

use_database() {
  APP="$APP" APP_DB="$1" docker compose -p "$APP" -f "$APP_DIR/docker-compose.yml" \
    up -d --no-deps --no-build api >/dev/null 2>&1
  "$DEVENV_ROOT/scripts/wait-healthy.sh" "$APP"
}
# Killing 'docker exec' does not stop what runs inside the container. Stop this app's test processes
# (found by working directory), or they would keep writing after the API is back on your database.
stop_tests() {
  docker exec devenv-playwright sh -c '
    for p in /proc/[0-9]*; do
      case "$(readlink "$p/cwd" 2>/dev/null)" in "/work/$1/e2e"*) kill -9 "${p#/proc/}" 2>/dev/null ;; esac
    done; true' stop "$APP"
}
restore() {
  local rc=$?
  trap - EXIT INT TERM
  stop_tests
  echo "Restoring the API to $DB"
  use_database "$DB" || { echo "RESTORE FAILED: run app-up.sh $APP to point the API back at $DB" >&2; rc=1; }
  exit "$rc"
}

"$DEVENV_ROOT/scripts/drop-db.sh" "$APP" --e2e
trap restore EXIT
trap 'exit 130' INT TERM
use_database "$E2E_DB"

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
