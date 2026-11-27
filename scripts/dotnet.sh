#!/usr/bin/env bash
# Run the .NET SDK in a throwaway container — no dotnet install needed on the host.
# The app folder is mounted at /src; NuGet cache is shared across apps.
# Usage: dotnet.sh <app-name> <dotnet args...>   e.g. dotnet.sh my-app test
set -euo pipefail
source "$(dirname "$0")/lib.sh"
load_env
APP="${1:?usage: dotnet.sh <app-name> <args>}"
shift
validate_app_name "$APP"

docker run --rm \
  --user "$(id -u):$(id -g)" \
  -e HOME=/tmp -e DOTNET_CLI_HOME=/tmp/dotnet \
  -e DOTNET_NOLOGO=1 -e DOTNET_SKIP_FIRST_TIME_EXPERIENCE=1 \
  -e MSSQL_SA_PASSWORD \
  --network devnet \
  -v "$WORK_DIR/$APP:/src" \
  -v "$HOME/.cache/devenv-nuget:/tmp/.nuget/packages" \
  -e NUGET_PACKAGES=/tmp/.nuget/packages \
  -w /src \
  "mcr.microsoft.com/dotnet/sdk:${DOTNET_VERSION:-10.0}" dotnet "$@"
