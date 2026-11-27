# Git conventions

- One repo per app at `~/Work/<app>`, branch `main`.
- Commit after **each step** of the loop. A milestone usually produces 6–9 commits. Never let uncommitted work sit across steps.
- Use Conventional Commits with the milestone as scope:

| Type | Use for | Example |
|---|---|---|
| `docs` | PLAN.md, MILESTONES.md, README | `docs: add milestones` |
| `chore` | scaffolding, tooling, ignore rules | `chore(M0): add docker and e2e scaffolding` |
| `test` | tests (incl. failing tests added first, and evidence) | `test(M1): capture screenshot evidence` |
| `feat` | backend, migration, frontend implementation | `feat(M1): implement task list API` |
| `fix` | fixes found while testing | `fix(M1): return 404 for unknown task` |

- Subject in imperative mood, ≤72 chars. Body optional; add one only when the why isn't obvious.
- Stage explicit paths (`git add src/... tests/...`) after checking `git status`. Don't commit `.env`, `bin/`, `obj/`, `node_modules/`, `dist/`, `test-results/`.
- End each commit message with the `Co-Authored-By` trailer required by the session instructions.
- Don't rewrite history, amend, or push unless the user asks.
- Pass the same trailer to `new-app.sh` through `COMMIT_TRAILER`.
