#!/usr/bin/env bash
# Regression test for dev-env itself: scaffold a throwaway app, verify it, remove the example,
# verify again, delete it. Run after changing scripts or templates (as a job; several minutes).
set -euo pipefail
source "$(dirname "$0")/lib.sh"
load_env
S="$DEVENV_ROOT/scripts"
APP="devenv-selftest"
DIR="$WORK_DIR/$APP"
[ -e "$DIR" ] && { echo "$DIR exists (earlier failed run?). Inspect it, then: $S/app-remove.sh $APP --yes" >&2; exit 1; }

# On failure the app is kept for inspection.
trap 'rc=$?; [ $rc -eq 0 ] || echo "SELFTEST FAILED (rc=$rc). App kept at $DIR" >&2' EXIT

echo "== scaffold";               "$S/new-app.sh" "$APP"
echo "== verify with example";    "$S/verify.sh" "$APP"
echo "== remove example";         "$S/remove-example.sh" "$APP"
"$S/ef.sh" "$APP" migrations add Init >/dev/null
echo "== verify without example"; "$S/verify.sh" "$APP"
echo "== remove app";             "$S/app-remove.sh" "$APP" --yes
echo "SELFTEST PASSED"
