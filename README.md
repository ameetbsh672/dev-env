# Local dev environment

Shared Docker infrastructure for all local apps. Each app is served at `http://<app>.localhost`.

| Service    | What                                   | Address                          |
|------------|----------------------------------------|----------------------------------|
| traefik    | reverse proxy, routes `*.localhost`    | http://traefik.localhost         |
| sqlserver  | SQL Server 2022 (one DB per app)       | localhost,1433 (sa / `.env`)     |
| playwright | browser tests, same network as apps    | `docker exec devenv-playwright`  |

Apps live in `$WORK_DIR/<app>` (default `~/Work/<app>`).

## Start here

```bash
scripts/env-up.sh                       # start shared services (first run creates .env)
scripts/status.sh                       # what is running, active jobs, stray build processes
scripts/job.sh start new-myapp -- scripts/new-app.sh my-app   # full scaffold, ~2 min warm
scripts/job.sh wait new-myapp 540       # block until done (pass a Bash timeout > 540s)
scripts/job.sh start deploy -- scripts/app-up.sh my-app
scripts/job.sh start e2e -- scripts/e2e.sh my-app
```

## Commands

| Command | Purpose |
|---|---|
| `env-up.sh [--pull]` | start shared services; `--pull` refreshes base images |
| `env-down.sh [--wipe]` | stop (keeps data); `--wipe` deletes all databases |
| `new-app.sh <app>` | scaffold a complete app: repo, .NET, EF migration, Angular+Tailwind, Playwright, verified build |
| `app-up.sh <app>` / `app-down.sh <app>` | build+start / stop an app's api and web containers |
| `new-db.sh <app>` | create the app database (idempotent) |
| `verify.sh <app> [--evidence M<n>]` | milestone gate: .NET + Angular tests, build, deploy, Playwright, one summary |
| `e2e.sh <app> [--evidence M<n>] [args]` | run Playwright against a throwaway `<app>_e2e_db`; your data is untouched |
| `remove-example.sh <app>` | remove the scaffold's example feature (refuses if it was edited) |
| `selftest.sh` | regression test for dev-env itself (run as a job after changes) |
| `wait-healthy.sh <app>` | wait for `/api/health`, print logs on failure (used by app-up) |
| `drop-db.sh <app> [--e2e \| --all]` | drop the app database, the e2e one, or all three |
| `app-remove.sh <app> --yes` | permanently delete an app: containers, images, databases, folder |
| `dotnet.sh <app> <args>` | run the dotnet CLI in a container |
| `ef.sh <app> migrations add <Name>` | EF Core migration with pinned `dotnet-ef` |
| `ng.sh <app> <cmd>` | run node/npm/ng in a container |
| `warm.sh` | pull all base images (run as a job) |
| `job.sh start\|wait\|tail\|ls\|kill\|clean` | run long commands as tracked jobs (no polling loops needed) |
| `status.sh` | one-screen health check |

## Caches (speed)
- npm: `~/.cache/devenv-npm` (shared by ng.sh, the Playwright container and Docker builds via BuildKit cache mounts)
- NuGet: `~/.cache/devenv-nuget` (dotnet.sh and Docker builds)
- EF tools: `~/.cache/devenv-dotnet-tools`
- npm uses `prefer-offline`, so cached installs don't wait on the registry.

## Data and network
- Each app has `<app>_db` (yours), `<app>_test_db` (xUnit) and `<app>_e2e_db` (Playwright). Tests never touch `<app>_db`.
- While an e2e run is active, the app URL serves the e2e database. If a restore ever fails, run `app-up.sh <app>`.
- Traefik and SQL Server listen on loopback only.
- The `app-builder` skill lives in `skill/` and is linked from `~/.claude/skills/`.

## Conventions
- Kebab-case app name, e.g. `task-board` -> `http://task-board.localhost`, DB `task_board_db`.
- API under `/api` on the same host (no CORS).
- Playwright pinned to the image version (1.49.0). Change both together.

## Troubleshooting
| Symptom | Cause / fix |
|---|---|
| traefik logs "client version 1.24 is too old" | use traefik v3.6 (compose already does) |
| `Invalid Version:` from npm | edit package.json devDependencies by hand, delete node_modules and package-lock, reinstall |
| `dotnet tool run` says "run dotnet tool restore" | use `ef.sh`, which calls the pinned tool directly |
| EF tool "doesn't reference Design" | `Microsoft.EntityFrameworkCore.Design` must be in the startup project (Api) |
| NuGet "Access denied" under /tmp | cache must be user-owned: `~/.cache/devenv-nuget` (bind mount, not a root volume) |
| `ECONNREFUSED ::1:80` in Playwright API calls | use `apiGet(page, path)` (in-page fetch), not the `request` fixture |
| traefik returns 404 for an app | app containers need `traefik.enable=true` and the `devnet` network; run `docker ps` |
| `/api/health` returns 503 | the API container is down: `docker logs <app>-api` (nginx answers 503 for `/api` when traefik has no API route) |
| page screenshot shows "Loading…" | wait for the data element before capturing evidence |
