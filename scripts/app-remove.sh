#!/usr/bin/env bash
# Permanently remove an app: containers, images, both databases and the app folder (git history included).
# Usage: app-remove.sh <app-name> --yes
set -euo pipefail
source "$(dirname "$0")/lib.sh"
load_env
APP="${1:?usage: app-remove.sh <app-name> --yes}"
validate_app_name "$APP"
DIR="$WORK_DIR/$APP"
[ "$APP" = "dev-env" ] && { echo "refusing to remove the dev-env itself" >&2; exit 1; }
if [ "${2:-}" != "--yes" ]; then
  echo "This permanently deletes $DIR, its containers, images and databases." >&2
  echo "Re-run with --yes to confirm." >&2
  exit 2
fi

if [ -f "$DIR/docker-compose.yml" ]; then
  export APP APP_DB="$(app_db_name "$APP")"
  docker compose -p "$APP" -f "$DIR/docker-compose.yml" down --rmi local
fi
"$DEVENV_ROOT/scripts/drop-db.sh" "$APP" --test
rm -rf -- "$DIR"
echo "Removed app: $APP"
