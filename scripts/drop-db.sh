#!/usr/bin/env bash
# Drop an app's database (and with --test, its integration-test database too). Idempotent.
# Usage: drop-db.sh <app-name> [--test]
set -euo pipefail
source "$(dirname "$0")/lib.sh"
load_env
APP="${1:?usage: drop-db.sh <app-name> [--test]}"
validate_app_name "$APP"
DB="$(app_db_name "$APP")"
NAMES=("$DB")
[ "${2:-}" = "--test" ] && NAMES+=("${DB%_db}_test_db")

for n in "${NAMES[@]}"; do
  docker exec devenv-sqlserver /opt/mssql-tools18/bin/sqlcmd \
    -S localhost -U sa -P "$MSSQL_SA_PASSWORD" -C -b \
    -Q "IF DB_ID(N'$n') IS NOT NULL BEGIN ALTER DATABASE [$n] SET SINGLE_USER WITH ROLLBACK IMMEDIATE; DROP DATABASE [$n]; END" >/dev/null
  echo "Database dropped (if it existed): $n"
done
