---
name: grocery-verification-handoff
description: Execute Flutter and workflow quality gates, verify change records, sync living docs, and compile truthful verification handoffs. Use before committing code, opening PRs, or handing off tasks across agents or sessions.
---

# Grocery Verification & Handoff Skill

## When to Use

Use this skill before finalizing any task, committing changes, or handing off work to another agent or developer. Never claim work is complete or passing without running the applicable checks after your final edit.

## Mandatory Quality Gate Checklist

Run all applicable checks from the repository root:

### 1. Flutter Gates (whenever Dart code, assets, or `pubspec.yaml` changed)
```bash
flutter pub get                                              # if pubspec.yaml changed
dart run build_runner build --delete-conflicting-outputs     # if Floor models/DAOs/DB changed
dart format --output=none --set-exit-if-changed .
flutter analyze --no-fatal-infos --no-fatal-warnings
flutter test
```
Verify zero stubs remain in `lib/`:
```bash
grep -rn "UnimplementedError" lib/
```

### 2. Change-Record & Workflow Validation (always)
```bash
# Verify staged files and completed record status before commit
python3 scripts/validate_change_records.py --staged --require-completed

# If workflow scripts, skills, or docs were modified
python3 -m unittest discover -s scripts/tests -v
```

### 3. Living Docs Sync Check
Confirm whether `CHANGELOG.md`, `docs/FEATURES.md`, `docs/ROADMAP.md`, or `docs/ARCHITECTURE.md` needs updates for the implemented behavior or schema changes, and list updated doc files under `## Files`.

### 4. GitHub Project #5 Kanban Sync
Follow `grocery-github-project`: move the linked Project #5 Kanban card to `Done` (`98236657`) and close the issue with a completion comment citing `docs/changes/YYYY-MM-DD-<slug>.md` (or move to `In review` if awaiting PR review). If `gh` is unavailable or offline, record the exact pending Kanban/issue sync under `## Handoff`.

### 5. Truthful Reporting Rules
- Record exact commands and outcomes in `## Verification` inside `docs/changes/YYYY-MM-DD-<slug>.md`.
- Explicitly distinguish **Passed**, **Failed**, **Skipped**, and **Not Run** (with technical reason, e.g., docs-only change).
- Never fabricate test results or cite unverified counts.

## Cross-Agent & Antigravity Handoffs

- Update the active change record before switching tools or ending a session: list all touched files under `## Files`, exact verification outputs, unresolved failures, uncommitted changes, and the next action.
- Leave unfinished work as `Status: in_progress`.
- Persist approved decisions and plan updates in the repository spec/plan (`docs/superpowers/`) or change record (`docs/changes/`) so a successor agent can resume purely from repository files and `git diff` without local Antigravity artifacts.
- When committing, always include:
  `Change-Record: docs/changes/YYYY-MM-DD-<slug>.md`
