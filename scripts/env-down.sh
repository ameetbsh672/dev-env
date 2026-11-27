#!/usr/bin/env bash
# Stop the shared environment. Data volumes are kept.
# Pass --wipe to also delete the SQL Server volume (all app databases).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

if [ "${1:-}" = "--wipe" ]; then
  docker compose down -v
else
  docker compose down
fi
