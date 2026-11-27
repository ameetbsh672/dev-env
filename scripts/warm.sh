#!/usr/bin/env bash
# Pull every base image once, so later builds and starts don't wait on the network.
# Run it as a job:  scripts/job.sh start warm -- scripts/warm.sh
set -uo pipefail
source "$(dirname "$0")/lib.sh"
load_env
IMAGES=(
  "traefik:v3.6"
  "mcr.microsoft.com/mssql/server:2022-latest"
  "mcr.microsoft.com/playwright:${PLAYWRIGHT_VERSION:-v1.49.0-noble}"
  "mcr.microsoft.com/dotnet/sdk:${DOTNET_VERSION:-10.0}"
  "mcr.microsoft.com/dotnet/aspnet:${DOTNET_VERSION:-10.0}"
  "${NODE_IMAGE:-node:26-alpine}"
  "nginx:1.27-alpine"
)
fail=0
for img in "${IMAGES[@]}"; do
  echo "== pulling $img"
  docker pull -q "$img" >/dev/null || { echo "FAILED: $img"; fail=1; }
done
echo "DONE images rc=$fail"
exit $fail
