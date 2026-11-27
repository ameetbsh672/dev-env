#!/usr/bin/env bash
# The milestone gate: .NET tests, Angular tests, Angular build, deploy, Playwright.
# Stops at the first failure with a non-zero exit code; ends with a summary.
# Usage: verify.sh <app-name> [--evidence M<n>]      (run as a job)
set -euo pipefail
source "$(dirname "$0")/lib.sh"
load_env
APP="${1:?usage: verify.sh <app-name> [--evidence M<n>]}"; shift
validate_app_name "$APP"
[ -d "$WORK_DIR/$APP" ] || { echo "No app at $WORK_DIR/$APP" >&2; exit 1; }
S="$DEVENV_ROOT/scripts"
mkdir -p "$DEVENV_ROOT/.jobs"
SUMMARY=()

step() { # name, log suffix, pattern for summary lines, command...
  local name="$1" log="$DEVENV_ROOT/.jobs/verify-$APP-$2.log" pattern="$3"; shift 3
  echo "== $name"
  if ! "$@" >"$log" 2>&1; then
    tail -40 "$log" >&2
    printf '\n== summary\n'; printf '  %s\n' "${SUMMARY[@]}" "$name: FAILED (full log: $log)"
    exit 1
  fi
  local found=""
  [ -n "$pattern" ] && found="$(sed 's/\x1b\[[0-9;]*m//g' "$log" | grep -E "$pattern" | sed 's/, Duration.*- / /; s/^ *//' | paste -sd ';' - || true)"
  SUMMARY+=("$name: OK${found:+  [$found]}")
}

step "dotnet test"   dotnet  'Passed!|Failed!'             "$S/dotnet.sh" "$APP" test -nologo
step "angular tests" ngtest  '^ *Tests +[0-9]'             "$S/ng.sh" "$APP" npx ng test --watch=false
step "angular build" ngbuild ''                            "$S/ng.sh" "$APP" npx ng build --configuration production
step "deploy"        deploy  ''                            "$S/app-up.sh" "$APP"
step "playwright"    e2e     '^ *[0-9]+ (passed|failed|flaky|skipped)' "$S/e2e.sh" "$APP" "$@"

printf '\n== summary\n'; printf '  %s\n' "${SUMMARY[@]}"
echo "VERIFIED $APP  http://$APP.localhost"
