# Design Specifications (`docs/superpowers/specs/`)

This directory stores **Tier 3** design specifications for major cross-feature,
architectural, database-schema-migration, or sprint-level changes in Grocery
Planner App.

## When a Design Spec is Required

Create a design specification before implementation whenever a task falls under
**Tier 3** in our proportional planning rubric (see
[`AGENTS.md`](../../../AGENTS.md) and [`docs/AGENT_WORKFLOW.md`](../../AGENT_WORKFLOW.md)):

- Cross-feature or multi-layer architectural changes
- Floor SQLite database schema changes requiring an `AppDatabase` version bump
  and `Migration(n, n+1)`
- Navigation shell or theme/design-system overhauls
- Sprint-wide feature initiatives

Smaller changes use **Tier 1** (plan directly in `## Acceptance criteria` /
`## Changes`) or **Tier 2** (`## Implementation Plan` inside
`docs/changes/YYYY-MM-DD-<slug>.md`).

## Naming & Lifecycle

- **Filename:** `docs/superpowers/specs/YYYY-MM-DD-<slug>-design.md` (Asia/Dhaka date)
- **Approval Gate:** Obtain explicit user approval before beginning Tier 3
  implementation or writing the corresponding Tier 3 implementation plan.
- **Linkage:** Link the spec from both the Tier 3 implementation plan and the
  `## Related artifacts` section of the corresponding `docs/changes/` record.

## Required Structure

Include the following header metadata and sections:

```markdown
# <Feature or Initiative> — Design Specification

- **Date:** YYYY-MM-DD
- **Owner:** <Project Owner / Agent>
- **Status:** Proposed | Approved (YYYY-MM-DD)
- **Change record:** [YYYY-MM-DD-<slug>](../../changes/YYYY-MM-DD-<slug>.md)

## Purpose & Decisions
## Scope & Non-Goals
## Architecture & Data / Schema Impact
## UI / Research References
## Decision History
## Acceptance Criteria
```

If the design touches Floor SQLite models or DAOs, document the exact table,
column, index, and `Migration(n, n+1)` strategy under **Architecture & Data /
Schema Impact**.
