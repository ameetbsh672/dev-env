# MILESTONES.md template

```markdown
# <App Name> — Milestones

Status legend: [ ] not started · [~] in progress · [x] done

## M0 — Foundation  [ ]
**Goal:** the skeleton runs at http://<app>.localhost.
**Scope:** solution + layers, Angular shell, compose, /api/health, one smoke test.
**Acceptance criteria**
- AC-0.1 `GET /api/health` returns 200 through traefik.
- AC-0.2 Home page renders the app name.
**Tests:** xUnit health test; Playwright `smoke.spec.ts`.
**Evidence:** `docs/evidence/M0/home.png`
**Commits:** _(filled in as you go)_

## M1 — <Capability>  [ ]
**Goal:** <user-visible outcome>.
**Scope:** entities, endpoints, migration, UI feature <name>.
**Depends on:** M0
**Acceptance criteria**
- AC-1.1 …
- AC-1.2 …
**Tests:** unit: …; integration: …; ng: …; e2e: `<feature>.spec.ts`.
**Evidence:** `docs/evidence/M1/<name>.png` (list each)
**Commits:** _(filled in as you go)_
```

Rules for writing milestones:
- Vertical slices: each one is usable on its own.
- Acceptance criteria are observable (status code, visible text, row count), not "code is clean".
- Every milestone that has UI lists at least one screenshot.
