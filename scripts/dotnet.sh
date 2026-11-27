#!/usr/bin/env bash
# Run the .NET SDK in a throwaway container — no dotnet install needed on the host.
# The app folder is mounted at /src. NuGet packages and EF tools are cached on the host.
# Usage: dotnet.sh <app-name> <dotnet args...>   e.g. dotnet.sh my-app test
set -euo pipefail
source "$(dirname "$0")/lib.sh"
load_env
APP="${1:?usage: dotnet.sh <app-name> <args>}"
shift
validate_app_name "$APP"

mkdir -p "$HOME/.cache/devenv-nuget" "$HOME/.cache/devenv-dotnet-tools"

docker run --rm \
  --user "$(id -u):$(id -g)" \
  -e HOME=/tmp -e DOTNET_CLI_HOME=/tmp/dotnet \
  -e DOTNET_NOLOGO=1 -e DOTNET_SKIP_FIRST_TIME_EXPERIENCE=1 \
  -e DOTNET_CLI_TELEMETRY_OPTOUT=1 -e DOTNET_SKIP_WORKLOAD_INTEGRITY_CHECK=1 \
  -e MSBUILDDISABLENODEREUSE=1 -e DOTNET_CLI_USE_MSBUILD_SERVER=0 -e UseSharedCompilation=false \
  -e MSSQL_SA_PASSWORD -e ConnectionStrings__Default \
  -e NUGET_PACKAGES=/tmp/.nuget/packages \
  --network devnet \
  -v "$WORK_DIR/$APP:/src" \
  -v "$HOME/.cache/devenv-nuget:/tmp/.nuget/packages" \
  -v "$HOME/.cache/devenv-dotnet-tools:/tools" \
  -w /src \
  "mcr.microsoft.com/dotnet/sdk:${DOTNET_VERSION:-10.0}" dotnet "$@"
