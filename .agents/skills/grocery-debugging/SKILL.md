---
name: grocery-debugging
description: Systematic root cause analysis and debugging for Grocery Planner App Clean Architecture, BLoC, Floor SQLite, and UI layers. Use when encountering test failures, runtime errors, state sync bugs, or UI layout defects before editing code.
---

# Grocery Debugging Skill

## When to Use

Use this skill whenever encountering a failing test, unexpected BLoC transition, Floor database error, navigation issue, or UI defect. Never apply speculative fixes without isolating the failing layer.

## 4-Step Debugging Protocol

### 1. Reproduce First
- Create or locate a minimal reproducible test in `test/` (unit, `bloc_test`, or `testWidgets`).
- Run `flutter test <path>` and confirm the exact failure message or assertion mismatch.

### 2. Isolate Layer & Component
Identify which Clean Architecture layer owns the defect:
- **Presentation (`presentation/bloc/`, `pages/`, `widgets/`):**
  - Unnecessary `emit(LoadingState())` causing UI flickers or snapped scroll state?
  - Missing `StreamSubscription.cancel()` in `Bloc.close()` for `AppEventBus`?
  - Duplicate `FloatingActionButton` heroTag, `RenderFlex` overflow, or bottom sheet keyboard clipping?
- **Domain (`domain/entities/`, `domain/usecases/`):**
  - `Either<AppException, T>` failure propagation error or stale `Equatable` props?
  - Missing field in `copyWith` or edge-case calculation (e.g., month-end date clamping)?
- **Data (`data/models/`, `data/datasources/`, `data/repositories/`):**
  - Entity-to-Model conversion dropping fields (e.g., `currencySymbol`, `recurrenceRule`)?
  - Floor DAO query mismatch, missing `Migration(n, n+1)`, or stale `app_database.g.dart`?
  - Unhandled `UnimplementedError` stub or missing cascade cleanup?
- **Core (`core/di/`, `core/services/`, `config/routes/`):**
  - GetIt factory vs singleton misregistration in `service_locator.dart`?
  - GoRouter path parameter parsing or `StatefulShellRoute` branch index mismatch?
  - Notification scheduling/cancellation or `UserSettingsService` `ValueNotifier` sync?

### 3. Implement Root-Cause Fix
- Fix only the isolated component responsible for the defect.
- Preserve Clean Architecture boundaries and DRY unified form widgets.
- Do not swallow exceptions silently or add broad catch-all workarounds.

### 4. Verify & Record
- Run the failing test and confirm it passes.
- Run `flutter analyze --no-fatal-infos --no-fatal-warnings` and `flutter test`.
- Document the root cause, fix, and verification output in the active `docs/changes/YYYY-MM-DD-<slug>.md` record.
