---
name: grocery-feature-planning
description: Plan new features, refactors, or Floor DB migrations in Grocery Planner App using proportional planning. Use before starting multi-file work, designing architectural changes, or creating Clean Architecture modules.
---

# Grocery Feature Planning Skill

## When to Use

Use this skill before touching code whenever work adds functionality, modifies Clean Architecture contracts, updates navigation/theming, or changes the Floor SQLite schema.

## Proportional Planning Rubric

Classify scope before implementation:
1. **Tier 1 (Trivial / Single-File):** Localized bugfixes, copy edits, or single-widget tweaks.
   - Plan directly inside the change record's `## Acceptance criteria` and `## Changes`.
2. **Tier 2 (Multi-file / Feature Component):** New BLoC events/states, repository methods, widgets, or service wiring.
   - Include a structured `## Implementation Plan` section inside `docs/changes/YYYY-MM-DD-<slug>.md` broken into bite-sized TDD steps.
3. **Tier 3 (Cross-feature / Architectural / DB Migration / Sprint):** Multi-feature initiatives, Floor schema migrations, navigation shell changes, or design-system updates.
   - Author a design spec under `docs/superpowers/specs/YYYY-MM-DD-<slug>-design.md`.
   - Obtain user approval.
   - Author an implementation plan under `docs/superpowers/plans/YYYY-MM-DD-<slug>.md`.

## Flutter Clean Architecture Checklist

1. **Layer Boundaries (`lib/features/{feature}/`):**
   - `domain/`: Pure entities (`Equatable`, `copyWith`), repository interfaces, and consolidated use cases (`Either<AppException, T>`). Keep UI/Flutter/Floor imports out of `domain/`.
   - `data/`: Floor `@Entity` models, data sources, and repository implementations (zero `UnimplementedError` stubs).
   - `presentation/`: `flutter_bloc` BLoCs, pages, and unified Add/Edit bottom sheets.
2. **Database & Floor Migrations (`lib/core/db/`):**
   - Bump `AppDatabase` version when entities/tables/indexes change.
   - Add an explicit `Migration(n, n+1)` in `lib/core/db/migrations/` and wire it in `app_service.dart` / database builder.
   - Plan to run `dart run build_runner build --delete-conflicting-outputs`.
3. **DI, Routing & Cross-BLoC Sync:**
   - Register BLoCs as factories and repositories/services as singletons in `lib/core/di/service_locator.dart`.
   - Update `lib/config/routes/app_router.dart` if routes change.
   - Use `AppEventBus` for cross-BLoC refresh and cancel subscriptions in `close()`.
   - Avoid `emit(LoadingState())` during inline CRUD updates; mutate loaded state directly.
4. **Living Docs & TDD Sequence:**
   - Identify updates needed in `CHANGELOG.md`, `docs/FEATURES.md`, `docs/ROADMAP.md`, or `docs/ARCHITECTURE.md`.
   - Follow TDD: failing test (`mocktail` / `bloc_test`) -> minimal code -> refactor -> quality gates.

## Tool Planning Artifacts

Antigravity local implementation plans and walkthroughs are review surfaces. Persist approved decisions and later revisions in the canonical repository artifact (Tier 1 acceptance criteria, Tier 2 `## Implementation Plan` in the change record, or Tier 3 spec and plan) and link them under `## Related artifacts`.

## Post-Planning Kanban Gate

Immediately after completing Tier 1, Tier 2, or Tier 3 planning and before implementation, follow `grocery-github-project` (`Plan -> Kanban -> Implement -> Change Docs & Done`):
- Find the matching open issue or create one on `KayesAshfaQ/grocery_planner_app` and add it to GitHub Project #5.
- Set Kanban `Status` to `Ready` (queued) or `In progress` (starting immediately) along with `Priority` and `Size`.
- Link `#<number>` under `## Related artifacts` in `docs/changes/YYYY-MM-DD-<slug>.md` (and Tier 3 spec/plan headers).
