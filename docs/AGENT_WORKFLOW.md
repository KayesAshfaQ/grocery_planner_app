# Grocery Planner App Agentic Development Workflow

> **The End-to-End Developer & Agent Onboarding Guide**  
> How humans and AI coding agents plan, build, verify, and document changes in `grocery_planner_app`.

---

## 1. Overview & Philosophy

Grocery Planner App uses a **lightweight, direct-agent engineering model** adapted from our multi-agent documentation standard. Rather than relying on hidden conversation state or tool-specific prompt loops that drift across sessions, repository truth is established directly through:

1. **A Universal Instruction Entrypoint:** Root [`AGENTS.md`](../AGENTS.md) (kept concise at $\le 160$ lines) plus thin tool-specific adapters (`CLAUDE.md`, `.claude/skills/`, `opencode.json`, `.github/copilot-instructions.md`).
2. **Canonical Project Skills (`.agents/skills/`):** Standardized, repeatable procedures for change records, proportional planning, Flutter Clean Architecture debugging, and verification handoffs.
3. **Proportional Planning:** Planning depth scales dynamically to change scope (Tier 1, Tier 2, Tier 3).
4. **Mandatory Change Records (`docs/changes/`):** Deterministic audit trail of every intentional code, test, documentation, dependency, or configuration change.
5. **Living Docs & Deterministic Quality Gates:** Synchronized `CHANGELOG.md` / `docs/FEATURES.md` / `docs/ROADMAP.md` / `docs/ARCHITECTURE.md`, opt-in local Git pre-commit hooks, [`scripts/validate_change_records.py`](../scripts/validate_change_records.py), and GitHub Actions CI.

### Tool Support Matrix

| Agent Tool | Adapter Location | Discovery & Capabilities |
| :--- | :--- | :--- |
| **Antigravity (CLI and IDE)** | Native [`AGENTS.md`](../AGENTS.md) and [`.agents/skills/`](../.agents/skills/) | Discovers root instructions and the four canonical skills natively, with explicit skill invocation and durable repository handoffs. |
| **Codex (CLI)** | [`AGENTS.md`](../AGENTS.md), [`.agents/skills/`](../.agents/skills/) | Natively reads `AGENTS.md` and loads `.agents/skills/*/SKILL.md`. |
| **Claude Code** | [`CLAUDE.md`](../CLAUDE.md), [`.claude/skills/`](../.claude/skills/) | Imports `@AGENTS.md` and `@docs/changes/README.md`, with `.claude/skills` symlinked to `.agents/skills`. |
| **OpenCode** | [`opencode.json`](../opencode.json) | Loads `AGENTS.md` and `docs/changes/README.md` automatically. |
| **GitHub Copilot** | [`.github/copilot-instructions.md`](../.github/copilot-instructions.md) | Combines the workflow/change-record contract with detailed Flutter Clean Architecture, BLoC, and UI patterns. |

---

## 2. Day-1 Developer Setup

Complete this quick setup from the repository root before making your first change:

```bash
# 1. Install Flutter dependencies
flutter pub get

# 2. Install the opt-in local Git pre-commit hook
./scripts/install-git-hooks.sh

# 3. Verify workflow and validator unit tests
python3 -m unittest discover -s scripts/tests -v
```

### What does `./scripts/install-git-hooks.sh` do?
It sets `git config core.hooksPath scripts/hooks`. Before any commit is created locally, [`scripts/hooks/pre-commit`](../scripts/hooks/pre-commit) runs:

```bash
python3 scripts/validate_change_records.py --staged --require-completed
```

This prevents accidentally committing staged files without a matching, completed change record in `docs/changes/`.

---

### Antigravity CLI and IDE

Open **the repository root** as the workspace in either Antigravity CLI or IDE. Antigravity natively discovers [`AGENTS.md`](../AGENTS.md) and workspace skills in [`.agents/skills/`](../.agents/skills/). Existing Flutter architectural details in [`.github/copilot-instructions.md`](../.github/copilot-instructions.md) and [`docs/ARCHITECTURE.md`](ARCHITECTURE.md) remain authoritative for implementation patterns. No duplicate `GEMINI.md` or legacy workflow folder is required.

**CLI setup and discovery:**

```bash
agy --version
agy --mode plan --sandbox
```

In a planning session, you can verify discovery with: *"List the four Grocery Planner workspace skills and their source paths, and summarize the proportional planning and Floor migration rules from `AGENTS.md` without modifying files."*

**IDE setup and discovery:** Open the repository root folder, check active workspace skills in the agent side panel's **Customizations** menu, and confirm all four skills appear.

Use the canonical skills directly in both interfaces:

| Task | Canonical skill / explicit invocation |
| :--- | :--- |
| Start, resume, or finalize a change record | [`grocery-change-record`](../.agents/skills/grocery-change-record/SKILL.md) — `/grocery-change-record` |
| Choose planning tier and check Clean Architecture / DB impact | [`grocery-feature-planning`](../.agents/skills/grocery-feature-planning/SKILL.md) — `/grocery-feature-planning` |
| Investigate a failing test, BLoC, Floor DB, or UI bug | [`grocery-debugging`](../.agents/skills/grocery-debugging/SKILL.md) — `/grocery-debugging` |
| Run quality gates, sync living docs, and prepare handoff | [`grocery-verification-handoff`](../.agents/skills/grocery-verification-handoff/SKILL.md) — `/grocery-verification-handoff` |

If slash invocation is unavailable, instruct the agent: *"Read `.agents/skills/grocery-change-record/SKILL.md` and follow it for this task"* (substituting the relevant skill).

**Artifacts and handoff:** Antigravity's local implementation plans and walkthroughs are review surfaces. Persist approved decisions, plan revisions, exact verification commands/results, remaining failures, uncommitted files, and next actions into the repository Tier 2 change record or Tier 3 spec/plan (`docs/superpowers/`), and link them under `## Related artifacts`. Another agent must be able to resume cleanly from repository files and `git diff` alone.

---

## 3. The 6-Stage Change Lifecycle

Every feature, bug fix, refactor, dependency update, or documentation change follows this lifecycle:

```mermaid
flowchart TD
    Start([Developer or Agent begins task]) --> Stage1["Stage 1: Determine Scope & Planning Tier<br/>(Tier 1, Tier 2, or Tier 3)"]
    Stage1 --> Stage2["Stage 2: Initialize Change Record<br/>(docs/changes/YYYY-MM-DD-slug.md with Status: in_progress)"]
    Stage2 --> Stage3["Stage 3: TDD & Clean Architecture Implementation<br/>(Write failing test first; follow BLoC, Floor & DRY rules)"]
    Stage3 --> Stage4["Stage 4: Flutter Quality Gates & Living Docs Sync<br/>(Format, analyze, test, build_runner, update CHANGELOG/docs)"]
    Stage4 --> Stage5["Stage 5: Validate Change Record Coverage<br/>(validate_change_records.py --staged --require-completed)"]
    Stage5 --> Stage6["Stage 6: Finalize Record, Commit & Handoff<br/>(Status: completed, git commit with Change-Record trailer)"]
    Stage6 --> Done([Committed / Pushed to GitHub])
```

### Stage 1: Determine Scope & Proportional Planning Tier

Consult [`grocery-feature-planning`](../.agents/skills/grocery-feature-planning/SKILL.md) to classify your task:

| Planning Tier | When to Use | Planning Requirement | Example |
| :--- | :--- | :--- | :--- |
| **Tier 1 (Trivial / Single-File)** | Localized bug fixes, copy updates, single-widget adjustments. | Plan directly inside the change record's `## Acceptance criteria` and `## Changes`. | Fixing a duplicate `FloatingActionButton` `heroTag`. |
| **Tier 2 (Multi-file / Feature Component)** | New BLoC events/states, repository methods, shared widgets, or workflow tooling. | Include a structured `## Implementation Plan` section inside `docs/changes/YYYY-MM-DD-<slug>.md` broken into bite-sized TDD steps. | Adding a new filter chip or workflow validator. |
| **Tier 3 (Cross-feature / Architectural / DB Migration / Sprint)** | Cross-feature initiatives, Floor `AppDatabase` version bumps (`Migration(n, n+1)`), navigation/theme overhauls, or sprint execution. | 1. Author a design spec: [`docs/superpowers/specs/YYYY-MM-DD-<slug>-design.md`](superpowers/specs/README.md).<br/>2. Obtain user approval.<br/>3. Author an implementation plan: [`docs/superpowers/plans/YYYY-MM-DD-<slug>.md`](superpowers/plans/README.md). | Recipes feature + DB v4 migration, or Sprint 4 UI/architecture plan. |

### Stage 2: Initialize the Change Record

Create `docs/changes/YYYY-MM-DD-<descriptive-slug>.md` using the current Asia/Dhaka date (`YYYY-MM-DD`) and `Status: in_progress`:

```markdown
# Change: Add Barcode Scanner Support

- **ID:** `2026-12-01-add-barcode-scanner`
- **Date:** 2026-12-01
- **Author:** Antigravity, for the project owner
- **Type:** feature
- **Status:** in_progress

## Reason

Users want to scan packaged grocery items to pre-fill catalog entries.

## Acceptance criteria

- Scanning a barcode resolves or creates a catalog draft without crashing on permission denial.
- Unit and BLoC tests cover lookup success, miss, and permission error paths.

## Changes

- Initialized change record.

## Files

- `docs/changes/2026-12-01-add-barcode-scanner.md`

## Verification

- Pending implementation.

## Related artifacts

- Spec: `docs/superpowers/specs/2026-12-01-barcode-scanner-design.md`

## Handoff

- Writing failing repository and BLoC tests.
```

### Stage 3: TDD & Clean Architecture Guardrails

1. Write a failing unit, BLoC, or widget test in `test/` first when modifying app logic (`mocktail` / `bloc_test`).
2. Implement minimal code respecting layer boundaries (`domain/` -> `data/` -> `presentation/`), `AppEventBus` subscription cleanup in `close()`, flicker-free direct state updates, consolidated use cases, unified DRY Add/Edit bottom sheets, and explicit Floor migrations (`Migration(n, n+1)` + `build_runner`).
3. Keep zero `UnimplementedError` stubs in `lib/`.

### Stage 4: Run Flutter Quality Gates & Sync Living Docs

```bash
# If Floor entities/DAOs/AppDatabase changed:
dart run build_runner build --delete-conflicting-outputs

# Standard Flutter quality gates:
dart format --output=none --set-exit-if-changed .
flutter analyze --no-fatal-infos --no-fatal-warnings
flutter test
grep -rn "UnimplementedError" lib/   # expect 0 matches

# If workflow scripts or skill assets changed:
python3 -m unittest discover -s scripts/tests -v
```

Update living docs in the same change whenever relevant:
- [`CHANGELOG.md`](../CHANGELOG.md) (`## [Unreleased]` or release section for user-visible features/fixes/migrations)
- [`docs/FEATURES.md`](FEATURES.md) (new or modified user features)
- [`docs/ROADMAP.md`](ROADMAP.md) (sprint/issue progress or schema milestone adjustments)
- [`docs/ARCHITECTURE.md`](ARCHITECTURE.md) (new core services, DB schema version, routing, or DI patterns)

### Stage 5: Validate Change Record Coverage

Run [`scripts/validate_change_records.py`](../scripts/validate_change_records.py) to ensure every staged file is covered by an active change record:

```bash
python3 scripts/validate_change_records.py --staged --require-completed
```

### Stage 6: Finalize Record, Commit & Handoff

1. Update the change record:
   - Set `Status: completed`.
   - Summarize implementation decisions under `## Changes`.
   - Ensure every created/modified/deleted file (including the record itself) is listed under `## Files`.
   - Record exact verification commands and Passed/Failed/Skipped/Not Run outcomes under `## Verification`.
2. Commit with the mandatory `Change-Record:` trailer:
   ```bash
   git commit -m "feat(catalog): add barcode scanner lookup" \
     -m "Change-Record: docs/changes/2026-12-01-add-barcode-scanner.md"
   ```
3. **Session Handoffs:** If handing off before completion, keep `Status: in_progress` and document what works, remaining failures, uncommitted files, and the exact next step in `## Handoff`.

---

## 4. Canonical Project Skills (`.agents/skills/`)

| Skill Name | Purpose | When to Use |
| :--- | :--- | :--- |
| [`grocery-change-record`](../.agents/skills/grocery-change-record/SKILL.md) | Standardizes change record format, metadata, `## Files`, and trailers. | Before editing files, during implementation, and before committing. |
| [`grocery-feature-planning`](../.agents/skills/grocery-feature-planning/SKILL.md) | Guides Tier 1/2/3 Proportional Planning & Clean Architecture checks. | Before starting new features, refactors, or Floor DB migrations. |
| [`grocery-debugging`](../.agents/skills/grocery-debugging/SKILL.md) | 4-step root cause analysis (Reproduce -> Isolate Layer -> Fix -> Verify). | Whenever tests fail, BLoC state desyncs, or UI/DB errors occur. |
| [`grocery-verification-handoff`](../.agents/skills/grocery-verification-handoff/SKILL.md) | Enforces Flutter + validator gates, living docs sync, and truthful handoffs. | Before finalizing PRs, committing, or handing off across sessions. |

---

## 5. Change-Record Validator CLI Reference

| CLI Invocation | Description | Where It Runs |
| :--- | :--- | :--- |
| `python3 scripts/validate_change_records.py --staged --require-completed` | Checks all Git-staged files against staged change records and enforces `Status: completed`. | Local Git `pre-commit` hook. |
| `python3 scripts/validate_change_records.py --commit-range origin/master...HEAD --require-completed` | Checks modified files and `Change-Record:` trailers across a PR/push commit range. | GitHub Actions [`.github/workflows/change-records-ci.yml`](../.github/workflows/change-records-ci.yml). |
| `python3 scripts/validate_change_records.py --files docs/changes/<file>.md` | Validates syntax, metadata, and required sections of specific record files. | Local authoring check. |
| `python3 scripts/validate_change_records.py --require-completed` | Validates all records under `docs/changes/`. | Full repository doc lint. |

---

## 6. Searching Project History & Context

```bash
# Search changes by feature, issue, or symptom:
rg -n "Migration|PriceHistory" docs/changes

# Find which change record touched a specific file:
rg -n -F "lib/core/db/app_database.dart" docs/changes

# Find commits associated with a change record:
git log --all --fixed-strings --grep="Change-Record: docs/changes/2026-11-30-agent-workflow-and-doc-conventions.md"
```

Historical commits up to `c5bc5a1008f52825d0686c192356acc864612287` and sprint documents (`docs/SPRINT_3_PLAN.md`, `docs/SPRINT_3_IMPLEMENTATION_PLAN.md`, `docs/SPRINT_3_WALKTHROUGH.md`) remain valid historical evidence without retroactive change records.

---

## 7. Troubleshooting Common Validation Errors

- **"Files modified in git are not listed in any touched change record's '## Files'"**: Add `- \`path/to/file\`` under `## Files` in your active `docs/changes/YYYY-MM-DD-<slug>.md`.
- **"Status must be 'completed'"**: Update `- **Status:** completed` after finishing verification.
- **"Section '...' contains unfinished placeholder marker"**: Remove literal `TODO`, `TBD`, `FIXME`, `XXX`, or `PLACEHOLDER` tokens from all required sections.
- **"Missing 'Change-Record:' trailer in commit message"**: Amend or commit with `-m "Change-Record: docs/changes/YYYY-MM-DD-<slug>.md"`.
- **Emergency WIP bypass**: `git commit --no-verify` skips the local hook if urgently needed, though GitHub Actions CI still validates commits on PR/push.
