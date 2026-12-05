# Change: App-Wide Material 3 Color System & UX Overhaul

- **ID:** `2026-12-05-color-system-ux-overhaul`
- **Date:** 2026-12-05
- **Author:** Antigravity, for the project owner
- **Type:** refactor
- **Status:** completed

## Reason

Across the app, `primary` (`#00C97B`), `secondary` (`#0F766E`), and `semantic.success` (`#00A866`) all shared the same green hue family while `tertiary` was unset and `#FFFFFF` on `#00C97B` yielded ~2.2:1 contrast (below WCAG AA). This caused chromatic overload (green overuse) across `PurchaseListCard`, `PurchaseListEditorPage` (including green on **"Mark Unpurchased"** swipe actions and full-green snackbars next to the green FAB), and scattered hardcoded `Colors.*` / hex literals across features.

## Acceptance criteria

- All Material 3 `ColorScheme` roles (`primary`, `secondary`, `tertiary`, `error`, `inverseSurface`, containers, and paired `on*` tokens) and `AppSemanticColors` tokens (`success`, `warning`, `info`, `overBudget`, `snackBar*Accent`) meet WCAG 2.1 AA (>=4.5:1) in both Light and Dark themes.
- Category and chart colors resolve from one brightness-aware `AppColorPalette` in `lib/config/theme/app_color_palette.dart`.
- Swiping right on purchased items shows warm amber-orange (`semantic.warning` / `semantic.onWarning`) `"Mark Unpurchased"`; unpurchased items show emerald (`semantic.success` / `semantic.onSuccess`) `"Mark Purchased"`.
- `PurchaseListCard` differentiates `To Buy` (slate-blue info), `In Progress` (amber warning), and `Purchased` (emerald success), uses neutral `onSurface` for healthy spent/price text, and separates Budget vs. Items Bought progress bar colors.
- `AppToast` uses Material 3 `inverseSurface` floating snackbars with semantic accent icons/actions.
- Zero stray hardcoded `Colors.(green|red|blue|orange|grey|amber|yellow)` or `Color(0x...)` values remain in `lib/features/` or `lib/core/`.
- `dart format --output=none --set-exit-if-changed .`, `flutter analyze --no-fatal-infos --no-fatal-warnings`, `flutter test`, and `python3 scripts/validate_change_records.py` pass.

## Changes

- **Phase 0 (Tier 3 Governance & Issue Tracking):** Authored approved spec (`docs/superpowers/specs/2026-12-05-color-system-ux-overhaul-design.md`) and phased plan (`docs/superpowers/plans/2026-12-05-color-system-ux-overhaul.md`), and created GitHub Issue `#54`.
- **Phase 1 (Core Theme & Palette):**
  - Updated `AppTheme.lightTheme` and `AppTheme.darkTheme` with WCAG AA-verified **Refined Emerald Primary** (`#047857` / `#34D399`), **Slate-Ocean Secondary** (`#0369A1` / `#38BDF8`), **Warm Amber Tertiary** (`#B45309` / `#FBBF24`), `inverseSurface` / `onInverseSurface` / `inversePrimary`, and M3 component themes (`SnackBarThemeData`, `DialogThemeData`, `PopupMenuThemeData`, `SwitchThemeData`, `OutlinedButtonThemeData`, `TextButtonThemeData`, `SegmentedButtonThemeData`, `ProgressIndicatorThemeData`).
  - Expanded `AppSemanticColors` with `onSuccessContainer`, `onWarningContainer`, `onOverBudget`, `onOverBudgetContainer`, `info`, `onInfo`, `infoContainer`, `onInfoContainer`, and `snackBar*Accent` tokens, and differentiated `dark.mutedSurface` (`#283548`) from `_darkCardColor` (`#1E293B`).
  - Created `AppColorPalette` with deterministic Light/Dark 10-hue categorical color mapping and neutral `uncategorized` fallback.
- **Phase 2 (Shared UI Kit):** Migrated `AppToast` to floating Material 3 `inverseSurface` snackbars with semantic accent icons and optional actions; removed hardcoded `Colors.*` from `DeleteConfirmationDialog` and `ConfirmationDialog`; updated `AppEmptyState` (`secondaryContainer`), `AppSectionHeader` (neutral default `mutedSurface`/`subtleText`), `AppProgressBar` (theme-aware tinted track alpha), and `AppKpiCard` (`badgeBackgroundColor`).
- **Phase 3 (Purchase List UX):** Updated `PurchaseListCard` (`To Buy` = info, `In Progress` = warning, `Purchased` = success; neutral healthy spent text; distinct `info` Budget bar vs. `primary`/`success` Items bar; `48x48` overflow menu target), `PurchaseListEditorPage` (`semantic.warning`/`onWarning` on `"Mark Unpurchased"` swipe, category-colored section headers via `AppColorPalette`, neutral unpurchased item prices, `tooltip: 'Back'`, `subtleText` unchecked border >=3:1, stepper `Semantics` labels, `AppToast.showWarning`/`showSuccess`), and `PurchaseListPage` (`AppToast.showWarning`).
- **Phase 4 (Cross-App Consistency):** Replaced duplicated palettes in `CatalogItemCard`, `CategoriesTabView`, and `CategoryBreakdownChart` with `AppColorPalette.forCategory`; aligned `ScheduleCard`, `SchedulePage`, `ScheduleDetailPage`, `SpendingSummaryCards` (container-paired badge colors), `SpendingBarChart`, `PriceTrendChartCard`, `QuickAddToListBottomSheet`, `CategoryFormBottomSheet`, `SettingsPage`, and `DatabaseUtils` with centralized theme tokens.
- **Phase 5 (Tests, A11y Audit & Living Docs):** Added `test/config/theme/app_theme_test.dart` and `test/features/purchase_list/presentation/purchase_list_color_ux_test.dart`, ran `flutter_a11y_agent` audit and resolved contrast/target/semantics findings, and synced `CHANGELOG.md`, `docs/ARCHITECTURE.md`, and `docs/FEATURES.md`.

## Files

- `docs/changes/2026-12-05-color-system-ux-overhaul.md`
- `docs/superpowers/specs/2026-12-05-color-system-ux-overhaul-design.md`
- `docs/superpowers/plans/2026-12-05-color-system-ux-overhaul.md`
- `CHANGELOG.md`
- `docs/ARCHITECTURE.md`
- `docs/FEATURES.md`
- `lib/config/theme/app_color_palette.dart`
- `lib/config/theme/app_semantic_colors.dart`
- `lib/config/theme/app_theme.dart`
- `lib/core/util/database_utils.dart`
- `lib/features/catalog/presentation/widgets/catalog_item_card.dart`
- `lib/features/catalog/presentation/widgets/quick_add_to_list_bottom_sheet.dart`
- `lib/features/category/presentation/widgets/categories_tab_view.dart`
- `lib/features/category/presentation/widgets/category_form_bottom_sheet.dart`
- `lib/features/purchase_list/presentation/pages/purchase_list_editor_page.dart`
- `lib/features/purchase_list/presentation/pages/purchase_list_page.dart`
- `lib/features/purchase_list/presentation/widgets/purchase_list_card.dart`
- `lib/features/reports/presentation/widgets/category_breakdown_chart.dart`
- `lib/features/reports/presentation/widgets/price_trend_chart_card.dart`
- `lib/features/reports/presentation/widgets/spending_bar_chart.dart`
- `lib/features/reports/presentation/widgets/spending_summary_cards.dart`
- `lib/features/schedule/presentation/pages/schedule_detail_page.dart`
- `lib/features/schedule/presentation/pages/schedule_page.dart`
- `lib/features/schedule/presentation/widgets/schedule_card.dart`
- `lib/features/settings/presentation/pages/settings_page.dart`
- `lib/features/shared/presentation/widgets/app_empty_state.dart`
- `lib/features/shared/presentation/widgets/app_kpi_card.dart`
- `lib/features/shared/presentation/widgets/app_progress_bar.dart`
- `lib/features/shared/presentation/widgets/app_section_header.dart`
- `lib/features/shared/presentation/widgets/confirmation_dialog.dart`
- `lib/features/shared/presentation/widgets/dialogs/delete_confirmation_dialog.dart`
- `lib/features/shared/presentation/widgets/toast/app_toast.dart`
- `test/config/theme/app_theme_test.dart`
- `test/features/purchase_list/presentation/purchase_list_color_ux_test.dart`

## Verification

- `dart format --output=none --set-exit-if-changed .` -> **Passed** (`Formatted 190 files (0 changed)`, exit code 0).
- `flutter analyze --no-fatal-infos --no-fatal-warnings` -> **Passed** (0 errors; 33 pre-existing info/experimental warnings, exit code 0).
- `flutter test` -> **Passed** (166 / 166 tests passed, including `test/config/theme/app_theme_test.dart` and `test/features/purchase_list/presentation/purchase_list_color_ux_test.dart`).
- `grep -rn "UnimplementedError" lib/` -> **Passed** (0 matches).
- `grep -rnE "Color\(0x|Colors\.(green|red|blue|orange|grey|amber|yellow)" lib/features/ lib/core/` -> **Passed** (0 matches).
- `flutter_a11y_agent` audit -> **Completed**; contrast, `48x48` menu target, unchecked checkbox border, dark `mutedSurface` track contrast, and button label/semantics fixes applied and re-verified via `flutter test`.
- `python3 scripts/validate_change_records.py --files docs/changes/2026-12-05-color-system-ux-overhaul.md --require-completed` -> **Passed** (validated after final edit).

## Related artifacts

- Spec: `docs/superpowers/specs/2026-12-05-color-system-ux-overhaul-design.md`
- Plan: `docs/superpowers/plans/2026-12-05-color-system-ux-overhaul.md`
- GitHub Issue: `#54` (`https://github.com/KayesAshfaQ/grocery_planner_app/issues/54`)
- GitHub Project #5: Pending card add/status sync (`https://github.com/users/KayesAshfaQ/projects/5`)

## Handoff

- **Uncommitted workspace note:** All color-system overhaul changes above are complete and verified in the working tree alongside prior uncommitted changes tracked by `docs/changes/2026-12-05-purchaselist-detail-hero-ui.md` (`app_router.dart`, `service_locator.dart`, `purchase_list_bloc.dart`, `purchase_list_editor_bloc*`, `purchase_list_form_bottom_sheet.dart`, `purchase_list_hero_navigation_test.dart`). Commit cleanly with `Change-Record: docs/changes/2026-12-05-color-system-ux-overhaul.md`.
- **Pending GitHub Project #5 Kanban sync:** `gh project item-add` failed because the local `gh` auth token lacked the `read:project` scope. Once refreshed (`gh auth refresh -s read:project`), add issue `#54` to Project #5, set `Status` to `Done` (`98236657`), and close `#54` referencing this change record.
