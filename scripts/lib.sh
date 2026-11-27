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
