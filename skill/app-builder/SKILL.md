---
name: app-builder
description: Plan, build, deploy and validate local full-stack apps — .NET 10 Web API (clean architecture, xUnit), SQL Server with EF Core, Angular with Tailwind — on the Docker dev environment at ~/Work/dev-env, each served at http://<app>.localhost. Use when the user wants to create, extend, deploy or test an app, plan it, split it into milestones, run Playwright tests, or collect screenshot evidence. Commits after every step.
---

# app-builder

New app: **preflight → plan → milestones → scaffold → per-milestone loop → finish**. Every change is committed step by step.
Existing app: start at **Resuming or extending an app**.

Read the reference files only when the phase needs them:
- `references/architecture.md` — layering, conventions, what the scaffold produces (Phase 3–4)
- `references/testing.md` — xUnit, Playwright, evidence rules (Phase 4)
- `references/plan-template.md`, `references/milestones-template.md` — Phase 1–2
- `references/git-conventions.md` — commit messages
- Troubleshooting: `~/Work/dev-env/README.md`

This skill is versioned in `~/Work/dev-env/skill/app-builder` (`~/.claude/skills/app-builder` links to it). After changing scripts or templates, run `scripts/selftest.sh` as a job and commit in dev-env.

## Ground rules

- **Long commands run as jobs**: `~/Work/dev-env/scripts/job.sh start <name> -- <cmd>`, then `job.sh wait <name> <seconds>` with a Bash `timeout` greater than that (e.g. `540` and `600000`). Never write `until`/`while` polling loops, and never use `pgrep -f` or `pkill -f` (they match their own command line).
- **Check before each step**: `~/Work/dev-env/scripts/status.sh`. Report running jobs and stray processes, and stop only what this session started.
- **Never install .NET, Node or Angular on the host.** Use the wrappers; they run in containers with cached packages.
- Use absolute paths. Don't `cd` into a folder you are about to delete.
- Don't push, rewrite history, or commit secrets, `bin/`, `obj/`, `node_modules/`, `dist/`, `test-results/` (`.gitignore` covers these).

## Resuming or extending an app

Use this when `~/Work/<app>/.git` exists and has `docs/MILESTONES.md`. Skip Phases 0–3.

1. Run `env-up.sh` and `status.sh`. Read `docs/PLAN.md`, `docs/MILESTONES.md`, `git log --oneline` and `git status`. Report uncommitted changes before touching them.
2. Confirm the baseline: run `verify.sh <app>` as a job. Fix or report failures before adding anything.
3. New work: add it to `PLAN.md` and as a new milestone in `MILESTONES.md`, commit `docs: plan M<n>`. Unfinished milestone: continue at its first incomplete step.
4. Continue with Phase 4. Update tests of older milestones only when their behavior intentionally changed.

A repository without `docs/MILESTONES.md` wasn't built by this skill: stop and ask.

## Phase 0 — Preflight (new app)

1. `~/Work/dev-env/scripts/env-up.sh` (healthy shared services).
2. Pick a kebab-case app name (`task-board`). Confirm it with the user if not given. It sets the URL, folder and DB name.
3. `~/Work/<app>` must not exist, or contain only `docs/`. If it is already a repository, see "Resuming or extending". If it has other files, stop and ask.
4. `mkdir -p ~/Work/<app>/docs`. The plan and milestones live here and are committed before the scaffold.

## Phase 1 — Plan

1. Ask only about high-impact unknowns (AskUserQuestion, 1–3 questions: auth? multi-user? core entities?). Choose sensible defaults for the rest and state them.
2. Write `~/Work/<app>/docs/PLAN.md` (template in `references/plan-template.md`). Don't commit yet: Phase 3 commits it.

## Phase 2 — Milestones

1. Write `docs/MILESTONES.md`: ordered vertical slices. M0 is the foundation (scaffold + health + smoke test). Each later milestone is one user-visible capability (API + DB + UI + tests). Template: `references/milestones-template.md`.
2. Acceptance criteria must be observable (status code, visible text, row count).
3. Don't commit yet. Phase 3 commits both files as `docs: add project plan and milestones`.

## Phase 3 — Scaffold (one command)

```bash
~/Work/dev-env/scripts/job.sh start new-<app> -- env COMMIT_TRAILER="<Co-Authored-By line from session instructions>" ~/Work/dev-env/scripts/new-app.sh <app>
~/Work/dev-env/scripts/job.sh wait new-<app> 540      # Bash timeout 600000
```

`new-app.sh` creates, with one commit per step: the repo (committing `docs/` first), `.gitignore`; the Docker and e2e scaffolding; the .NET solution (Domain, Application, Infrastructure, Api, UnitTests, IntegrationTests); an example feature with a health endpoint; an EF migration; the Angular app with Tailwind; a Playwright smoke test. It then verifies `dotnet test`, `ng test` and `ng build`, and exits non-zero if any fails. Cold: ~2–4 min. Warm: ~2 min.

If it fails, read the log, fix the cause, clear the half-made app with `app-remove.sh <app> --yes` (this deletes `docs/` too, so copy the plan out first), and rerun.

The example feature (Greetings) is a pattern to copy, not a deliverable. Read it first, then remove it in the first real milestone with `remove-example.sh` (Phase 4). The title and API status live in the app shell (`app.html`) and stay.

Then deploy and check it:
```bash
~/Work/dev-env/scripts/job.sh start deploy-<app> -- ~/Work/dev-env/scripts/app-up.sh <app>
~/Work/dev-env/scripts/job.sh wait deploy-<app> 540   # must succeed before testing
~/Work/dev-env/scripts/job.sh start e2e-<app> -- ~/Work/dev-env/scripts/e2e.sh <app>
~/Work/dev-env/scripts/job.sh wait e2e-<app> 540
```
Both waits must exit 0 (`app-up.sh` already checks `/api/health`).

Close M0: open `docs/evidence/M0/home.png` with Read, commit it (`test(M0): capture screenshot evidence`), tick M0 in `docs/MILESTONES.md` and commit `docs(M0): mark milestone complete`.

## Phase 4 — Per-milestone loop

Each numbered step is its own commit. Don't batch. In the first real milestone, run `~/Work/dev-env/scripts/remove-example.sh <app>` **before step 1** and commit `refactor(M1): remove example feature`. It leaves a building app with a placeholder home page, and refuses if the example was edited. Your first migration is then `Init`.

1. **Tests first**: xUnit unit tests in `tests/<App>.UnitTests`, integration tests in `tests/<App>.IntegrationTests` (see `references/testing.md`). Run `~/Work/dev-env/scripts/dotnet.sh <app> test -nologo`. New tests must fail for the right reason (add unit tests only where there is domain logic). Commit `test(M<n>): ...`.
2. **Backend**: Domain → Application → Infrastructure → Api. Keep controllers thin. Run tests until green. Commit `feat(M<n>): ...`.
3. **Migration** (when the schema changes): `~/Work/dev-env/scripts/ef.sh <app> migrations add <Name>`. Commit `feat(M<n>): add <name> migration`. Migrations apply at API startup in Development.
4. **Frontend**: feature folder `web/src/app/features/<feature>/` (standalone components, a service calling `/api`, a lazy route, and a spec for the new behavior). Run `~/Work/dev-env/scripts/ng.sh <app> npx ng test --watch=false` and `ng.sh <app> npx ng build`. Commit `feat(M<n>): ...`.
5. **Playwright**: write `e2e/tests/<feature>.spec.ts` for the acceptance criteria.
6. **Gate**: run `verify.sh <app> --evidence M<n>` as a job. It runs `dotnet test`, `ng test`, `ng build`, deploy and Playwright, stops at the first failure and prints a summary. On failure read the log it names (and `e2e/test-results/` for browser failures), fix, rerun. Commit `test(M<n>): ...`. Use plain `verify.sh <app>` for regression runs.
7. **Evidence**: screenshots through `evidencePath('M<n>', '<name>')`, written to `docs/evidence/M<n>/`. Earlier milestones' files are kept unless you pass `--evidence` for them. **Open each key screenshot with Read** and confirm it shows what the criterion says (data present, no spinner, no error). Commit `test(M<n>): capture screenshot evidence`.
8. **Close**: tick the milestone in `docs/MILESTONES.md`, list the evidence, note test counts. Commit `docs(M<n>): mark milestone complete`.

## Phase 5 — Finish

Report: URL, milestones done, test counts (xUnit, Angular, Playwright), evidence paths, open items. Leave containers running unless the user asks to stop. Run `status.sh` and report anything still running.

## Removing an app

Only when the user asks: `~/Work/dev-env/scripts/app-remove.sh <app> --yes` deletes the folder (and its git history), containers, images and its databases. It can't be undone.

## Done means

A milestone is done only when `verify.sh` exits 0 and the evidence screenshots were opened and checked. A failed step gets fixed in the same step, never skipped.
