#!/usr/bin/env bash
# Wait until http://<app>.localhost/api/health answers "Healthy" with 200. On timeout, print container logs and fail.
# Usage: wait-healthy.sh <app-name> [timeout-seconds]
set -euo pipefail
source "$(dirname "$0")/lib.sh"
APP="${1:?usage: wait-healthy.sh <app-name> [timeout]}"
validate_app_name "$APP"
TIMEOUT="${2:-90}"
URL="http://$APP.localhost/api/health"

SECONDS=0
while [ "$SECONDS" -lt "$TIMEOUT" ]; do
  reply="$(curl -s -m 5 -w ' %{http_code}' "$URL" || true)"
  code="${reply##* }"
  # Check the body too: only the API answers "Healthy".
  [ "$reply" = "Healthy 200" ] && { echo "API healthy: $URL"; exit 0; }
  sleep 2
done

echo "API not healthy after ${TIMEOUT}s: $URL (last status $code)" >&2
for c in "$APP-api" "$APP-web"; do
  echo "--- docker logs $c" >&2
  docker logs --tail 40 "$c" >&2 2>&1 || true
done
exit 1
