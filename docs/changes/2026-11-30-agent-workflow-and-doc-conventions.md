# Change: Adopt Justify Agent Workflow, Change Records, and Documentation Conventions

- **ID:** `2026-11-30-agent-workflow-and-doc-conventions`
- **Date:** 2026-11-30
- **Author:** Antigravity, for the project owner
- **Type:** documentation
- **Status:** completed

## Reason

Adapt the agent documentation, proportional planning, mandatory change-record,
canonical skill, and deterministic validation workflow from `/Users/kays/dev/justify`
into `grocery_planner_app` so Antigravity (CLI and IDE) and other coding agents
(Codex, Claude Code, OpenCode, GitHub Copilot) follow one consistent, Git-verifiable
process whenever creating features or making changes.

## Acceptance criteria

- Root `AGENTS.md` exists (`<= 160` lines) and defines Flutter Clean Architecture
  guardrails, proportional planning (Tiers 1–3), mandatory change records,
  living-docs sync, and canonical skills.
- Multi-agent adapters (`CLAUDE.md`, `.claude/skills` symlink, `opencode.json`,
  and updated `.github/copilot-instructions.md`) point to the unified workflow.
- Canonical skills (`grocery-change-record`, `grocery-feature-planning`,
  `grocery-debugging`, `grocery-verification-handoff`) live in `.agents/skills/`
  (`<= 160` lines each with valid YAML frontmatter).
- Convention docs (`docs/AGENT_WORKFLOW.md`, `docs/changes/README.md`,
  `docs/superpowers/specs/README.md`, `docs/superpowers/plans/README.md`) and
  references in `README.md` and `docs/CONTRIBUTING.md` are complete and linked.
- Deterministic validator (`scripts/validate_change_records.py`), opt-in pre-commit
  hook (`scripts/hooks/pre-commit`, `scripts/install-git-hooks.sh`), GitHub Actions
  workflow (`.github/workflows/change-records-ci.yml`), and stdlib `unittest` suite
  (`scripts/tests/`) pass all checks and verify full file coverage.

## Implementation Plan

1. Create `docs/changes/README.md`, `docs/superpowers/specs/README.md`,
   `docs/superpowers/plans/README.md`, and initialize this change record.
2. Create concise root `AGENTS.md` and multi-agent adapters (`CLAUDE.md`,
   `.claude/skills` relative symlink, `opencode.json`, `.github/copilot-instructions.md`).
3. Create the four canonical skills under `.agents/skills/grocery-*/SKILL.md`.
4. Author `docs/AGENT_WORKFLOW.md` and update `README.md` and `docs/CONTRIBUTING.md`.
5. Implement `scripts/validate_change_records.py`, Git pre-commit hook scripts,
   `.github/workflows/change-records-ci.yml`, and stdlib `unittest` unit tests.
6. Finalize this change record with exact file list and verification evidence.

## Changes

- Created root `AGENTS.md` (71 lines) defining Grocery Planner App's Flutter Clean
  Architecture overview, setup/test gates, BLoC/Floor/`AppEventBus`/DRY guardrails,
  proportional planning rubric (Tiers 1–3), mandatory change-record rules, living
  docs sync, Antigravity artifact handoffs, and the 4 canonical skills.
- Added multi-agent adapters: `CLAUDE.md` (`@AGENTS.md` and `@docs/changes/README.md`),
  relative symlink `.claude/skills -> ../.agents/skills`, `opencode.json`, and an
  upfront workflow section in `.github/copilot-instructions.md` preserving all
  existing Flutter architectural rules.
- Created the 4 canonical skills in `.agents/skills/`: `grocery-change-record`,
  `grocery-feature-planning`, `grocery-debugging`, and `grocery-verification-handoff`.
- Authored `docs/AGENT_WORKFLOW.md`, `docs/changes/README.md`,
  `docs/superpowers/specs/README.md`, and `docs/superpowers/plans/README.md`, and
  updated `README.md` and `docs/CONTRIBUTING.md` to link the new workflow.
- Added stdlib-only `scripts/validate_change_records.py` (with historical baseline
  `c5bc5a1008f52825d0686c192356acc864612287`), `scripts/hooks/pre-commit`,
  `scripts/install-git-hooks.sh`, `.github/workflows/change-records-ci.yml`, and
  17 stdlib `unittest` cases under `scripts/tests/`.

## Files

- `.agents/skills/grocery-change-record/SKILL.md`
- `.agents/skills/grocery-debugging/SKILL.md`
- `.agents/skills/grocery-feature-planning/SKILL.md`
- `.agents/skills/grocery-verification-handoff/SKILL.md`
- `.claude/skills`
- `.github/copilot-instructions.md`
- `.github/workflows/change-records-ci.yml`
- `AGENTS.md`
- `CLAUDE.md`
- `README.md`
- `docs/AGENT_WORKFLOW.md`
- `docs/CONTRIBUTING.md`
- `docs/changes/2026-11-30-agent-workflow-and-doc-conventions.md`
- `docs/changes/README.md`
- `docs/superpowers/plans/README.md`
- `docs/superpowers/specs/README.md`
- `opencode.json`
- `scripts/hooks/pre-commit`
- `scripts/install-git-hooks.sh`
- `scripts/tests/__init__.py`
- `scripts/tests/test_agent_workflow_assets.py`
- `scripts/tests/test_validate_change_records.py`
- `scripts/validate_change_records.py`

## Verification

- **Passed:** `python3 -m unittest discover -s scripts/tests -v` — Ran 17 tests in 0.002s, OK (12 validator tests + 5 workflow-asset tests).
- **Passed:** `python3 scripts/validate_change_records.py --files docs/changes/2026-11-30-agent-workflow-and-doc-conventions.md --require-completed` — exited 0 (`Successfully validated 1 change record file(s)`).
- **Passed:** `python3 scripts/validate_change_records.py --require-completed` — exited 0 (`Successfully validated 1 change record file(s)`).
- **Passed:** Read-only diff coverage check via `parse_change_record` + `validate_diff_coverage` against all modified/untracked paths from `git status --porcelain -uall` — `is_valid=True`, `errors=[]` (23 of 23 paths covered).
- **Passed:** `git diff --check` — exited 0 with no whitespace errors.
- **Passed:** `git diff --name-only lib/ test/` — empty output (zero Flutter application/test files modified).
- **Not Run:** `flutter analyze` and `flutter test` — not run because zero Dart/Flutter source, test, or `pubspec.yaml` files were created or modified.

## Related artifacts

- Reference workflow source: `/Users/kays/dev/justify` (`AGENTS.md`, `docs/AGENT_WORKFLOW.md`, `docs/changes/README.md`, `scripts/validate_change_records.py`).
- Historical sprint docs preserved unchanged: `docs/SPRINT_3_PLAN.md`, `docs/SPRINT_3_IMPLEMENTATION_PLAN.md`, `docs/SPRINT_3_WALKTHROUGH.md`.

## Handoff

- All workflow documentation, adapters, skills, validator, hooks, CI workflow, and unit tests are in place and uncommitted in the working tree on `sprint_3`.
- Optional local hook setup: run `./scripts/install-git-hooks.sh` to enable pre-commit change-record validation (`git config core.hooksPath scripts/hooks`).
- Next action: stage all 23 files and commit with the required trailer:
  ```bash
  git add -A && git commit -m "docs(workflow): adopt proportional planning, change records, and AGENTS.md" \
    -m "Change-Record: docs/changes/2026-11-30-agent-workflow-and-doc-conventions.md"
  ```
