#!/usr/bin/env bash
# Drop an app database. Idempotent.
# Usage: drop-db.sh <app-name> [--e2e | --all]    default: <app>_db; --all adds the test and e2e databases
set -euo pipefail
source "$(dirname "$0")/lib.sh"
load_env
APP="${1:?usage: drop-db.sh <app-name> [--test]}"
validate_app_name "$APP"
DB="$(app_db_name "$APP")"
BASE="${DB%_db}"
case "${2:-}" in
  "")    NAMES=("$DB") ;;
  --e2e) NAMES=("${BASE}_e2e_db") ;;
  --all) NAMES=("$DB" "${BASE}_test_db" "${BASE}_e2e_db") ;;
  *) echo "unknown option: $2" >&2; exit 2 ;;
esac

for n in "${NAMES[@]}"; do
  docker exec devenv-sqlserver /opt/mssql-tools18/bin/sqlcmd \
    -S localhost -U sa -P "$MSSQL_SA_PASSWORD" -C -b \
    -Q "IF DB_ID(N'$n') IS NOT NULL BEGIN ALTER DATABASE [$n] SET SINGLE_USER WITH ROLLBACK IMMEDIATE; DROP DATABASE [$n]; END" >/dev/null
  echo "Database dropped (if it existed): $n"
done
