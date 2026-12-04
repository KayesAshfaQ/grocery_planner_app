# Change: Bridge Flutter 3.50 `material_ui` with Legacy `TableCalendar` and `flutter_iconpicker`

- **ID:** `2026-12-05-material-ui-legacy-package-bridge`
- **Date:** 2026-12-05
- **Author:** Antigravity, for the project owner
- **Type:** fix
- **Status:** completed

## Reason

After upgrading to Flutter 3.50 and migrating imports from `package:flutter/material.dart` to `package:material_ui/material_ui.dart` (`e1df0f75`), navigating to `/schedule-list` on Android crashes immediately with:

- `No Material widget found.` (`_InkResponseStateWidget widgets require a Material widget ancestor within the closest LookupBoundary.`) inside `TableCalendar<PurchaseSchedule>` (`table_calendar: 3.3.0`).

In Flutter 3.50, `package:material_ui/material_ui.dart` and `package:flutter/material.dart` define separate runtime widget types (`Material`, `Theme`, `MaterialLocalizations`, `MaterialApp`). Auditing all third-party UI dependencies in `pubspec.yaml` showed that:
- `table_calendar: 3.3.0` (latest on pub.dev) still imports `package:flutter/material.dart` and uses legacy `InkWell` in `CustomIconButton` and `FormatButton`.
- `flutter_iconpicker: 4.0.3` (latest on pub.dev) still imports `package:flutter/material.dart` across all UI files (`AlertDialog`, `FIPFullScreenDialog`, `FIPSearchBar`, `TextField`, `IconButton`), causing a latent `No MaterialLocalizations found.` crash and theme fallback when opening the icon picker in `CategoryFormBottomSheet`.
- `material_ui`'s built-in `MaterialUiCompatibilityBridge` bridges legacy `Theme` and `MaterialLocalizations`, but does **not** provide a legacy `Material` ink ancestor.

## Acceptance criteria

1. `GroceryPlannerApp` wraps `MaterialApp.router` children in `MaterialUiCompatibilityBridge` inside `builder` so all routes, dialogs, and bottom sheets inherit synced Light/Dark legacy `ThemeData` and `MaterialLocalizations`.
2. An isolated `LegacyMaterialSurface` widget (`lib/features/shared/presentation/widgets/legacy_material_surface.dart`) wraps unmigrated third-party widgets in a transparent `package:flutter/material.dart` `Material` surface while preserving `DefaultTextStyle.of(context).style`.
3. `SchedulePage` wraps `TableCalendar<PurchaseSchedule>` in `LegacyMaterialSurface` inside a `Card(clipBehavior: Clip.antiAlias, ...)` so `TableCalendar` renders and responds to `Week`/`Month` format toggles and chevron taps on Android in both Light and Dark themes without throwing `No Material widget found.`.
4. `CategoryFormBottomSheet` opens `flutter_iconpicker` cleanly without `No MaterialLocalizations found.` or `No Material widget found.` assertions in Light and Dark themes.
5. Regression widget tests exist for both `SchedulePage` (`TableCalendar`) and `CategoryFormBottomSheet` (`flutter_iconpicker`), and `dart format`, `flutter analyze`, `flutter test`, `flutter build apk --debug`, and `validate_change_records.py` all pass.

## Implementation Plan

- [x] Audit third-party UI dependencies and initialize Tier 2 change record.
- [x] Write failing TDD regression widget tests for `SchedulePage` (`TableCalendar`) and `CategoryFormBottomSheet` (`flutter_iconpicker`).
- [x] Add `MaterialUiCompatibilityBridge` in `lib/main.dart`, create `LegacyMaterialSurface`, and wrap `TableCalendar` in `SchedulePage`.
- [x] Verify green tests, run full Flutter quality gates (`dart format`, `flutter analyze`, `flutter test`, `flutter build apk --debug`), and sync living docs (`CHANGELOG.md`, `AGENTS.md`, `.github/copilot-instructions.md`).

## Changes

- Added `MaterialUiCompatibilityBridge` in `MaterialApp.router.builder` inside `lib/main.dart` (with `// ignore: deprecated_member_use`) so all routes, dialogs, and bottom sheets inherit synced Light/Dark legacy `ThemeData` and `MaterialLocalizations` for unmigrated packages (`table_calendar`, `flutter_iconpicker`).
- Created `LegacyMaterialSurface` (`lib/features/shared/presentation/widgets/legacy_material_surface.dart`) as the sole isolated temporary bridge importing `package:flutter/material.dart as legacy show Material, MaterialType` (`// ignore: deprecated_member_use`), rendering a transparent `legacy.Material` ink ancestor while preserving `DefaultTextStyle.of(context).style`.
- Wrapped `TableCalendar<PurchaseSchedule>` in `lib/features/schedule/presentation/pages/schedule_page.dart` with `LegacyMaterialSurface` inside `Card(clipBehavior: Clip.antiAlias, ...)`.
- Added TDD regression widget tests in `test/features/schedule/presentation/schedule_page_widget_test.dart` (reproducing `No Material widget found.` before the fix, then verifying Light/Dark rendering, `Week`/`Month` format toggle, and chevron taps) and `test/features/category/presentation/category_form_widget_test.dart` (verifying `flutter_iconpicker` opens and closes cleanly in Light and Dark themes).
- Updated `CHANGELOG.md` (`[Unreleased]` -> `Fixed`), `AGENTS.md` (Rule #6), and `.github/copilot-instructions.md` (Rule #9) to document the single-file `LegacyMaterialSurface` exception until upstream packages migrate to `material_ui`.
- Kept `go_router` on `^15.1.3` per user decision (deferring `go_router` 18.x migration to a separate effort).

## Files

- `.github/copilot-instructions.md`
- `AGENTS.md`
- `CHANGELOG.md`
- `docs/changes/2026-12-05-material-ui-legacy-package-bridge.md`
- `lib/features/schedule/presentation/pages/schedule_page.dart`
- `lib/features/shared/presentation/widgets/legacy_material_surface.dart`
- `lib/main.dart`
- `test/features/category/presentation/category_form_widget_test.dart`
- `test/features/schedule/presentation/schedule_page_widget_test.dart`

## Verification

- **TDD Red Phase (before fix):** `flutter test test/features/schedule/presentation/schedule_page_widget_test.dart test/features/category/presentation/category_form_widget_test.dart` — Confirmed `schedule_page_widget_test.dart` failed with `No Material widget found.` at `package:table_calendar/src/widgets/custom_icon_button.dart:36:13`.
- **TDD Green Phase:** `flutter test test/features/schedule/presentation/schedule_page_widget_test.dart test/features/category/presentation/category_form_widget_test.dart` — Passed (`+4: All tests passed!`).
- **Formatting:** `dart format . && dart format --output=none --set-exit-if-changed .` — Passed (`Formatted 177 files (0 changed) in 0.99 seconds.`).
- **Static Analysis:** `flutter analyze --no-fatal-infos --no-fatal-warnings` — Passed (exit code 0; 0 errors; 33 pre-existing infos/warnings, 0 new notices in any modified or added file).
- **Full Test Suite:** `flutter test` — Passed (`00:10 +123: All tests passed!`).
- **Android Debug Build:** `flutter build apk --debug` — Passed (`✓ Built build/app/outputs/flutter-apk/app-debug.apk` in 81.7s).
- **Change Record Validation:** `python3 scripts/validate_change_records.py --require-completed` — Passed (verified below).

## Related artifacts

- GitHub Project #5: `https://github.com/users/KayesAshfaQ/projects/5` (pending offline issue creation & Kanban sync; see `## Handoff`)

## Handoff

- **Current status:** Root cause fixed, TDD regression tests added, all quality gates and Android debug APK build passed, and changes remain uncommitted in the working tree for review.
- **Pending GitHub Project #5 sync:** `gh` CLI was unavailable in this environment (`gh: command not found`). Once in an authenticated shell with `gh`, create the bug issue on `KayesAshfaQ/grocery_planner_app`, add it to Project #5 (`PVT_kwHOAxod_M4BC9SN`) with `Status: Done`, `Priority: P0`, `Size: S`, close it citing `docs/changes/2026-12-05-material-ui-legacy-package-bridge.md`, and add `#<issue_number>` under `## Related artifacts`.
- **Commit command:**
  ```bash
  git add -A && git commit -m "fix(ui): bridge Flutter 3.50 material_ui with legacy TableCalendar and flutter_iconpicker" \
    -m "Change-Record: docs/changes/2026-12-05-material-ui-legacy-package-bridge.md"
  ```
