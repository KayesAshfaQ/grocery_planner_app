# AGENTS.md

## Project Overview

Grocery Planner App is a local-first Flutter application for grocery list management, catalog/category organization, shopping schedules, and spending/price-trend analytics.

**Architecture & Stack:**
- **Clean Architecture:** Feature modules in `lib/features/{feature}/{domain,data,presentation}` plus shared components in `lib/features/shared/`.
- **State & Events:** `flutter_bloc` + `equatable`, `dartz` (`Either<AppException, T>`), and `AppEventBus` singleton for cross-BLoC sync.
- **Navigation & DI:** `GoRouter` (`StatefulShellRoute.indexedStack` 4-tab `NavigationBar` + root `/settings`), `GetIt` (`sl<T>()` — BLoCs as factories, services/repos as singletons).
- **Persistence & UI:** `Floor` SQLite ORM (`floor_community`, `AppDatabase` v3 in `lib/core/db/`), `SharedPreferences` (`UserSettingsService`), Material 3 Fresh Emerald design system via `material_ui` (`Poppins`, `AppSemanticColors`).

## Setup & Development Commands

```bash
# Install packages & regenerate Floor database/DAO code (after model/DAO/DB changes)
flutter pub get
dart run build_runner build --delete-conflicting-outputs

# Scaffold a new Clean Architecture feature
./scripts/create_feature.sh

# Install opt-in pre-commit change-record validator hook
./scripts/install-git-hooks.sh

# Run the app
flutter run
```

## Testing & Quality Gates

- **Test-Driven Development (TDD):** Write failing unit, BLoC, or widget tests (`mocktail`, `bloc_test`) before implementing new features or bug fixes where applicable.
- **Flutter Quality Gates:**
  ```bash
  dart format --output=none --set-exit-if-changed .
  flutter analyze --no-fatal-infos --no-fatal-warnings
  flutter test
  ```
- **Zero-Stub Rule:** Keep zero `UnimplementedError` stubs in `lib/`.
- **Workflow & Change-Record Validation:**
  ```bash
  python3 scripts/validate_change_records.py --staged --require-completed
  python3 -m unittest discover -s scripts/tests -v   # When modifying workflow scripts/assets
  ```

## Architecture & Flutter Guardrails

1. **`AppEventBus` Lifecycle:** Cancel stream subscriptions in every BLoC's `close()` method.
2. **Flicker-Free CRUD:** Do NOT `emit(LoadingState())` on inline add/update/delete CRUD operations; update the existing loaded state directly.
3. **Use Case Consolidation:** Group related business variants (e.g., single vs bulk operations) as methods on one use case class instead of creating redundant classes.
4. **DRY UI & Shared Kit:** Unify Add/Edit bottom sheets with configuration-driven widgets, reuse shared widgets in `lib/features/shared/presentation/widgets/`, and use `AppSpacing` / `AppGap` / `AppEdgeInsets` from `lib/config/theme/app_spacing.dart` instead of raw spacing literals.
5. **Floor Migrations:** Any schema change MUST bump `AppDatabase` version, add an explicit `Migration(n, n+1)` in `lib/core/db/migrations/`, and regenerate `lib/core/db/app_database.g.dart`.
6. **Material Imports:** Import `package:material_ui/material_ui.dart` for Material widgets, never deprecated `package:flutter/material.dart` or `package:flutter/cupertino.dart` (sole temporary exception: `lib/features/shared/presentation/widgets/legacy_material_surface.dart`, which bridges unmigrated third-party UI packages such as `table_calendar` until upstream migrates to `material_ui`).
7. **Detailed Patterns:** See [`.github/copilot-instructions.md`](.github/copilot-instructions.md) and [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md).

## Agent Development Workflow & Documentation Convention

- **Multi-Agent Support:** Antigravity (CLI and IDE), Codex, Claude Code (`CLAUDE.md` + `.claude/skills/`), OpenCode (`opencode.json`), and GitHub Copilot (`.github/copilot-instructions.md`) all follow `AGENTS.md` and `.agents/skills/`.
- **Proportional Planning:** Scale planning to change scope before writing code:
  - **Tier 1 (Trivial / Single-file):** Plan inside the change record's `## Acceptance criteria` and `## Changes`.
  - **Tier 2 (Multi-file / Feature Component):** Add a `## Implementation Plan` section inside `docs/changes/YYYY-MM-DD-<slug>.md`.
  - **Tier 3 (Cross-feature / Architectural / DB Migration / Sprint):** Author a design spec in `docs/superpowers/specs/YYYY-MM-DD-<slug>-design.md`, obtain user approval, then write a step-by-step plan in `docs/superpowers/plans/YYYY-MM-DD-<slug>.md`.
- **Mandatory Change Records:** Every intentional change requires a record at `docs/changes/YYYY-MM-DD-<slug>.md` (Asia/Dhaka date) listing every touched file under `## Files`, and a `Change-Record: docs/changes/YYYY-MM-DD-<slug>.md` trailer in every commit message. Validate with `python3 scripts/validate_change_records.py --staged --require-completed`.
- **GitHub Project Kanban Sync:** Every feature, bug fix, refactor, issue, or task follows `Plan -> GitHub Project #5 Kanban -> Implement -> Change Record & Kanban Done` ([Project #5](https://github.com/users/KayesAshfaQ/projects/5)). Prefer the `github` MCP server (`github/github-mcp-server` with `projects` toolset via `scripts/run-github-mcp.sh`) when connected, falling back to `gh` CLI. Immediately after planning, create or link the GitHub Issue on Project #5 (`Ready` or `In progress`) and cite `#<num>` in `## Related artifacts`. On task completion, finalize `docs/changes/`, sync living docs, move the Project #5 card to `Done` (or `In review` for open PRs), and close the issue; if offline, document the pending sync in `## Handoff`.
- **Living Docs Sync:** Update [`CHANGELOG.md`](CHANGELOG.md), [`docs/FEATURES.md`](docs/FEATURES.md), [`docs/ROADMAP.md`](docs/ROADMAP.md), or [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) in the same change whenever behavior, features, schema, or architecture changes.
- **Antigravity Artifact Handoff:** Antigravity local implementation plans and walkthroughs are review surfaces only. Persist approved decisions, plan revisions, verification outputs, uncommitted files, and next actions into the repository plan and `docs/changes/` record so any other agent can resume from Git alone.
- **Canonical Skills (`.agents/skills/`):**
  - `grocery-change-record` — create, update, and validate `docs/changes/` records.
  - `grocery-feature-planning` — classify Tier 1/2/3 scope and verify Clean Architecture + migration impact.
  - `grocery-github-project` — sync GitHub Project #5 Kanban cards, issues, and milestones after planning and on completion.
  - `grocery-debugging` — 4-step Reproduce, Isolate Layer, Fix, Verify protocol.
  - `grocery-verification-handoff` — run quality gates, sync living docs, and write truthful handoffs.

For complete onboarding and lifecycle details, see [`docs/AGENT_WORKFLOW.md`](docs/AGENT_WORKFLOW.md) and [`docs/changes/README.md`](docs/changes/README.md).
