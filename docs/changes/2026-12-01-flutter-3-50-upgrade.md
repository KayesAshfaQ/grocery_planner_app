# Change: Upgrade to Flutter 3.50, Material Decoupling, and Android/iOS Config Alignment

- **ID:** `2026-12-01-flutter-3-50-upgrade`
- **Date:** 2026-12-01
- **Author:** Antigravity, for the project owner
- **Type:** dependency
- **Status:** completed

## Reason

Flutter 3.50.0 (Dart 3.14.0) deprecates `package:flutter/material.dart` and `package:flutter/cupertino.dart` in favor of standalone `material_ui` and `cupertino_ui` packages, updates the iOS app template to use `SceneDelegate` with Swift Package Manager by default, and aligns Android Gradle configuration with AGP 9.3.1. Existing uncommitted iOS auto-migration files in the workspace also needed cleanup to adopt SwiftPM cleanly without CocoaPods duplication, alongside resolving Flutter 3.32/3.33+ widget deprecations (`RadioGroup`, `DropdownButtonFormField.initialValue`).

## Acceptance criteria

- `pubspec.yaml` targets `sdk: ^3.14.0` and `flutter: '>=3.50.0'`, replaces `cupertino_icons` with `material_ui: ^1.12.0`, and applies minor/patch updates without major breaking upgrades.
- Zero `package:flutter/material.dart` or `package:flutter/cupertino.dart` imports remain in `lib/` or `test/`.
- `Radio.groupValue`/`onChanged` and `DropdownButtonFormField.value` deprecation warnings are resolved cleanly without breaking state updates.
- Android configuration matches Flutter 3.50 template conventions (no redundant `kotlin-android` plugin, aligned `gradle.properties`, `Grocery Planner` label) while preserving `compileSdk = 37` required by `flutter_local_notifications` and `androidx.core:core:1.19.0`.
- iOS uses `SceneDelegate.swift` (`FlutterSceneDelegate`), `FlutterImplicitEngineDelegate` in `AppDelegate.swift`, `IPHONEOS_DEPLOYMENT_TARGET = 15.0`, and SwiftPM-only plugin resolution with `ios/Podfile`, `ios/Podfile.lock`, and `ios/Pods/` removed.
- CI workflows pin `flutter-version: 3.50.0`, living docs are synced, and `flutter analyze`, `dart format`, `flutter test`, `flutter build apk --debug`, `flutter build ios --debug --no-codesign`, and workflow checks all pass.

## Changes

- **Dependencies & SDK Constraints (`pubspec.yaml`, `pubspec.lock`):**
  - Updated `environment` to `sdk: ^3.14.0` and `flutter: '>=3.50.0'`.
  - Removed unused `cupertino_icons`, added `material_ui: ^1.12.0` (pure Material 3 without `cupertino_ui`), added direct `sqflite: ^2.4.6` constraint (flagged by `dart fix` `missing_dependency` for `app_database.dart`), and applied minor/patch bumps (`flutter_bloc ^9.1.2`, `shared_preferences ^2.5.6`, `dio ^5.11.1`, `get_it ^8.3.0`, `flutter_svg ^2.5.1`, `intl ^0.20.3`, `table_calendar ^3.3.0`, `uuid ^4.6.0`, `bloc_test ^10.0.1`, `mocktail ^1.0.5`). Deferred major bumps (`go_router` 18, `get_it` 9, `connectivity_plus` 7, `equatable` 3) in `docs/ROADMAP.md`.
- **Material Decoupling & Deprecation Fixes (`lib/`, `test/`):**
  - Migrated all 48 `package:flutter/material.dart` imports in `lib/` and `test/` to `package:material_ui/material_ui.dart` via `dart fix --apply --code=migrate_design_widgets`.
  - Added `DioExceptionType.transformTimeout` switch case in `lib/core/api/api_client.dart` required by `dio ^5.11.1`.
  - Replaced deprecated `Radio` `groupValue`/`onChanged` in `lib/features/settings/presentation/widgets/settings_bottom_sheet.dart` with `RadioGroup<String>` + `RadioListTile<String>`.
  - Updated `DropdownButtonFormField` sites from `value` to `initialValue` in `catalog_item_form_bottom_sheet.dart`, `quick_add_to_list_bottom_sheet.dart`, and `price_trend_chart_card.dart` (adding `key: ValueKey(selectedTrend?.catalogItem.id)` so state-driven selection updates cleanly).
  - Removed unused `schedule_recurrence.dart` import in `schedule_detail_page.dart` and redundant `.toList()` spread in `app_bottom_sheet.dart`.
  - Applied `dart format .` across `lib/` and `test/` for Dart 3.14 tall-style formatting activated by `sdk: ^3.14.0`.
- **Android Configuration (`android/`):**
  - Removed `id("kotlin-android")` from `android/app/build.gradle.kts`, kept explicit `compileSdk = 37` with inline comment after verifying `flutter.compileSdkVersion` (36) fails AAR metadata checks for `flutter_local_notifications` 23.0.4 and `androidx.core:core:1.19.0`.
  - Updated `android/gradle.properties` comments to match the Flutter 3.50 template and updated `android:label="Grocery Planner"` in `android/app/src/main/AndroidManifest.xml`.
- **iOS UIScene & SwiftPM-Only Migration (`ios/`):**
  - Added `ios/Runner/SceneDelegate.swift` (`FlutterSceneDelegate` subclass), set `UISceneDelegateClassName` to `$(PRODUCT_MODULE_NAME).SceneDelegate` in `ios/Runner/Info.plist`, and retained Flutter 3.50 updates in `AppDelegate.swift` (`FlutterImplicitEngineDelegate`), `AppFrameworkInfo.plist`, and `Runner.xcscheme`.
  - Removed all CocoaPods build phases, framework refs, `Pods-*.xcconfig` refs, and `#include?` lines from `ios/Runner.xcodeproj/project.pbxproj`, `ios/Runner.xcworkspace/contents.xcworkspacedata`, `ios/Flutter/Debug.xcconfig`, and `ios/Flutter/Release.xcconfig`; registered `SceneDelegate.swift` in `project.pbxproj`; deleted `ios/Podfile`, `ios/Podfile.lock`, and `ios/Pods/`.
- **CI & Living Documentation:**
  - Pinned `flutter-version: 3.50.0` in `.github/workflows/ci.yml` and `.github/workflows/release.yml`.
  - Updated `CHANGELOG.md`, `docs/ARCHITECTURE.md`, `README.md`, `AGENTS.md`, `.github/copilot-instructions.md`, and `docs/ROADMAP.md`, and authored the Tier 3 spec and implementation plan under `docs/superpowers/`.

## Files

- `.github/copilot-instructions.md`
- `.github/workflows/ci.yml`
- `.github/workflows/release.yml`
- `AGENTS.md`
- `CHANGELOG.md`
- `README.md`
- `android/app/build.gradle.kts`
- `android/app/src/main/AndroidManifest.xml`
- `android/gradle.properties`
- `docs/ARCHITECTURE.md`
- `docs/ROADMAP.md`
- `docs/changes/2026-12-01-flutter-3-50-upgrade.md`
- `docs/superpowers/plans/2026-12-01-flutter-3-50-upgrade.md`
- `docs/superpowers/specs/2026-12-01-flutter-3-50-upgrade-design.md`
- `ios/Flutter/AppFrameworkInfo.plist`
- `ios/Flutter/Debug.xcconfig`
- `ios/Flutter/Release.xcconfig`
- `ios/Podfile`
- `ios/Runner.xcodeproj/project.pbxproj`
- `ios/Runner.xcodeproj/xcshareddata/xcschemes/Runner.xcscheme`
- `ios/Runner/AppDelegate.swift`
- `ios/Runner/Info.plist`
- `ios/Runner/SceneDelegate.swift`
- `lib/config/routes/app_router.dart`
- `lib/config/theme/app_icons.dart`
- `lib/config/theme/app_semantic_colors.dart`
- `lib/config/theme/app_theme.dart`
- `lib/config/theme/icon_picker_packs/line_icons.g.dart`
- `lib/core/api/api_client.dart`
- `lib/core/db/app_database.dart`
- `lib/core/db/app_database.g.dart`
- `lib/core/db/dao/catalog_item_dao.dart`
- `lib/core/db/dao/price_history_dao.dart`
- `lib/core/db/dao/purchase_dao.dart`
- `lib/core/db/dao/schedule_dao.dart`
- `lib/core/db/migrations/migration_1_to_2.dart`
- `lib/core/di/service_locator.dart`
- `lib/core/error/exceptions.dart`
- `lib/core/event/app_event_bus.dart`
- `lib/core/services/catalog_seed_service.dart`
- `lib/core/services/notification_service.dart`
- `lib/core/services/user_settings_service.dart`
- `lib/core/util/database_utils.dart`
- `lib/features/catalog/data/datasources/catalog_data_source.dart`
- `lib/features/catalog/data/repositories/catalog_repository_impl.dart`
- `lib/features/catalog/domain/repositories/catalog_repository.dart`
- `lib/features/catalog/domain/usecases/remove_catalog_item_usecase.dart`
- `lib/features/catalog/presentation/blocs/catalog_bloc.dart`
- `lib/features/catalog/presentation/blocs/catalog_state.dart`
- `lib/features/catalog/presentation/pages/catalog_page.dart`
- `lib/features/catalog/presentation/widgets/catalog_item_card.dart`
- `lib/features/catalog/presentation/widgets/catalog_item_form_bottom_sheet.dart`
- `lib/features/catalog/presentation/widgets/quick_add_to_list_bottom_sheet.dart`
- `lib/features/category/data/repositories/category_repository_impl.dart`
- `lib/features/category/presentation/blocs/category_bloc.dart`
- `lib/features/category/presentation/blocs/category_state.dart`
- `lib/features/category/presentation/pages/category_page.dart`
- `lib/features/category/presentation/utils/category_icon_utils.dart`
- `lib/features/category/presentation/widgets/categories_tab_view.dart`
- `lib/features/category/presentation/widgets/category_form_bottom_sheet.dart`
- `lib/features/dashboard/presentation/pages/dashboard.dart`
- `lib/features/purchase_list/data/datasources/purchase_data_source.dart`
- `lib/features/purchase_list/data/repositories/purchase_repository_impl.dart`
- `lib/features/purchase_list/domain/repositories/purchase_repository.dart`
- `lib/features/purchase_list/domain/usecases/add_purchase_item_usecase.dart`
- `lib/features/purchase_list/domain/usecases/get_purchase_list_usecase.dart`
- `lib/features/purchase_list/domain/usecases/mark_item_as_purchased_usecase.dart`
- `lib/features/purchase_list/presentation/blocs/purchase_list/purchase_list_bloc.dart`
- `lib/features/purchase_list/presentation/blocs/purchase_list_editor/purchase_list_editor_bloc.dart`
- `lib/features/purchase_list/presentation/blocs/purchase_list_editor/purchase_list_editor_state.dart`
- `lib/features/purchase_list/presentation/pages/purchase_list_editor_page.dart`
- `lib/features/purchase_list/presentation/pages/purchase_list_page.dart`
- `lib/features/purchase_list/presentation/widgets/add_item_bottom_sheet.dart`
- `lib/features/purchase_list/presentation/widgets/purchase_list_card.dart`
- `lib/features/purchase_list/presentation/widgets/purchase_list_form_bottom_sheet.dart`
- `lib/features/purchase_list/presentation/widgets/quantity_update_bottom_sheet.dart`
- `lib/features/reports/data/datasources/reports_data_source.dart`
- `lib/features/reports/data/repositories/reports_repository_impl.dart`
- `lib/features/reports/domain/entities/price_trend_report.dart`
- `lib/features/reports/domain/entities/spending_report.dart`
- `lib/features/reports/presentation/blocs/reports_bloc.dart`
- `lib/features/reports/presentation/blocs/reports_state.dart`
- `lib/features/reports/presentation/pages/reports_page.dart`
- `lib/features/reports/presentation/widgets/category_breakdown_chart.dart`
- `lib/features/reports/presentation/widgets/price_trend_chart_card.dart`
- `lib/features/reports/presentation/widgets/spending_bar_chart.dart`
- `lib/features/reports/presentation/widgets/spending_summary_cards.dart`
- `lib/features/schedule/data/datasources/schedule_data_source.dart`
- `lib/features/schedule/data/repositories/schedule_repository_impl.dart`
- `lib/features/schedule/domain/repositories/schedule_repository.dart`
- `lib/features/schedule/domain/usecases/manage_schedule_usecase.dart`
- `lib/features/schedule/presentation/blocs/schedule_bloc.dart`
- `lib/features/schedule/presentation/blocs/schedule_state.dart`
- `lib/features/schedule/presentation/pages/schedule_detail_page.dart`
- `lib/features/schedule/presentation/pages/schedule_page.dart`
- `lib/features/schedule/presentation/widgets/schedule_card.dart`
- `lib/features/schedule/presentation/widgets/schedule_form_bottom_sheet.dart`
- `lib/features/settings/data/datasources/local/settings_local_data_source.dart`
- `lib/features/settings/data/models/user_settings_model.dart`
- `lib/features/settings/data/repositories/settings_repository_impl.dart`
- `lib/features/settings/domain/entities/user_settings.dart`
- `lib/features/settings/domain/repositories/settings_repository.dart`
- `lib/features/settings/presentation/blocs/settings_bloc.dart`
- `lib/features/settings/presentation/pages/settings_page.dart`
- `lib/features/settings/presentation/pages/settings_tab.dart`
- `lib/features/settings/presentation/widgets/settings_bottom_sheet.dart`
- `lib/features/shared/data/models/catalog_item_model.dart`
- `lib/features/shared/data/models/category_model.dart`
- `lib/features/shared/data/models/purchase_price_history_model.dart`
- `lib/features/shared/data/models/recipe.dart`
- `lib/features/shared/domain/entities/catalog_item.dart`
- `lib/features/shared/domain/entities/category.dart`
- `lib/features/shared/domain/entities/purchase_item.dart`
- `lib/features/shared/domain/entities/purchase_list.dart`
- `lib/features/shared/domain/entities/purchase_price_history.dart`
- `lib/features/shared/domain/entities/purchase_schedule.dart`
- `lib/features/shared/domain/entities/schedule_recurrence.dart`
- `lib/features/shared/presentation/widgets/app_empty_state.dart`
- `lib/features/shared/presentation/widgets/app_filter_chip_bar.dart`
- `lib/features/shared/presentation/widgets/app_kpi_card.dart`
- `lib/features/shared/presentation/widgets/app_search_bar.dart`
- `lib/features/shared/presentation/widgets/app_section_header.dart`
- `lib/features/shared/presentation/widgets/bottom_sheets/app_bottom_sheet.dart`
- `lib/features/shared/presentation/widgets/confirmation_dialog.dart`
- `lib/features/shared/presentation/widgets/context_menu.dart`
- `lib/features/shared/presentation/widgets/dialogs/delete_confirmation_dialog.dart`
- `lib/features/shared/presentation/widgets/settings_action_button.dart`
- `lib/features/shared/presentation/widgets/toast/app_toast.dart`
- `lib/main.dart`
- `pubspec.lock`
- `pubspec.yaml`
- `test/features/catalog/data/catalog_local_data_source_test.dart`
- `test/features/catalog/data/catalog_seed_service_test.dart`
- `test/features/catalog/presentation/catalog_bloc_test.dart`
- `test/features/category/data/category_local_data_source_test.dart`
- `test/features/category/presentation/category_bloc_test.dart`
- `test/features/purchase_list/data/purchase_local_data_source_test.dart`
- `test/features/purchase_list/presentation/bottom_sheet_and_completion_widget_test.dart`
- `test/features/purchase_list/presentation/purchase_list_bloc_test.dart`
- `test/features/purchase_list/presentation/purchase_list_editor_bloc_test.dart`
- `test/features/reports/data/price_trend_data_source_test.dart`
- `test/features/reports/data/reports_local_data_source_test.dart`
- `test/features/reports/presentation/reports_bloc_test.dart`
- `test/features/schedule/data/schedule_repository_impl_test.dart`
- `test/features/schedule/domain/schedule_recurrence_test.dart`
- `test/features/schedule/presentation/schedule_bloc_test.dart`
- `test/features/settings/presentation/settings_bloc_test.dart`
- `test/widget_test.dart`

## Verification

- **Passed:** `flutter clean && flutter pub get && dart run build_runner build --delete-conflicting-outputs` — exited 0 (`Built with build_runner/aot in 19s; wrote 2 outputs`).
- **Passed:** `dart format .` & `dart format --output=none --set-exit-if-changed .` — exited 0 (170 files checked, 0 formatting diffs remaining after applying Dart 3.14 tall-style formatting to 118 files).
- **Passed:** `flutter analyze --no-fatal-infos --no-fatal-warnings` — exited 0 (0 errors, 0 deprecated `material.dart`/`cupertino.dart`/`Radio`/`DropdownButtonFormField` notices; 33 pre-existing infos/warnings).
- **Passed:** `grep -rnE "package:flutter/(material|cupertino)\.dart" lib test scripts` — 0 matches; `grep -rn "UnimplementedError" lib` — 0 matches.
- **Passed:** `flutter test` — exited 0 (`+104: All tests passed!`).
- **Passed:** `flutter build apk --debug` — exited 0 (`Built build/app/outputs/flutter-apk/app-debug.apk` in 16.0s after keeping `compileSdk = 37` for `flutter_local_notifications` / `androidx.core:core:1.19.0`).
- **Passed:** `flutter build ios --debug --no-codesign` — exited 0 (`Built build/ios/iphoneos/Runner.app` in 24.5s); verified `test ! -e ios/Podfile && test ! -e ios/Podfile.lock && test ! -d ios/Pods` passed and `grep -i pod ios/Runner.xcodeproj/project.pbxproj` returned 0 matches.
- **Passed:** `python3 -m unittest discover -s scripts/tests -v` — Ran 18 tests, OK.
- **Passed:** `python3 scripts/validate_change_records.py --require-completed` and read-only `validate_diff_coverage` against all 148 working-tree paths (`is_valid=True`, `errors=[]`).

## Related artifacts

- Design Spec: `docs/superpowers/specs/2026-12-01-flutter-3-50-upgrade-design.md`
- Implementation Plan: `docs/superpowers/plans/2026-12-01-flutter-3-50-upgrade.md`
- GitHub Project #5: `https://github.com/users/KayesAshfaQ/projects/5`
- Tracking GitHub Issue: `#45` (`https://github.com/KayesAshfaQ/grocery_planner_app/issues/45`, `CLOSED`, Project #5 `Done`)

## Handoff

- All Flutter 3.50 / Dart 3.14 migration edits, native Android/iOS builds, unit/widget tests, workflow checks, and GitHub Project #5 (`Done` / `#45` closed) updates are complete; changes remain uncommitted in the working tree for review.
- Commit command:
  ```bash
  git add -A && git commit -m "chore: upgrade to Flutter 3.50, material_ui decoupling, and SwiftPM iOS" \
    -m "Change-Record: docs/changes/2026-12-01-flutter-3-50-upgrade.md"
  ```
