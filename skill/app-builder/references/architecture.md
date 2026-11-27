# Architecture and conventions

`new-app.sh` produces this layout. Replace `<App>` with the PascalCase name, `<app>` with the kebab name.

## Backend (.NET 10, clean architecture)

```
src/<App>.Domain/          entities, value objects, rules. No dependencies.
src/<App>.Application/     use cases (services), DTOs, interfaces (repositories)
src/<App>.Infrastructure/  EF Core DbContext, entity configurations, migrations, repository implementations
src/<App>.Api/             controllers, DI composition, Program.cs
tests/<App>.UnitTests/           Domain + Application, no I/O
tests/<App>.IntegrationTests/    the real API against SQL Server
```

Dependency rule: Api → Application → Domain, Infrastructure → Application → Domain. Domain never references EF or ASP.NET.

Conventions:
- Controllers: `[ApiController]`, route `api/[controller]`, one Application call per action, return `ActionResult<T>`.
- Validation errors → `ProblemDetails` 400; missing → 404.
- Enums travel as names: add `JsonStringEnumConverter(allowIntegerValues: false)` in `AddJsonOptions`, and make required enum request fields nullable with `[Required]`.
- Each layer exposes `Add<Layer>(IServiceCollection, ...)`; `Program.cs` only composes.
- EF: one `IEntityTypeConfiguration<T>` per entity, applied from the assembly. No data annotations on domain entities.
- Migrations run at startup in Development (`Program.cs`).
- Health: `MapHealthChecks("/api/health")`.
- `Directory.Build.props` (from the template) sets nullable, implicit usings, and audits direct packages only.

### Versions (pinned in `~/Work/dev-env/.env`)
| Thing | Version | Why |
|---|---|---|
| .NET SDK / runtime | 10.0 | |
| EF Core packages, `dotnet-ef` | 10.0.0 | EF 11 targets net11 and won't restore |
| `Microsoft.Extensions.DependencyInjection.Abstractions` | 10.0.0 | needed in Application for `IServiceCollection` |
| `Microsoft.EntityFrameworkCore.Design` | 10.0.0 | must be in the startup project (Api) |
| Angular CLI | 22 | `ANGULAR_CLI_MAJOR` |
| Tailwind | 4.x with `@tailwindcss/postcss` | `.postcssrc.json` + `@import "tailwindcss";` |
| Playwright | 1.49.0 | must match the container image |
| SQL Server | 2022 | |
| Traefik | v3.6 | v3.5 and older fail against Docker 29 |

## Frontend (Angular)

```
web/src/app/
  core/api/          API base URL, shared services (health)
  shared/components/ reusable UI
  features/<feature>/
    pages/           routed components
    components/      feature-only components
    services/        calls to /api/<feature>
    models/          interfaces matching the API DTOs
    <feature>.routes.ts   lazy-loaded routes
```

- Standalone components, `ChangeDetectionStrategy.OnPush`, signals for local state.
- API calls use relative `/api/...`. Same origin, so no CORS and no environment switching.
- Every page has an `<h1>`. Form controls have labels (`getByLabel` works in Playwright).
- Tailwind utilities in templates. Extract a shared component rather than writing `@apply` rules.

## Adding a feature (pattern from the example)
1. Domain entity with invariants (`Greeting`).
2. Application service and an interface for persistence.
3. Infrastructure: configuration, repository, DI registration.
4. Api: controller route, DTO.
5. Migration (`ef.sh`).
6. Angular: model, service, page, lazy route.
7. Tests at each layer.

## Replacing the example (first real milestone)
Delete:
- `src/<App>.{Domain,Application,Infrastructure}/Greetings/`
- `src/<App>.Api/Controllers/GreetingsController.cs`
- `src/<App>.Infrastructure/Persistence/Migrations/` (all files; then create a fresh `Init` with `ef.sh`)
- `tests/<App>.UnitTests/GreetingTests.cs`
- `web/src/app/features/greetings/`

Edit:
- `AppDbContext.cs`: swap the `DbSet`
- `Application/DependencyInjection.cs` and `Infrastructure/DependencyInjection.cs`: swap registrations
- `IntegrationTests/ApiTests.cs`: remove the greetings test and its record
- `web/src/app/app.routes.ts`: point at the new feature. Keep the app `<h1>` and the health status (`data-testid="health-status"`) on the home page, since the smoke test uses them
- `e2e/tests/smoke.spec.ts`: replace the `greeting-list` wait with an element of the new page

Check nothing is left: `grep -ri greeting src tests web/src e2e/tests` prints nothing.
Then deploy with `app-up.sh` and test with `e2e.sh <app> --fresh` (the old tables go with the old database).
