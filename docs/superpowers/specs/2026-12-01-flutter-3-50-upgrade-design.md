# Flutter 3.50 Upgrade & Material/Cupertino Decoupling — Design Specification

- **Date:** 2026-12-01
- **Owner:** Antigravity, for the project owner
- **Status:** Approved (2026-12-01)
- **Change record:** [2026-12-01-flutter-3-50-upgrade](../../changes/2026-12-01-flutter-3-50-upgrade.md)
- **GitHub Issue / Project #5:** [#45](https://github.com/KayesAshfaQ/grocery_planner_app/issues/45)

## Purpose & Decisions

Align Grocery Planner App cleanly with **Flutter 3.50.0 / Dart 3.14.0**, which formally deprecates the embedded `package:flutter/material.dart` and `package:flutter/cupertino.dart` libraries in favor of standalone `material_ui` and `cupertino_ui` packages, and updates Android and iOS project templates (UIScene `SceneDelegate`, Swift Package Manager by default, and Android Gradle Plugin 9 alignment).

Three architectural decisions were explicitly approved by the user on 2026-12-01:

1. **Pure Material 3 via `material_ui` (no `cupertino_ui`):** Migrate all 48 `package:flutter/material.dart` imports in `lib/` and `test/` to `package:material_ui/material_ui.dart`, drop the unused `cupertino_icons` dependency, and do not introduce `cupertino_ui`. The app maintains its unified Fresh Emerald Material 3 experience across Android and iOS.
2. **SwiftPM-only iOS (remove CocoaPods):** All 5 native iOS plugins (`add_2_calendar`, `connectivity_plus`, `flutter_local_notifications`, `shared_preferences_foundation`, `sqflite_darwin`) already resolve via `FlutterGeneratedPluginSwiftPackage`. Remove CocoaPods artifacts (`ios/Podfile`, `ios/Podfile.lock`, `ios/Pods/`, and CocoaPods build phases/configs in Xcode) while retaining the 3.50 template's iOS 15 deployment target, `UIScene` manifest, `SceneDelegate.swift`, and `FlutterImplicitEngineDelegate`.
3. **Deprecation cleanup & minor/patch bumps only:** Fix the remaining Flutter 3.32/3.33+ framework deprecations (`RadioGroup`, `DropdownButtonFormField.initialValue`) and minor analyzer items in touched areas, and bump direct/dev dependencies only within their current major version bounds. Major package bumps (`go_router` 18, `get_it` 9, `connectivity_plus` 7, `equatable` 3) are deferred and recorded on `docs/ROADMAP.md`.

## Scope & Non-Goals

### In Scope
- Updating `pubspec.yaml` SDK constraints (`sdk: ^3.14.0`, `flutter: '>=3.50.0'`), replacing `cupertino_icons` with `material_ui: ^1.12.0`, and minor/patch dependency bumps.
- Automated `dart fix --apply --code=migrate_design_widgets` migration across `lib/` and `test/` plus verification of zero remaining `package:flutter/material.dart` or `package:flutter/cupertino.dart` imports.
- Replacing deprecated `Radio(groupValue:, onChanged:)` with `RadioGroup` in `settings_bottom_sheet.dart`, replacing `DropdownButtonFormField.value` with `initialValue` (plus `ValueKey` where state-driven/async), and cleaning up two minor analyzer infos (`schedule_detail_page.dart`, `app_bottom_sheet.dart`).
- Aligning Android Gradle/manifest configuration with the Flutter 3.50 template (removing `id("kotlin-android")`, retaining explicit `compileSdk = 37` required by `flutter_local_notifications` / `androidx.core:core:1.19.0`, matching `gradle.properties` template comments, setting `android:label="Grocery Planner"`).
- Aligning iOS configuration with the Flutter 3.50 template (`SceneDelegate.swift`, `Info.plist` `$(PRODUCT_MODULE_NAME).SceneDelegate`, keeping `AppDelegate.swift` `FlutterImplicitEngineDelegate` & `Runner.xcscheme` pre-action, removing CocoaPods wiring).
- Pinning `flutter-version: 3.50.0` in GitHub Actions workflows and syncing living documentation (`CHANGELOG.md`, `docs/ARCHITECTURE.md`, `README.md`, `AGENTS.md`, `.github/copilot-instructions.md`, `docs/ROADMAP.md`).

### Non-Goals
- Adopting `cupertino_ui` or adaptive iOS widget variants.
- Major version upgrades of `go_router`, `get_it`, `connectivity_plus`, or `equatable`.
- Floor SQLite schema changes or database migrations (`AppDatabase` stays at v3).
- Refactoring pre-existing unrelated analyzer warnings (`Floor` `@TypeConverters` experimental annotations, `network_info.dart` connectivity list comparison, `database_utils.dart` async `BuildContext`).

## Architecture & Data / Schema Impact

- **Clean Architecture & Floor DB:** No changes to `domain/`, `data/` entity contracts, `AppDatabase` (remains v3), DAOs, or `AppEventBus` contracts.
- **Presentation Layer:** Imports shift from Flutter SDK Material (`package:flutter/material.dart`) to standalone `package:material_ui/material_ui.dart`. `package:flutter/services.dart` stays on core Flutter SDK.
- **Native Platforms:**
  - Android remains on AGP `9.3.1`, Gradle `9.5.0`, Kotlin `2.4.20`, Java `17`, with `android.newDsl=false` and `android.builtInKotlin=false` matching the Flutter 3.50 template; `id("kotlin-android")` is removed from `android/app/build.gradle.kts`, while `compileSdk = 37` is kept explicitly because `flutter.compileSdkVersion` resolves to `36` in Flutter 3.50 whereas `flutter_local_notifications` and `androidx.core:core:1.19.0` require Android SDK `37`. Release signing via `key.properties` fallback to debug signing stays unchanged.
  - iOS targets iOS 15.0 minimum, uses `UIApplicationSceneManifest` with `$(PRODUCT_MODULE_NAME).SceneDelegate` subclassing `FlutterSceneDelegate`, `FlutterImplicitEngineDelegate` in `AppDelegate.swift`, and `FlutterGeneratedPluginSwiftPackage` (SwiftPM) without CocoaPods.

## UI / Research References

- Local template comparison against `flutter create --org dev.solobit --platforms android,ios` on Flutter 3.50.0 / Dart 3.14.0.
- Local static analysis via `flutter analyze` and `dart fix --dry-run --code=migrate_design_widgets`.
- Local `flutter pub outdated` inspection confirming `material_ui 1.12.0` resolution.

## Decision History

- **2026-12-01 (Planning Interview):** User selected:
  1. Pure Material 3 (`material_ui` only, drop `cupertino_icons`, skip `cupertino_ui`).
  2. SwiftPM-only iOS (deintegrate/remove CocoaPods).
  3. Fix other 3.50/3.32+ deprecations (`RadioGroup`, `DropdownButtonFormField.initialValue`) + minor/patch package bumps only.
- **2026-12-01 (Plan Approval):** User approved the Antigravity implementation plan (`/Users/kays/.gemini/antigravity/brain/ae95e8c5-55d2-48a2-96aa-95ed9145729b/implementation_plan.md`).

## Acceptance Criteria

- `pubspec.yaml` specifies `sdk: ^3.14.0`, `flutter: '>=3.50.0'`, `material_ui: ^1.12.0`, removes `cupertino_icons`, and includes only minor/patch package bumps.
- Zero occurrences of `package:flutter/material.dart` or `package:flutter/cupertino.dart` remain across `lib/` and `test/`.
- `flutter analyze --no-fatal-infos --no-fatal-warnings` completes with 0 errors and 0 `material.dart`/deprecation warnings for `Radio` or `DropdownButtonFormField`.
- `dart format --output=none --set-exit-if-changed .` and `flutter test` pass completely.
- `flutter build apk --debug` passes with AGP 9 + explicit `compileSdk = 37` (required by `flutter_local_notifications` / `androidx.core:core:1.19.0`).
- `flutter build ios --debug --no-codesign` passes using SwiftPM-only (`ios/Podfile`, `ios/Podfile.lock`, and `ios/Pods/` remain absent).
- CI workflows pin `flutter-version: 3.50.0`, living docs reflect the new stack, workflow tests pass, and change-record coverage validation succeeds.
