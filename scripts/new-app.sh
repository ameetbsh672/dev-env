#!/usr/bin/env bash
# Scaffold a complete, working app: repo, .NET solution, Angular+Tailwind, Playwright,
# example feature, EF migration. One commit per step. Then verifies build and unit tests.
#
# Usage: new-app.sh <app-name>      (run as a job: scripts/job.sh start new-<app> -- scripts/new-app.sh <app>)
# Takes several minutes cold; faster once the npm and NuGet caches are warm.
# Set COMMIT_TRAILER (e.g. "Co-Authored-By: Name <email>") to append it to every commit.
set -euo pipefail
source "$(dirname "$0")/lib.sh"
load_env
APP="${1:?usage: new-app.sh <app-name>}"
validate_app_name "$APP"
DIR="$WORK_DIR/$APP"
# Allowed: a folder that holds only docs/ (plan and milestones written before scaffolding).
if [ -e "$DIR/.git" ]; then echo "$DIR is already a repository" >&2; exit 1; fi
if [ -e "$DIR" ] && [ -n "$(find "$DIR" -mindepth 1 -maxdepth 1 ! -name docs)" ]; then
  echo "$DIR already exists and is not just docs/" >&2; exit 1
fi

PASCAL="$(echo "$APP" | awk -F- '{for(i=1;i<=NF;i++) printf toupper(substr($i,1,1)) substr($i,2)}')"
DB="$(app_db_name "$APP")"
TEST_DB="${DB%_db}_test_db"
TPL="$DEVENV_ROOT/templates"
ANGULAR_CLI_MAJOR="${ANGULAR_CLI_MAJOR:-22}"
TRAILER="${COMMIT_TRAILER:-}"
DOTNET="$DEVENV_ROOT/scripts/dotnet.sh"
NG="$DEVENV_ROOT/scripts/ng.sh"
# Run a dotnet command; show its output only if it fails (never hide errors).
dn() {
  local log="$DEVENV_ROOT/.jobs/new-app-$APP-dotnet.log"
  if ! "$DOTNET" "$APP" "$@" >"$log" 2>&1; then echo "dotnet failed: $*" >&2; tail -40 "$log" >&2; exit 1; fi
}

# Commit whatever is staged, adding the trailer only when one was given.
record() {
  git commit -qm "$1" ${TRAILER:+-m "$TRAILER"} && echo "   committed: $1"
}
commit() { git add -A && record "$1"; }
T0=$(date +%s); TLAST=$T0
step()   { local now; now=$(date +%s); echo; echo "== [+$((now - TLAST))s, total $((now - T0))s] $*"; TLAST=$now; }

# Copy a template tree into a destination, replacing placeholders in paths and contents.
render() {
  local src="$1" dest="$2" rel out
  (cd "$src" && find . -type f) | while read -r f; do
    rel="${f#./}"
    out="$dest/${rel//__APP_PASCAL__/$PASCAL}"
    mkdir -p "$(dirname "$out")"
    sed -e "s/__APP_PASCAL__/$PASCAL/g" -e "s/__APP_TEST_DB__/$TEST_DB/g" \
        -e "s/__APP_DB__/$DB/g" -e "s/__APP__/$APP/g" "$src/$rel" > "$out"
  done
}

"$DEVENV_ROOT/scripts/env-up.sh" >/dev/null

step "1/8 repository"
mkdir -p "$DIR" "$DEVENV_ROOT/.jobs" && cd "$DIR"
git init -q -b main
cp "$TPL/app/.gitignore" .
if [ -d docs ]; then git add docs && record "docs: add project plan and milestones"; fi
printf '# %s\n\nLocal app built with app-builder. Served at http://%s.localhost\n\nSee docs/PLAN.md and docs/MILESTONES.md.\n' "$APP" "$APP" > README.md
commit "chore: init repository"

step "2/8 docker and e2e scaffolding"
cp -r "$TPL/app/." .
commit "chore(M0): add docker and e2e scaffolding"

step "3/8 .NET solution and projects"
dn new sln -n "$PASCAL"
dn new classlib --no-restore -n "$PASCAL.Domain" -o "src/$PASCAL.Domain"
dn new classlib --no-restore -n "$PASCAL.Application" -o "src/$PASCAL.Application"
dn new classlib --no-restore -n "$PASCAL.Infrastructure" -o "src/$PASCAL.Infrastructure"
dn new webapi --use-controllers --no-restore -n "$PASCAL.Api" -o "src/$PASCAL.Api"
dn new xunit --no-restore -n "$PASCAL.UnitTests" -o "tests/$PASCAL.UnitTests"
dn new xunit --no-restore -n "$PASCAL.IntegrationTests" -o "tests/$PASCAL.IntegrationTests"
dn sln add $(ls src/*/*.csproj tests/*/*.csproj)
dn add "src/$PASCAL.Application" reference "src/$PASCAL.Domain"
dn add "src/$PASCAL.Infrastructure" reference "src/$PASCAL.Application"
dn add "src/$PASCAL.Api" reference "src/$PASCAL.Application" "src/$PASCAL.Infrastructure"
dn add "tests/$PASCAL.UnitTests" reference "src/$PASCAL.Application" "src/$PASCAL.Domain"
dn add "tests/$PASCAL.IntegrationTests" reference "src/$PASCAL.Api"
dn add "src/$PASCAL.Infrastructure" package Microsoft.EntityFrameworkCore.SqlServer --version "$EF_VERSION" --no-restore
dn add "src/$PASCAL.Api" package Microsoft.EntityFrameworkCore.Design --version "$EF_VERSION" --no-restore
dn add "src/$PASCAL.Application" package Microsoft.Extensions.DependencyInjection.Abstractions --version "$EF_VERSION" --no-restore
dn add "tests/$PASCAL.IntegrationTests" package Microsoft.AspNetCore.Mvc.Testing --version "$EF_VERSION" --no-restore
dn add "tests/$PASCAL.IntegrationTests" package Microsoft.EntityFrameworkCore.SqlServer --version "$EF_VERSION" --no-restore
dn restore
# Remove template placeholder code; our sources replace it in the next step.
find src tests -name '*.cs' -not -path '*/obj/*' -not -path '*/bin/*' -delete
find src tests -name '*.http' -delete
commit "chore(M0): scaffold .NET solution and projects"

step "4/8 API, health endpoint and example feature"
render "$TPL/scaffold/backend/src" "src"
commit "feat(M0): add API with health endpoint and example feature"

step "5/8 unit and integration tests"
render "$TPL/scaffold/backend/tests" "tests"
commit "test(M0): add xunit unit and integration tests"

step "6/8 EF Core migration"
"$DEVENV_ROOT/scripts/ef.sh" "$APP" migrations add Init >/dev/null
commit "feat(M0): add initial EF Core migration"

step "7/8 Angular with Tailwind"
docker run --rm --user "$(id -u):$(id -g)" -e HOME=/tmp -e npm_config_cache=/npm-cache -e npm_config_prefer_offline=true -e NG_CLI_ANALYTICS=false \
  -v "$HOME/.cache/devenv-npm:/npm-cache" -v "$DIR:/app" -w /app node:lts-alpine \
  npx -y "@angular/cli@$ANGULAR_CLI_MAJOR" new "$APP-web" --defaults --skip-git --style=css --ssr=false --skip-install >/dev/null
cp -r "$DIR/$APP-web/." "$DIR/web/" && rm -rf "$DIR/$APP-web"
python3 - "$DIR/web/package.json" <<'PY'
import json, sys
p = sys.argv[1]
d = json.load(open(p))
d.setdefault("devDependencies", {}).update({
    "tailwindcss": "^4.1.0", "@tailwindcss/postcss": "^4.1.0", "postcss": "^8.5.0"})
json.dump(d, open(p, "w"), indent=2); open(p, "a").write("\n")
PY
rm -f web/src/app/app.spec.ts
"$NG" "$APP" npm install --no-audit --no-fund >/dev/null
commit "chore(M0): scaffold angular app with tailwind"

step "8/8 Angular feature and Playwright smoke test"
render "$TPL/scaffold/web" "web"
render "$TPL/scaffold/e2e" "e2e"
# Lockfile now, so it is committed and e2e.sh installs reproducibly.
docker run --rm --user "$(id -u):$(id -g)" -e HOME=/tmp -e npm_config_cache=/npm-cache -e npm_config_prefer_offline=true \
  -v "$HOME/.cache/devenv-npm:/npm-cache" -v "$DIR/e2e:/src" -w /src node:lts-alpine \
  npm install --package-lock-only --no-audit --no-fund >/dev/null
commit "feat(M0): add example greetings page"

# Verification: any failure stops the script with a non-zero exit code.
verify() {
  local name="$1" log="$DEVENV_ROOT/.jobs/verify-$APP-$2.log"; shift 2
  echo; echo "== verifying: $name"
  if "$@" >"$log" 2>&1; then
    grep -E 'Passed!|Tests +[0-9]' "$log" | sed 's/^/   /' || true
    echo "   $name OK"
  else
    tail -40 "$log" >&2; echo "   $name FAILED (full log: $log)" >&2; exit 1
  fi
}
verify "dotnet test"   dotnet "$DOTNET" "$APP" test -nologo
verify "angular tests" ngtest "$NG" "$APP" npx ng test --watch=false
verify "angular build" ngbuild "$NG" "$APP" npx ng build --configuration production

echo
echo "DONE new-app rc=0 in $(( $(date +%s) - T0 ))s  $DIR"
echo "Next: scripts/app-up.sh $APP   then   scripts/e2e.sh $APP"
