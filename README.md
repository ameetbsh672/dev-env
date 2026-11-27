# Local dev environment

Shared Docker infrastructure for all local apps. Every app is served at `http://<app>.localhost`.

| Service    | What                                   | Address                          |
|------------|----------------------------------------|----------------------------------|
| traefik    | reverse proxy, routes `*.localhost`    | http://traefik.localhost         |
| sqlserver  | SQL Server 2022 (one DB per app)       | localhost,1433 (sa / `.env`)     |
| playwright | browser tests, same network as apps    | `docker exec devenv-playwright`  |

Apps live in `$WORK_DIR/<app>` (default `~/Work/<app>`) and are described in `templates/app/`.

## Commands

```bash
scripts/env-up.sh                 # start shared services (creates .env on first run)
scripts/env-down.sh               # stop (keeps data); add --wipe to delete databases
scripts/new-db.sh my-app          # create my_app_db
scripts/app-up.sh my-app          # build + start api/web for an app
scripts/app-down.sh my-app
scripts/e2e.sh my-app             # run Playwright suite in the container
scripts/dotnet.sh my-app test     # dotnet CLI in a container (no SDK on host)
scripts/ng.sh my-app npx ng build # node/Angular CLI in a container
```

## Conventions for a new app
- Kebab-case name, e.g. `task-board` -> `http://task-board.localhost`, database `task_board_db`.
- `docker-compose.yml`, `Dockerfile.api`, `web/Dockerfile` are copied from `templates/app/`.
- API is served under `/api` on the same host (no CORS needed).
- `e2e/` is a Playwright project pinned to the same version as the playwright image (1.49.0).

## Requirements
Docker Engine with Compose v2, `openssl` (for generating `.env`). Nothing else is installed on the host.
`*.localhost` resolves to 127.0.0.1 in browsers and modern resolvers (no /etc/hosts edits).
