# PLAN.md template

```markdown
# <App Name> — Plan

## Goal
One paragraph: what problem this solves and for whom.

## Users & roles
- <role>: <what they do>

## User stories
- As a <role>, I can <action>, so that <benefit>.  (number them: US-1, US-2 …)

## Domain model
| Entity | Key fields | Relations | Invariants |
|---|---|---|---|

## API (base path /api)
| Method | Route | Purpose | Request | Response |
|---|---|---|---|---|
| GET | /api/health | health check | — | 200 |

## UI (Angular)
| Route | Feature | Shows / does |
|---|---|---|

## Non-functional
- Local only, runs via dev-env (Docker). No auth unless stated below.
- Validation errors returned as ProblemDetails (400).
- Accessibility: keyboard-usable forms, labels on inputs.

## Non-goals
- …

## Assumptions
- …

## Risks / open questions
- …
```
