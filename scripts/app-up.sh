#!/usr/bin/env bash
# Build and start an app's containers (api + web) behind traefik.
# The app lives in $WORK_DIR/<app> and must contain docker-compose.yml.
# Usage: app-up.sh <app-name>
set -euo pipefail
source "$(dirname "$0")/lib.sh"
load_env
APP="${1:?usage: app-up.sh <app-name>}"
validate_app_name "$APP"
APP_DIR="$WORK_DIR/$APP"
[ -f "$APP_DIR/docker-compose.yml" ] || { echo "No $APP_DIR/docker-compose.yml" >&2; exit 1; }

"$DEVENV_ROOT/scripts/env-up.sh" >/dev/null
"$DEVENV_ROOT/scripts/new-db.sh" "$APP"

export APP APP_DB="$(app_db_name "$APP")"
docker compose -p "$APP" -f "$APP_DIR/docker-compose.yml" up -d --build --wait
"$DEVENV_ROOT/scripts/wait-healthy.sh" "$APP"
echo
echo "App running: http://$APP.localhost"
