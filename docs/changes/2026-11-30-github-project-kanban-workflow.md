# Change: Integrate GitHub Project #5 Kanban Sync into Agent Workflow and Sync v1.2.0 Board

- **ID:** `2026-11-30-github-project-kanban-workflow`
- **Date:** 2026-11-30
- **Author:** Antigravity, for the project owner
- **Type:** documentation
- **Status:** completed

## Reason

After adopting proportional planning, mandatory change records (`docs/changes/`), and pre-commit hooks, GitHub Project #5 (`https://github.com/users/KayesAshfaQ/projects/5`) was still out of sync with `master` (`v1.2.0` / Sprint 3 merged), and the agent workflow did not enforce updating the GitHub Project Kanban board after planning and upon task completion.

## Acceptance criteria

- GitHub Project #5 (`PVT_kwHOAxod_M4BC9SN`), issues, and milestones reflect `v1.2.0`:
  - Sprint 3 issues (`#15`, `#16`, `#17`, `#18`, `#24`, `#25`, `#26`, `#27`, `#31`, `#32`) are `CLOSED` and `Done` on Project #5.
  - Sprint 2 Milestone #1 and Sprint 3 Milestone #2 are `closed`.
  - Sprint 4 issues (`#29`, `#33`, `#34`, `#35`) are `Ready` on Project #5, and stale DB version references in `#33`, Milestone #3 (`DB v4`), and `#41` (`DB v5`) are corrected.
  - Sprint 5 and Sprint 6 issues (`#28`, `#36`–`#42`) remain in `Backlog`.
- A 5th canonical skill `.agents/skills/grocery-github-project/SKILL.md` (`<= 160` lines) defines the `Plan -> GitHub Project #5 Kanban -> Implement -> Change Record & Kanban Done` lifecycle.
- `AGENTS.md` (`<= 160` lines), `docs/AGENT_WORKFLOW.md`, existing canonical skills, `.github/copilot-instructions.md`, `docs/changes/README.md`, `docs/superpowers/plans/README.md`, `docs/CONTRIBUTING.md`, and `docs/FEATURES.md` are updated and consistent.
- Workflow unit tests (`scripts/tests/`), change-record validator (`scripts/validate_change_records.py`), and `git diff --check` pass cleanly, and the tracking GitHub issue for this change is closed and marked `Done` on Project #5.

## Implementation Plan

1. Initialize this change record (`Status: in_progress`) and create a tracking GitHub issue added to Project #5 (`In progress`, `P1`, `S`).
2. Sync Project #5 Kanban board, close Sprint 3 issues and Milestones #1–#2, promote Sprint 4 issues to `Ready`, and fix DB version references in `#33`, Milestone #3, and `#41`.
3. Create `.agents/skills/grocery-github-project/SKILL.md` with exact Project #5 field/option IDs, lifecycle gates, and offline fallback rules.
4. Update `AGENTS.md`, `docs/AGENT_WORKFLOW.md`, `.agents/skills/grocery-{feature-planning,change-record,verification-handoff}/SKILL.md`, `.github/copilot-instructions.md`, `docs/changes/README.md`, `docs/superpowers/plans/README.md`, `docs/CONTRIBUTING.md`, and `docs/FEATURES.md`.
5. Update `scripts/tests/test_agent_workflow_assets.py` to verify all 5 canonical skills and Kanban workflow references.
6. Run workflow unit tests and change-record validation, finalize this record (`Status: completed`), close the tracking issue and mark it `Done` on Project #5, and verify final board state.

## Changes

- **GitHub Project #5 & Issue Sync (`v1.2.0`):**
  - Created tracking issue `#43`, added it to Project #5 (`PVTI_lAHOAxod_M4BC9SNzhNIbjQ`, `P1`, `S`), tracked it in `In progress` during implementation, and closed it as `Done` upon completion.
  - Closed all 10 Sprint 3 issues (`#15`, `#16`, `#17`, `#18`, `#24`, `#25`, `#26`, `#27`, `#31`, `#32`) with completion comments referencing `v1.2.0` (`fb6a2c8`) and `docs/SPRINT_3_WALKTHROUGH.md`, and moved all 10 cards to `Done` (`98236657`) on Project #5.
  - Closed Sprint 2 Milestone #1 and Sprint 3 Milestone #2.
  - Promoted all 4 Sprint 4 (`v1.3.0`) issues (`#29`, `#33`, `#34`, `#35`) from `Backlog` to `Ready` (`61e4505c`), keeping Sprint 5 (`#36`–`#39`) and Sprint 6 (`#28`, `#40`–`#42`) in `Backlog`.
  - Updated `#33` and Milestone #3 description from `DB v3` / `Migration(2, 3)` to `DB v4` / `Migration(3, 4)`, and updated `#41` from `AppDatabase` v4 to `AppDatabase` v5.
- **5th Canonical Skill & Workflow Enforcement:**
  - Created `.agents/skills/grocery-github-project/SKILL.md` (68 lines) documenting Project #5 field/option IDs, the mandatory `Plan -> Kanban -> Implement -> Change Docs & Done` lifecycle, and offline fallback rules.
  - Updated `AGENTS.md`, `docs/AGENT_WORKFLOW.md` (overview, Antigravity onboarding, 6-stage Mermaid diagram, Stage 2, Stage 6, canonical skills table), `.agents/skills/grocery-feature-planning/SKILL.md`, `.agents/skills/grocery-change-record/SKILL.md`, `.agents/skills/grocery-verification-handoff/SKILL.md`, `.github/copilot-instructions.md`, `docs/changes/README.md`, `docs/superpowers/plans/README.md`, and `docs/CONTRIBUTING.md`.
- **Living Docs & Tests:**
  - Synced `docs/FEATURES.md` status table so Sprint 3 (`v1.2.0`) capabilities (`#15`, `#17`, `#18`, `#24`–`#27`, `#31`, `#32`) are `✅ Complete` and Recipes (`#33`) references `DB v4 schema`.
  - Updated `scripts/tests/test_agent_workflow_assets.py` to enforce all 5 canonical skills and `Project #5` / `Kanban` coverage in `AGENTS.md` and `docs/AGENT_WORKFLOW.md`.

## Files

- `.agents/skills/grocery-change-record/SKILL.md`
- `.agents/skills/grocery-feature-planning/SKILL.md`
- `.agents/skills/grocery-github-project/SKILL.md`
- `.agents/skills/grocery-verification-handoff/SKILL.md`
- `.github/copilot-instructions.md`
- `AGENTS.md`
- `docs/AGENT_WORKFLOW.md`
- `docs/CONTRIBUTING.md`
- `docs/FEATURES.md`
- `docs/changes/2026-11-30-github-project-kanban-workflow.md`
- `docs/changes/README.md`
- `docs/superpowers/plans/README.md`
- `scripts/tests/test_agent_workflow_assets.py`

## Verification

- **Passed:** `gh project item-list 5 --owner KayesAshfaQ --limit 100 --format json` — verified 38 total items: 26 `Done` (`#2`–`#18`, `#21`–`#27`, `#31`–`#32`, `#43`), 4 `Ready` (`#29`, `#33`, `#34`, `#35`), and 8 `Backlog` (`#28`, `#36`–`#42`).
- **Passed:** `gh api "repos/KayesAshfaQ/grocery_planner_app/milestones?state=all"` — verified Milestones #1 and #2 are `closed`, Milestones #3–#5 are `open`, and Milestone #3 description references `DB v4`.
- **Passed:** `python3 -m unittest discover -s scripts/tests -v` — Ran 17 tests, OK (5 workflow-asset tests + 12 validator tests).
- **Passed:** `python3 scripts/validate_change_records.py --files docs/changes/2026-11-30-github-project-kanban-workflow.md --require-completed` — exited 0.
- **Passed:** `python3 scripts/validate_change_records.py --require-completed` — exited 0 across all records.
- **Passed:** Read-only diff coverage check via `parse_change_record` + `validate_diff_coverage` against all modified/untracked paths from `git status --porcelain -uall` — `is_valid=True`, `errors=[]` (13 of 13 paths covered).
- **Passed:** `git diff --check` — exited 0 with no whitespace errors.
- **Passed:** `git diff --name-only lib/ test/` — empty output (zero Dart/Flutter source or test files modified).
- **Not Run:** `flutter analyze` and `flutter test` — not run because zero Dart/Flutter source, test, or `pubspec.yaml` files were created or modified.

## Related artifacts

- GitHub Project #5: `https://github.com/users/KayesAshfaQ/projects/5`
- Tracking GitHub Issue: `#43` (`https://github.com/KayesAshfaQ/grocery_planner_app/issues/43`, `CLOSED`, Project #5 `Done`)
- Updated Sprint 4 / Sprint 6 Issues: `#33` (`DB v4`), `#41` (`DB v5`)
- Prior workflow record: `docs/changes/2026-11-30-agent-workflow-and-doc-conventions.md`

## Handoff

- All 13 modified/created files are verified and ready in the working tree on `master`; GitHub Project #5, issues, and milestones are synced (`#43` closed and `Done`).
- Next action: stage and commit with the required `Change-Record:` trailer:
  ```bash
  git add -A && git commit -m "docs(workflow): integrate GitHub Project #5 Kanban sync and update v1.2.0 board" \
    -m "Change-Record: docs/changes/2026-11-30-github-project-kanban-workflow.md"
  ```
