#!/usr/bin/env bash
# Start the shared environment (traefik, sqlserver, playwright).
# Creates .env on first run and adds any version pins that are missing from an older .env.
# Usage: env-up.sh [--pull]   --pull also refreshes base images (see warm.sh)
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
mkdir -p "$HOME/.cache/devenv-npm" "$HOME/.cache/devenv-nuget" "$HOME/.cache/devenv-dotnet-tools"

if [ ! -f .env ]; then
  umask 077
  echo "MSSQL_SA_PASSWORD=Dev_$(openssl rand -hex 12)Aa1!" > .env
  echo "Created .env with a generated SA password"
fi
# Pins: add any that are missing (never overwrite existing values)
add_pin() { grep -q "^$1=" .env || echo "$1=$2" >> .env; }
add_pin PLAYWRIGHT_VERSION v1.49.0-noble
add_pin DOTNET_VERSION 10.0
add_pin EF_VERSION 10.0.0
add_pin NODE_IMAGE node:26-alpine
add_pin WORK_DIR "$HOME/Work"

docker network inspect devnet >/dev/null 2>&1 || docker network create devnet >/dev/null
[ "${1:-}" = "--pull" ] && "$ROOT/scripts/warm.sh"
docker compose up -d --wait
echo
echo "Environment is up:"
echo "  Traefik dashboard: http://traefik.localhost"
echo "  SQL Server:        localhost,1433  (user sa, password in dev-env/.env)"
echo "  Apps:              http://<app>.localhost"
