# App-Wide Material 3 Color System & UX Overhaul — Implementation Plan

- **Date:** 2026-12-05
- **Spec:** [2026-12-05-color-system-ux-overhaul-design](../specs/2026-12-05-color-system-ux-overhaul-design.md)
- **Change Record:** [2026-12-05-color-system-ux-overhaul](../../changes/2026-12-05-color-system-ux-overhaul.md)
- **GitHub Issue / Project #5:** [#54](https://github.com/KayesAshfaQ/grocery_planner_app/issues/54) (Project #5 board add pending `read:project` token scope)

## Phase 1: Core Color Architecture & Material 3 Theme Tokens

1. Create `lib/config/theme/app_color_palette.dart` with Light/Dark categorical palettes and deterministic `AppColorPalette.forCategory(brightness, categoryId:, categoryName:)` plus `uncategorized(brightness)`.
2. Expand `lib/config/theme/app_semantic_colors.dart` with `onSuccessContainer`, `onWarningContainer`, `onOverBudget`, `onOverBudgetContainer`, `info`, `onInfo`, `infoContainer`, `onInfoContainer`, and `snackBar*Accent` tokens.
3. Update `lib/config/theme/app_theme.dart` with full Light & Dark `ColorScheme` (including `tertiary*`, `errorContainer*`, `inverseSurface*`) and Material 3 component themes (`snackBarTheme`, `dialogTheme`, `popupMenuTheme`, `switchTheme`, `textButtonTheme`, `outlinedButtonTheme`, `segmentedButtonTheme`, `progressIndicatorTheme`).
4. Add `test/config/theme/app_theme_test.dart` to enforce WCAG 2.1 AA (>=4.5:1) contrast ratios and `AppColorPalette` determinism.

## Phase 2: Shared UI Kit & Feedback System

1. Update `lib/features/shared/presentation/widgets/toast/app_toast.dart` to use Material 3 `inverseSurface` / `onInverseSurface` with semantic accent icons/actions and optional `actionLabel`/`onAction` on `showSuccess`/`showError`/`showInfo`/`showWarning`.
2. Update `delete_confirmation_dialog.dart` (`Color? deleteColor` -> `colorScheme.error`), `app_empty_state.dart` (`secondaryContainer`/`onSecondaryContainer`), `app_section_header.dart` (neutral default `mutedSurface`/`subtleText`), and `app_progress_bar.dart` (Light/Dark tinted track opacity).

## Phase 3: Purchase List Experience

1. Update `lib/features/purchase_list/presentation/widgets/purchase_list_card.dart` for distinct status pills (`To Buy` = info, `In Progress` = warning, `Purchased` = success), neutral spent text when healthy, distinct Budget vs Items Bought bars, and paired `on*Container` text.
2. Update `lib/features/purchase_list/presentation/pages/purchase_list_editor_page.dart`:
   - Warm amber-orange (`semantic.warning`/`onWarning`) swipe background on **"Mark Unpurchased"** vs emerald (`semantic.success`/`onSuccess`) on **"Mark Purchased"**.
   - Category section headers colored via `AppColorPalette.forCategory`.
   - Neutral `onSurface` price text for unpurchased items.
   - Replace hardcoded `Colors.orange` / solid-green snackbars with `AppToast.showWarning` / `AppToast.showSuccess`.
3. Update `lib/features/purchase_list/presentation/pages/purchase_list_page.dart` to use `AppToast.showWarning`.

## Phase 4: Cross-App Consistency

1. Replace duplicated category/chart palettes in `catalog_item_card.dart`, `categories_tab_view.dart`, and `category_breakdown_chart.dart` with `AppColorPalette.forCategory`.
2. Replace hardcoded colors in `quick_add_to_list_bottom_sheet.dart`, `category_form_bottom_sheet.dart`, `settings_page.dart`, and `database_utils.dart`.
3. Align `schedule_card.dart`, `schedule_page.dart`, `spending_summary_cards.dart`, `spending_bar_chart.dart`, and `price_trend_chart_card.dart` with the new semantic & secondary/tertiary tokens.

## Phase 5: Verification, Accessibility Audit & Docs Finalization

1. Add widget tests for `PurchaseListEditorPage` swipe colors, `PurchaseListCard` status/progress colors, and `AppToast` Material 3 styling.
2. Audit `lib/features/` and `lib/core/` for zero stray hardcoded colors.
3. Run `flutter_a11y_agent` audit, `dart format`, `flutter analyze`, and `flutter test`.
4. Sync `CHANGELOG.md`, `docs/ARCHITECTURE.md`, `docs/FEATURES.md`, finalize `docs/changes/2026-12-05-color-system-ux-overhaul.md`, and run `python3 scripts/validate_change_records.py`.
