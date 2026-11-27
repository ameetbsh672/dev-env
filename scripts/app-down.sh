#!/usr/bin/env bash
# Stop an app's containers. Its database is kept.
# Usage: app-down.sh <app-name>
set -euo pipefail
source "$(dirname "$0")/lib.sh"
load_env
APP="${1:?usage: app-down.sh <app-name>}"
validate_app_name "$APP"
APP_DIR="$WORK_DIR/$APP"

export APP APP_DB="$(app_db_name "$APP")"
docker compose -p "$APP" -f "$APP_DIR/docker-compose.yml" down
