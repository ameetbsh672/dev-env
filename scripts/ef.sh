#!/usr/bin/env bash
# EF Core tooling for an app, run in the .NET container.
# Installs the pinned dotnet-ef once into ~/.cache/devenv-dotnet-tools, then runs it.
# Usage: ef.sh <app-name> migrations add <Name>
#        ef.sh <app-name> database update
# Adds -p src/*.Infrastructure -s src/*.Api, and -o Persistence/Migrations for "migrations add".
set -euo pipefail
source "$(dirname "$0")/lib.sh"
load_env
APP="${1:?usage: ef.sh <app-name> <ef args>}"; shift
validate_app_name "$APP"
TOOLS="$HOME/.cache/devenv-dotnet-tools"
mkdir -p "$TOOLS"

EF_VERSION="${EF_VERSION:-10.0.0}"
DLL="$(find "$TOOLS" -name dotnet-ef.dll -path "*$EF_VERSION*" 2>/dev/null | head -1 || true)"
if [ -z "$DLL" ]; then
  "$DEVENV_ROOT/scripts/dotnet.sh" "$APP" tool install dotnet-ef --version "$EF_VERSION" --tool-path /tools >/dev/null
  DLL="$(find "$TOOLS" -name dotnet-ef.dll | head -1)"
fi
REL="${DLL#"$TOOLS"/}"

# Point database commands (list, update) at the app database on the shared server.
export ConnectionStrings__Default="Server=devenv-sqlserver,1433;Database=$(app_db_name "$APP");User Id=sa;Password=$MSSQL_SA_PASSWORD;TrustServerCertificate=True"

SRC="$WORK_DIR/$APP/src"
PROJECTS=(-p "src/$(basename "$SRC"/*.Infrastructure)" -s "src/$(basename "$SRC"/*.Api)")
CMD=("$@")
# --output-dir is only valid when adding a migration.
if [ "${1:-}" = "migrations" ] && [ "${2:-}" = "add" ]; then
  CMD+=(-o Persistence/Migrations)
fi
exec "$DEVENV_ROOT/scripts/dotnet.sh" "$APP" exec "/tools/$REL" "${CMD[@]}" "${PROJECTS[@]}"
