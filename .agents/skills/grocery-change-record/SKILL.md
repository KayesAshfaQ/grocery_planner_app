---
name: grocery-change-record
description: Create, update, or validate a mandatory Grocery Planner App change record under docs/changes/YYYY-MM-DD-<slug>.md. Use before modifying code or tests, when updating in-flight changes, or when finalizing verification for commit.
---

# Grocery Change Record Skill

## When to Use

Every intentional repository change requires a change record under `docs/changes/YYYY-MM-DD-<slug>.md`. Use this skill whenever you:
- Start a new feature, bugfix, refactor, documentation update, or configuration change.
- Modify files during an ongoing change.
- Sync living docs (`CHANGELOG.md`, `docs/FEATURES.md`, `docs/ROADMAP.md`, `docs/ARCHITECTURE.md`).
- Validate change records before committing.

## Step-by-Step Procedure

### 1. Initialize Record
Create `docs/changes/YYYY-MM-DD-<slug>.md` using the Asia/Dhaka date (`YYYY-MM-DD`):

```markdown
# Change: <Short Title>

- **ID:** `YYYY-MM-DD-<slug>`
- **Date:** YYYY-MM-DD
- **Author:** <Your Name or Agent Name>, for the project owner
- **Type:** feature | fix | refactor | documentation | configuration | dependency | operations
- **Status:** in_progress
```

### 2. Fill Required Headings
Populate all 7 required `##` headings (never leave empty or placeholder markers):
1. `## Reason`: Request, bug symptom, or architectural driver.
2. `## Acceptance criteria`: Concrete, observable conditions for completion.
3. `## Changes`: Resulting changes, implementation decisions, and living-doc updates.
4. `## Files`: Exact repository-relative paths as backtick-enclosed bullet items, including the record itself:
   - `- \`docs/changes/YYYY-MM-DD-<slug>.md\``
   - `- \`lib/features/...\``
5. `## Verification`: Exact commands and Passed/Failed/Skipped/Not Run outcomes (or why Flutter checks do not apply for docs-only changes).
6. `## Related artifacts`: Links to `docs/superpowers/specs/`, `docs/superpowers/plans/`, GitHub Issue `#<num>` + Project #5 Kanban card, or `None`.
7. `## Handoff`: Remaining work, uncommitted status, next action, or completion summary.

For Tier 2 (multi-file / component) work, also add a `## Implementation Plan` section with bite-sized TDD steps.

### 3. Verify Coverage
Run the deterministic validator before committing:

```bash
python3 scripts/validate_change_records.py --staged --require-completed
```

### 4. Finalize Commit & Sync Kanban
Set `Status: completed`, ensure every modified file is listed under `## Files`, sync living docs, move the linked GitHub Project #5 Kanban card to `Done` (or `In review` for open PRs) and close the issue per `grocery-github-project` (or note pending sync in `## Handoff` if offline), then commit with the required trailer:

```bash
git commit -m "<type>(<scope>): <summary>" \
  -m "Change-Record: docs/changes/YYYY-MM-DD-<slug>.md"
```
