#!/usr/bin/env bash
# EF Core tooling for an app, run in the .NET container.
# Installs the pinned dotnet-ef once into ~/.cache/devenv-dotnet-tools, then runs it.
# Usage: ef.sh <app-name> migrations add <Name>
#        ef.sh <app-name> database update
# Defaults: -p src/*.Infrastructure -s src/*.Api -o Persistence/Migrations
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

DEFAULTS=(-p src/"$(ls -d "$WORK_DIR/$APP"/src/*.Infrastructure | xargs basename)" -s src/"$(ls -d "$WORK_DIR/$APP"/src/*.Api | xargs basename)" -o Persistence/Migrations)
CMD="$1"; shift
if [ "$CMD" = "migrations" ] && [ "${1:-}" = "add" ]; then
  exec "$DEVENV_ROOT/scripts/dotnet.sh" "$APP" exec "/tools/$REL" migrations add "$2" "${DEFAULTS[@]}"
fi
exec "$DEVENV_ROOT/scripts/dotnet.sh" "$APP" exec "/tools/$REL" "$CMD" "$@" "${DEFAULTS[@]}"
