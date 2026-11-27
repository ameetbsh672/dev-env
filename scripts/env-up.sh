#!/usr/bin/env bash
# Start the shared environment (traefik, sqlserver, playwright).
# Creates .env with a generated SA password on first run.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

if [ ! -f .env ]; then
  umask 077
  cat > .env <<EOF
# Local only — gitignored. SA password must satisfy SQL Server complexity rules.
MSSQL_SA_PASSWORD=Dev_$(openssl rand -hex 12)Aa1!
PLAYWRIGHT_VERSION=v1.49.0-noble
DOTNET_VERSION=10.0
WORK_DIR=$HOME/Work
EOF
  echo "Created .env with a generated SA password"
fi

docker network inspect devnet >/dev/null 2>&1 || docker network create devnet >/dev/null
docker compose up -d --wait
echo
echo "Environment is up:"
echo "  Traefik dashboard: http://traefik.localhost"
echo "  SQL Server:        localhost,1433  (user sa, password in dev-env/.env)"
echo "  Apps:              http://<app>.localhost"
