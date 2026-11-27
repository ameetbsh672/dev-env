#!/usr/bin/env bash
# Remove the scaffold's example feature (Greetings), leaving a clean app that builds and passes tests.
# Refuses if any file it would delete or overwrite differs from the scaffold, so no work is lost.
# Usage: remove-example.sh <app-name>      (review, then commit the result)
set -euo pipefail
source "$(dirname "$0")/lib.sh"
load_env
APP="${1:?usage: remove-example.sh <app-name>}"
validate_app_name "$APP"
DIR="$WORK_DIR/$APP"
P="$(app_pascal_name "$APP")"
TPL="$DEVENV_ROOT/templates"
[ -d "$DIR/src/$P.Domain/Greetings" ] || { echo "No example feature found in $DIR" >&2; exit 1; }

# Render the pristine example and compare it with what is in the app.
PRISTINE="$(mktemp -d)"; trap 'rm -rf "$PRISTINE"' EXIT
render "$TPL/scaffold/backend/src" "$PRISTINE/src" "$APP"
render "$TPL/scaffold/backend/tests" "$PRISTINE/tests" "$APP"
render "$TPL/scaffold/web" "$PRISTINE/web" "$APP"

DELETE=(
  "src/$P.Domain/Greetings"
  "src/$P.Application/Greetings"
  "src/$P.Infrastructure/Greetings"
  "src/$P.Api/Controllers/GreetingsController.cs"
  "tests/$P.UnitTests/GreetingTests.cs"
  "web/src/app/features/greetings"
)
OVERWRITE="$(cd "$TPL/bare" && find src tests web -type f | sed "s/__APP_PASCAL__/$P/g")"

changed=()
while read -r f; do
  [ -e "$PRISTINE/$f" ] || continue
  cmp -s "$PRISTINE/$f" "$DIR/$f" || changed+=("$f")
done < <(cd "$PRISTINE" && for t in "${DELETE[@]}"; do [ -e "$t" ] && find "$t" -type f; done; echo "$OVERWRITE")
# Files added inside the example folders would be deleted too.
for t in "${DELETE[@]}"; do
  while read -r f; do [ -e "$PRISTINE/$f" ] || changed+=("$f (added)"); done < <(cd "$DIR" && [ -e "$t" ] && find "$t" -type f)
done
migrations=$({ find "$DIR/src/$P.Infrastructure/Persistence/Migrations" -name '[0-9]*.cs' ! -name '*.Designer.cs' 2>/dev/null || true; } | wc -l)
[ "$migrations" -le 1 ] || changed+=("$migrations migrations exist (expected only the scaffold's Init)")

if [ "${#changed[@]}" -gt 0 ]; then
  echo "Not removing anything: these differ from the scaffold:" >&2
  printf '  %s\n' "${changed[@]}" >&2
  exit 1
fi

cd "$DIR"
rm -rf -- "${DELETE[@]}" "src/$P.Infrastructure/Persistence/Migrations"
render "$TPL/bare" "$DIR" "$APP"
echo "Example removed from $APP. Add your entity, then: ef.sh $APP migrations add Init"
