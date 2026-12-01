# Flutter 3.50 Upgrade & Material Decoupling Implementation Plan

- **Date:** 2026-12-01
- **Status:** Completed
- **Specification:** [2026-12-01-flutter-3-50-upgrade-design](../specs/2026-12-01-flutter-3-50-upgrade-design.md)
- **Change record:** [2026-12-01-flutter-3-50-upgrade](../../changes/2026-12-01-flutter-3-50-upgrade.md)
- **GitHub Issue / Project #5:** [#45](https://github.com/KayesAshfaQ/grocery_planner_app/issues/45) (Kanban: Done)

**Goal:** Upgrade Grocery Planner App to Flutter 3.50.0 / Dart 3.14.0 by migrating UI imports to standalone `material_ui`, fixing framework deprecations, aligning Android and iOS (SceneDelegate + SwiftPM-only) configs with 3.50 templates, pinning CI, and syncing documentation.
**Architecture:** Pure Material 3 Clean Architecture presentation layer decouples from Flutter SDK's deprecated `material.dart` into `package:material_ui/material_ui.dart` without altering `domain/`, Floor v3 `data/`, `AppEventBus`, or GetIt wiring. Native layers adopt Flutter 3.50's SwiftPM-only UIScene lifecycle on iOS and aligned AGP 9 configuration on Android.
**Tech Stack:** Flutter 3.50.0, Dart 3.14.0, `material_ui`, `flutter_bloc`, `floor_community`, `get_it`, `go_router`, `mocktail`, `bloc_test`, SwiftPM, AGP 9.3.1 / Gradle 9.5.0.

---

## Tasks

- [x] **Task 1: Workflow Setup & Spec/Plan Initialization**
  - Created GitHub issue `#45`, added to Project #5 (`In progress`, `P1`, `L`).
  - Wrote Tier 3 spec, implementation plan, and initial change record.

- [x] **Task 2: Update `pubspec.yaml` & Refresh Dependencies**
  - Set `sdk: ^3.14.0` and `flutter: '>=3.50.0'`.
  - Removed `cupertino_icons`, added `material_ui: ^1.12.0`, applied minor/patch bumps (`dio ^5.11.1`, `flutter_bloc ^9.1.2`, `flutter_svg ^2.5.1`, `intl ^0.20.3`, `shared_preferences ^2.5.6`, `table_calendar ^3.3.0`, `uuid ^4.6.0`, `get_it ^8.3.0`, `bloc_test ^10.0.1`, `mocktail ^1.0.5`), and tightened direct `sqflite: ^2.4.6` constraint.
  - Ran `flutter pub upgrade`.

- [x] **Task 3: Migrate Material Imports to `material_ui`**
  - Ran `dart fix --apply --code=migrate_design_widgets` (migrated 48 `.dart` files across `lib/` and `test/`).
  - Verified `grep -rnE "package:flutter/(material|cupertino)\.dart" lib test scripts` returns 0 matches.

- [x] **Task 4: Fix Framework Deprecations & Minor Analyzer Items**
  - Replaced `Radio` `groupValue`/`onChanged` with `RadioGroup` + `RadioListTile` in `lib/features/settings/presentation/widgets/settings_bottom_sheet.dart`.
  - Replaced `DropdownButtonFormField.value` with `initialValue` (and `ValueKey` for state-driven selection in `PriceTrendChartCard`) across `catalog_item_form_bottom_sheet.dart`, `quick_add_to_list_bottom_sheet.dart`, and `price_trend_chart_card.dart`.
  - Removed unused `schedule_recurrence.dart` import in `schedule_detail_page.dart` and redundant `.toList()` spread in `app_bottom_sheet.dart`.
  - Added `DioExceptionType.transformTimeout` case in `lib/core/api/api_client.dart` required by `dio ^5.11.1`.

- [x] **Task 5: Align Android Configuration**
  - Removed redundant `id("kotlin-android")` in `android/app/build.gradle.kts` while retaining explicit `compileSdk = 37` required by `flutter_local_notifications` and `androidx.core:core:1.19.0`.
  - Aligned template comments in `android/gradle.properties`.
  - Updated `android:label="Grocery Planner"` in `android/app/src/main/AndroidManifest.xml`.

- [x] **Task 6: Align iOS UIScene & Switch to SwiftPM-Only**
  - Added `ios/Runner/SceneDelegate.swift` and updated `UISceneDelegateClassName` to `$(PRODUCT_MODULE_NAME).SceneDelegate` in `ios/Runner/Info.plist`.
  - Kept `AppDelegate.swift` (`FlutterImplicitEngineDelegate`), `AppFrameworkInfo.plist`, and `Runner.xcscheme` 3.50 updates.
  - Removed all CocoaPods entries from `ios/Runner.xcodeproj/project.pbxproj`, `ios/Runner.xcworkspace/contents.xcworkspacedata`, `ios/Flutter/Debug.xcconfig`, and `ios/Flutter/Release.xcconfig`; added `SceneDelegate.swift` entries to `project.pbxproj`.
  - Deleted `ios/Podfile`, `ios/Podfile.lock`, and `ios/Pods/`.

- [x] **Task 7: Pin CI & Sync Living Documentation**
  - Pinned `flutter-version: 3.50.0` across all jobs in `.github/workflows/ci.yml` and `.github/workflows/release.yml`.
  - Updated `CHANGELOG.md`, `docs/ARCHITECTURE.md`, `README.md`, `AGENTS.md`, `.github/copilot-instructions.md`, and `docs/ROADMAP.md`.

- [x] **Task 8: Quality Gates, Native Builds & Completion Sync**
  - Ran `flutter clean`, `flutter pub get`, `dart run build_runner build --delete-conflicting-outputs`, `dart format .` (Dart 3.14 tall-style formatting), `dart format --output=none --set-exit-if-changed .`, `flutter analyze --no-fatal-infos --no-fatal-warnings`, `flutter test`, `flutter build apk --debug`, `flutter build ios --debug --no-codesign`, `python3 -m unittest discover -s scripts/tests -v`.
  - Verified `ios/Podfile`, `ios/Podfile.lock`, and `ios/Pods` remained absent after `flutter build ios --debug --no-codesign`.
  - Finalized plan, change record, validated diff coverage, and synced GitHub Project #5 (`Done` / closed `#45`).

---

## Execution log

- **2026-12-01 (Tasks 1–4):** Created GitHub issue `#45` (`PVTI_lAHOAxod_M4BC9SNzhNLPUA`) and set Project #5 `Status: In progress`, `Priority: P1`, `Size: L`. Updated `pubspec.yaml`, ran `flutter pub upgrade` (59 dependencies resolved), ran `dart fix --apply --code=migrate_design_widgets` (49 fixes across 48 `.dart` files + `pubspec.yaml`), fixed `RadioGroup`, `DropdownButtonFormField.initialValue`, unused import, redundant `.toList()`, and added `DioExceptionType.transformTimeout` in `lib/core/api/api_client.dart`.
- **2026-12-01 (Tasks 5–7):** Aligned Android Gradle/manifest files and iOS UIScene (`SceneDelegate.swift`) + SwiftPM-only project setup (removing CocoaPods completely). Pinned CI/release workflows to `3.50.0` and updated living docs.
- **2026-12-01 (Task 8):**
  - `flutter clean && flutter pub get && dart run build_runner build --delete-conflicting-outputs` succeeded.
  - `dart format --output=none --set-exit-if-changed .` flagged 118 Dart files due to `sdk: ^3.14.0` activating Dart 3.7+ tall-style formatting; applied `dart format .` and re-verified `dart format --output=none --set-exit-if-changed .` exited 0.
  - `flutter analyze --no-fatal-infos --no-fatal-warnings` passed with 0 errors (33 pre-existing infos/warnings).
  - `flutter test` passed (`+104: All tests passed!`).
  - `flutter build apk --debug` initially failed at `:app:checkDebugAarMetadata` when using `compileSdk = flutter.compileSdkVersion` (36) because `flutter_local_notifications` and `androidx.core:core:1.19.0` require SDK 37; restored `compileSdk = 37` with inline rationale in `android/app/build.gradle.kts` and synced docs/spec. Re-ran `flutter build apk --debug` -> `Built build/app/outputs/flutter-apk/app-debug.apk` (16.0s).
  - `flutter build ios --debug --no-codesign` -> `Built build/ios/iphoneos/Runner.app` (24.5s) with `ios/Podfile`, `ios/Podfile.lock`, and `ios/Pods` confirmed absent.

## Final implementation decisions

- **Direct `sqflite: ^2.4.6` dependency:** `dart fix` flagged `lib/core/db/app_database.dart` importing `package:sqflite/sqflite.dart` directly without a direct entry in `pubspec.yaml` (`missing_dependency`); tightened `sqflite: any` to `sqflite: ^2.4.6`.
- **`DioExceptionType.transformTimeout` handling:** Bumping `dio` to `^5.11.1` added `DioExceptionType.transformTimeout`, handled cleanly in `ApiClient._handleDioError` (`ServerException(message: 'Transform timeout')`).
- **Explicit `compileSdk = 37` on Android:** Retained `compileSdk = 37` in `android/app/build.gradle.kts` (while keeping `id("kotlin-android")` removed) because `flutter.compileSdkVersion` (36) cannot satisfy `flutter_local_notifications` 23.0.4 and `androidx.core:core:1.19.0`.
- **Dart 3.14 tall-style formatting:** Raising `environment.sdk` to `^3.14.0` enabled Dart's tall-style formatter across `lib/` and `test/`, applied cleanly via `dart format .` so CI formatting checks pass.

## Verification

- `grep -rnE "package:flutter/(material|cupertino)\.dart" lib test scripts` -> 0 matches
- `grep -rn "UnimplementedError" lib` -> 0 matches
- `dart run build_runner build --delete-conflicting-outputs` -> exited 0 (`Built with build_runner/aot in 19s; wrote 2 outputs`)
- `dart format --output=none --set-exit-if-changed .` -> exited 0 after `dart format .`
- `flutter analyze --no-fatal-infos --no-fatal-warnings` -> exited 0 (0 errors, 33 pre-existing infos/warnings)
- `flutter test` -> exited 0 (`+104: All tests passed!`)
- `flutter build apk --debug` -> exited 0 (`build/app/outputs/flutter-apk/app-debug.apk`)
- `flutter build ios --debug --no-codesign` -> exited 0 (`build/ios/iphoneos/Runner.app`), `test ! -e ios/Podfile && test ! -e ios/Podfile.lock && test ! -d ios/Pods` passed
- `python3 -m unittest discover -s scripts/tests -v` -> Ran 18 tests, OK

## Handoff

- Working tree holds all verified changes ready for review and commit using `Change-Record: docs/changes/2026-12-01-flutter-3-50-upgrade.md`.
- GitHub Issue `#45` is closed and Project #5 card is moved to `Done`.
