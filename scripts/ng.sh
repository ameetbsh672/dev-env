#!/usr/bin/env bash
# Run Node/npm/Angular CLI in a throwaway container — no Node or ng install needed on the host.
# The app's web/ folder is mounted at /src.
# Usage: ng.sh <app-name> <command...>   e.g. ng.sh my-app npx ng test --watch=false
set -euo pipefail
source "$(dirname "$0")/lib.sh"
load_env
APP="${1:?usage: ng.sh <app-name> <command>}"
shift
validate_app_name "$APP"

docker run --rm \
  --user "$(id -u):$(id -g)" \
  -e HOME=/tmp -e npm_config_cache=/tmp/npm-cache \
  -e NG_CLI_ANALYTICS=false \
  -v "$WORK_DIR/$APP/web:/src" \
  -w /src \
  node:lts-alpine "$@"
