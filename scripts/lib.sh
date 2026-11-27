#!/usr/bin/env bash
# Shared helpers for dev-env scripts. Source, don't execute.
set -euo pipefail

DEVENV_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

load_env() {
  if [ ! -f "$DEVENV_ROOT/.env" ]; then
    echo "Missing $DEVENV_ROOT/.env — run scripts/env-up.sh first" >&2
    exit 1
  fi
  set -a
  # shellcheck disable=SC1091
  . "$DEVENV_ROOT/.env"
  set +a
  WORK_DIR="${WORK_DIR:-$HOME/Work}"
}

validate_app_name() {
  if ! [[ "${1:-}" =~ ^[a-z][a-z0-9-]{1,39}$ ]]; then
    echo "App name must be kebab-case (a-z, 0-9, -), start with a letter, 2-40 chars. Got: '${1:-}'" >&2
    exit 1
  fi
}

# my-app -> my_app (used for database names)
app_db_name() {
  echo "${1//-/_}_db"
}

# my-app -> MyApp
app_pascal_name() {
  echo "$1" | awk -F- '{for(i=1;i<=NF;i++) printf toupper(substr($i,1,1)) substr($i,2)}'
}

# Copy a template tree into a destination, replacing placeholders in paths and contents.
# Usage: render <template-dir> <destination-dir> <app-name>
render() {
  local src="$1" dest="$2" app="$3" pascal db rel out
  pascal="$(app_pascal_name "$app")"; db="$(app_db_name "$app")"
  (cd "$src" && find . -type f) | while read -r f; do
    rel="${f#./}"
    out="$dest/${rel//__APP_PASCAL__/$pascal}"
    mkdir -p "$(dirname "$out")"
    sed -e "s/__APP_PASCAL__/$pascal/g" -e "s/__APP_TEST_DB__/${db%_db}_test_db/g" \
        -e "s/__APP_DB__/$db/g" -e "s/__APP__/$app/g" "$src/$rel" > "$out"
  done
}
