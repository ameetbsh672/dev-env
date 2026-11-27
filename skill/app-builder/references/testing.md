# Testing

## xUnit — unit (`tests/<App>.UnitTests`)
- Domain rules and Application use cases. No database, no HTTP.
- Name tests `Method_Scenario_Expected`. One behavior per test. Arrange/Act/Assert.
- Fakes or NSubstitute for interfaces.

## xUnit — integration (`tests/<App>.IntegrationTests`)
- `WebApplicationFactory<Program>` runs the real API against the shared SQL Server (`devenv-sqlserver`, database `<app>_test_db`). `dotnet.sh` joins `devnet` and passes `MSSQL_SA_PASSWORD`. Override with env `TEST_CONNECTION_STRING`.
- Mark each class `[Collection(ApiCollection.Name)]` and take `ApiFactory` in the constructor. The test database is reset once per run and shared, so create uniquely named data and don't assert on total row counts.
- Cover every acceptance criterion touching HTTP or the database, including 400 and 404 paths.

## Angular
- `ng.sh <app> npx ng test --watch=false` (Vitest). Specs live next to the source.
- `ng.sh <app> npx ng build --configuration production` must pass. It catches template errors the tests miss.
- Use `provideHttpClientTesting` and `HttpTestingController` to feed data, so specs don't need the API.

## Playwright — end to end (`e2e/`)
- Runs in the `devenv-playwright` container on `devnet`. `playwright.config.ts` maps `*.localhost` to traefik, so tests use the same URLs as a browser.
- **API checks: use `apiGet(page, '/api/...')`** from `e2e/tests/helpers/api.ts` (in-page `fetch`). Don't use the `request` fixture: it resolves `*.localhost` inside the container and fails with ECONNREFUSED.
- For health checks assert the body (`Healthy`), not only the status. A web fallback can answer 200 for a missing API.
- When a later milestone changes the UI on purpose, make older assertions specific (count buttons by name, not all buttons).
- Give regions and buttons accessible names (`aria-label="Delete <title>"`, a `<section aria-label>` per column), so tests can target them.
- Native dialogs: register `page.once('dialog', d => d.accept())` before the click.
- Selectors by role or label: `getByRole('button', { name: 'Save' })`, `getByLabel('Title')`. Add `data-testid` for lists and status text.
- Assertions prove the criterion (`toHaveText`, `toHaveCount`, `toHaveURL`), not just that a page loads.
- **Wait for data before a screenshot** (`await expect(list).toBeVisible()`). Otherwise the evidence shows a spinner, and the test still passes.
- The full gate is `verify.sh <app> [--evidence M<n>]`. For one test: `e2e.sh <app> --grep "name"` (as a job).
- Every run uses a new, empty `<app>_e2e_db`; the app's own data is never touched. While tests run, the app URL shows test data. `workers: 1` in `playwright.config.ts` runs specs one at a time against one database (keep it; the default runs spec files in parallel and makes empty-state tests flaky): use unique names for created data, and don't depend on test order.
- On failure: `e2e/test-results/*/test-failed-1.png` and the trace. Read the screenshot.

## Screenshot evidence
- `evidencePath(milestone, name)` from `e2e/tests/helpers/evidence.ts` writes to `docs/evidence/<M#>/<name>.png`.
- Existing evidence is not overwritten unless the run passes `--evidence` for that milestone.
- Name by what the file proves: `01-empty-list.png`, `02-created.png`, `03-validation-error.png`.
- `fullPage: true` for pages. Screenshot a dialog's locator for dialogs.
- **Open each key screenshot with Read** and confirm it matches the criterion before you commit it. A screenshot you haven't looked at is not evidence.
