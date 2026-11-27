#!/usr/bin/env bash
# Run an app's Playwright suite inside the playwright container.
# The app must be running (app-up.sh). Screenshots/reports land in the app folder.
# Usage: e2e.sh <app-name> [playwright args...]   e.g. e2e.sh my-app --grep login
set -euo pipefail
source "$(dirname "$0")/lib.sh"
load_env
APP="${1:?usage: e2e.sh <app-name> [args]}"
shift
validate_app_name "$APP"

docker compose -f "$DEVENV_ROOT/docker-compose.yml" up -d playwright >/dev/null

# Install deps once per app (cached in the app folder); browsers are preinstalled in the image.
docker compose -f "$DEVENV_ROOT/docker-compose.yml" exec -T \
  -w "/work/$APP/e2e" \
  -e APP_NAME="$APP" \
  -e DEVNET_TRAEFIK=traefik \
  playwright sh -c "[ -d node_modules ] || { [ -f package-lock.json ] && npm ci --no-audit --no-fund || npm install --no-audit --no-fund; }; npx playwright test $*"
