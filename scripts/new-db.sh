#!/usr/bin/env bash
# Create the database for an app on the shared SQL Server (idempotent).
# Usage: new-db.sh <app-name>
set -euo pipefail
source "$(dirname "$0")/lib.sh"
load_env
APP="${1:?usage: new-db.sh <app-name>}"
validate_app_name "$APP"
DB="$(app_db_name "$APP")"

docker exec devenv-sqlserver /opt/mssql-tools18/bin/sqlcmd \
  -S localhost -U sa -P "$MSSQL_SA_PASSWORD" -C -b \
  -Q "IF DB_ID(N'$DB') IS NULL CREATE DATABASE [$DB];" > /dev/null
echo "Database ready: $DB"
