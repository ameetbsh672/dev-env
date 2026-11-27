#!/usr/bin/env bash
# Run Node/npm/Angular CLI in a throwaway container — no Node or ng install needed on the host.
# The app's web/ folder is mounted at /src. The npm cache is shared across apps.
# Usage: ng.sh <app-name> <command...>   e.g. ng.sh my-app npx ng test --watch=false
set -euo pipefail
source "$(dirname "$0")/lib.sh"
load_env
APP="${1:?usage: ng.sh <app-name> <command>}"
shift
validate_app_name "$APP"

mkdir -p "$HOME/.cache/devenv-npm"

docker run --rm \
  --user "$(id -u):$(id -g)" \
  -e HOME=/tmp -e npm_config_cache=/npm-cache -e npm_config_prefer_offline=true \
  -e NG_CLI_ANALYTICS=false \
  -v "$HOME/.cache/devenv-npm:/npm-cache" \
  -v "$WORK_DIR/$APP/web:/src" \
  -w /src \
  "${NODE_IMAGE:-node:26-alpine}" "$@"
