# Implementation Plans (`docs/superpowers/plans/`)

This directory stores **Tier 3** step-by-step implementation plans for approved
architectural, schema-migration, cross-feature, or sprint-level work in Grocery
Planner App.

## When an Implementation Plan is Required

- **Tier 1 (Trivial / Single-file):** No separate plan file; capture plan in the
  change record's `## Acceptance criteria` and `## Changes`.
- **Tier 2 (Multi-file / Feature Component):** Include a `## Implementation Plan`
  section inside `docs/changes/YYYY-MM-DD-<slug>.md`.
- **Tier 3 (Cross-feature / Architectural / DB Migration):** After the design
  spec in `docs/superpowers/specs/YYYY-MM-DD-<slug>-design.md` is approved,
  author the execution plan here as `docs/superpowers/plans/YYYY-MM-DD-<slug>.md`.

## Naming & Format

- **Filename:** `docs/superpowers/plans/YYYY-MM-DD-<slug>.md` (Asia/Dhaka date)
- **Header:**

```markdown
# <Feature Name> Implementation Plan

- **Date:** YYYY-MM-DD
- **Status:** Proposed | In Progress | Completed
- **Specification:** [<slug>-design](../specs/YYYY-MM-DD-<slug>-design.md)
- **Change record:** [YYYY-MM-DD-<slug>](../../changes/YYYY-MM-DD-<slug>.md)
- **GitHub Issue / Project #5:** #<number> (Kanban: Ready | In progress | Done)

**Goal:** One sentence describing what this builds.
**Architecture:** 2-3 sentences covering Clean Architecture layers, BLoC, Floor/DI/GoRouter impact.
**Tech Stack:** Flutter, flutter_bloc, Floor, GetIt, GoRouter, mocktail, bloc_test.
```

- **Tasks:** Use bite-sized checkbox (`- [ ]` / `- [x]`) TDD steps with explicit
  file paths and verification commands.
- **Execution & Handoff Sections:** Include `## Execution log`,
  `## Final implementation decisions`, `## Verification`, and `## Handoff` so
  decisions and outcomes are preserved in Git.
- **Kanban Sync:** Update [GitHub Project #5](https://github.com/users/KayesAshfaQ/projects/5)
  after planning (`Ready` or `In progress`) and upon completion (`Done` + issue
  closure) per `grocery-github-project`.

## Antigravity & Multi-Agent Rule

Antigravity's local implementation-plan and walkthrough artifacts are review
surfaces. Always persist approved design decisions, plan revisions, and exact
verification evidence into the repository plan and `docs/changes/` record, and
link them under `## Related artifacts`. Another agent must be able to resume
from repository files and the working diff without access to local tool state.
