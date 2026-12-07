# Change: Collapsible AppBars, Category Items Sheet, View Toggle & Modern List Picker

- **ID:** `2026-12-07-ux-collapsible-appbars-category-items-list-picker`
- **Date:** 2026-12-07
- **Author:** Antigravity, for the project owner
- **Type:** feature
- **Status:** completed

## Reason

Enhance mobile ergonomics, category browsing, and list selection across the app:
1. `CatalogPage`, `SchedulePage`, and `ReportsPage` used fixed `AppBar`s, consuming vertical viewport space during scrolling.
2. Tapping a category card opened the category edit bottom sheet instead of browsing/searching items inside that category.
3. Category browsing only offered a 2-column grid with no AppBar toggle for switching between Grid and List layouts.
4. `QuickAddToListBottomSheet` (and `ScheduleFormBottomSheet`) used a legacy `DropdownButtonFormField` for selecting a target shopping list.

## Acceptance criteria

- `CatalogPage`, `SchedulePage`, and `ReportsPage` wrap their scroll views in `SafeArea(bottom: false)` with floating + snap `SliverAppBar(primary: false)`s (`CatalogPage` and `SchedulePage` pin their `TabBar`s; `ReportsPage` pins its `< Date Range >` navigator below the safe area).
- Tapping a category opens `CategoryItemsBottomSheet` as a full-screen modal (`MaterialPageRoute(fullscreenDialog: true)`) with a left `×` close button, fixed `AppSearchBar` with smart search pre-fill, Quick Add, Edit/Delete, and bottom-right `Add Item` Extended FAB pre-assigned to that category.
- `CatalogPage` (when Categories tab is active) and `CategoryPage` provide an AppBar Grid/List toggle persisted via `SharedPreferences`.
- `QuickAddToListBottomSheet` and `ScheduleFormBottomSheet` use a modern `ShoppingListPickerField` + searchable `ShoppingListPickerBottomSheet` with Active/Purchased badges, item counts, `"Already in list"` indicator, and inline `"+ Create New List"`.
- `dart format --output=none --set-exit-if-changed .`, `flutter analyze --no-fatal-infos --no-fatal-warnings`, `flutter test`, and `python3 scripts/validate_change_records.py` pass cleanly.

## Changes

- **Collapsible AppBars, Safe Areas & Pinned Reports Date Bar (`CatalogPage`, `SchedulePage`, `ReportsPage`, `PinnedTabBarHeaderDelegate`):**
  - Added `lib/features/shared/presentation/widgets/pinned_tab_bar_header_delegate.dart` (`SliverPersistentHeaderDelegate` wrapping `TabBar` on an opaque `Material` surface with `rebuildKey` support).
  - Updated `CatalogPage` (`_CatalogItemsTabView`) and `SchedulePage` to `SafeArea(bottom: false)` + `NestedScrollView(floatHeaderSlivers: true)` with floating + snap `SliverAppBar(primary: false)`s, collapsing search bar / `TableCalendar` + date chip (`LegacyMaterialSurface` preserved), and pinned `TabBar`s.
  - Updated `ReportsPage` to `SafeArea(bottom: false)` + `CustomScrollView` inside `RefreshIndicator` with a floating + snap `SliverAppBar(primary: false)`, scrolling `Weekly | Monthly` toggle, and `_PinnedDateRangeHeaderDelegate` pinning the `< Date Range >` navigation card (with jump-to-current and refresh indicator) beneath the status-bar safe area.
- **Full-Screen Modal Category Items Page (`CategoryItemsBottomSheet`, `AppBottomSheet`, `CatalogItemFormBottomSheet`, `CatalogSearchUtils`):**
  - Added optional backwards-compatible header slots (`titleLeading`, `subtitle`, `headerTrailing`) to `AppBottomSheet`.
  - Added optional `initialCategory` to `CatalogItemFormConfig.forAdd` and `CatalogItemFormBottomSheet.showAdd`.
  - Added `CatalogSearchUtils.hasDirectItemMatchInCategory` so tapping a category from `CatalogPage` pre-fills `CategoryItemsBottomSheet`'s search bar only when the active query matches items inside that category (leaving it empty for category-name-only queries).
  - Created `CategoryItemsBottomSheet` pushed via `MaterialPageRoute(fullscreenDialog: true)` over the root navigator with a `Scaffold`, fixed `AppBar` (left `×` close button, category avatar, title, and live item count), fixed `AppSearchBar`, rounded item tiles live-synced with `CatalogBloc` (Quick Add on tap/button, `•••` Edit/Delete actions), and a bottom-right `Add Item` Extended FAB pre-selected to the category.
- **Persisted Category Grid/List Toggle (`CategoryViewModePrefs`, `CategoriesTabView`, `CategoryPage`, `CatalogPage`):**
  - Created `CategoryViewModePrefs` (`category_view_mode` in `SharedPreferences`, defaulting to Grid and safe when `SharedPreferences` isn't registered).
  - Refactored `CategoriesTabView` to `CustomScrollView` supporting both `CategoryViewMode.grid` (`SliverGrid`) and `CategoryViewMode.list` (`SliverList.separated`) plus `onCategoryTap`.
  - Added the Grid/List toggle `IconButton` in `CatalogPage` (visible when the `Categories` tab is active) and `CategoryPage` (always visible, now providing `CatalogBloc` alongside `CategoryBloc`).
- **Modern Reusable Shopping List Picker (`ShoppingListPickerField`, `ShoppingListPickerBottomSheet`, `QuickAddToListBottomSheet`, `ScheduleFormBottomSheet`):**
  - Created `ShoppingListPickerField` (`FormField<PurchaseList>`-backed) and searchable `ShoppingListPickerBottomSheet` with Active/Purchased status pills, item count badges, `"Already in list"` indicator, and inline `"+ Create New List"` creation flow (plus empty-search quick-create CTA).
  - Replaced `DropdownButtonFormField` in `QuickAddToListBottomSheet` and `ScheduleFormBottomSheet` with `ShoppingListPickerField` + inline `AddPurchaseListUsecase` creation.
- **Tests & Living Docs:**
  - Added `shopping_list_picker_widget_test.dart`, `category_items_bottom_sheet_test.dart`, and `reports_page_widget_test.dart`; updated `catalog_page_smart_search_test.dart`, `quick_add_to_list_widget_test.dart`, and `schedule_page_widget_test.dart`.
  - Synced `CHANGELOG.md` and `docs/FEATURES.md`.

## Files

- `CHANGELOG.md`
- `docs/FEATURES.md`
- `docs/changes/2026-12-07-ux-collapsible-appbars-category-items-list-picker.md`
- `docs/superpowers/plans/2026-12-07-ux-collapsible-appbars-category-items-list-picker.md`
- `docs/superpowers/specs/2026-12-07-ux-collapsible-appbars-category-items-list-picker-design.md`
- `lib/features/catalog/presentation/pages/catalog_page.dart`
- `lib/features/catalog/presentation/widgets/catalog_item_form_bottom_sheet.dart`
- `lib/features/catalog/presentation/widgets/category_items_bottom_sheet.dart`
- `lib/features/catalog/presentation/widgets/quick_add_to_list_bottom_sheet.dart`
- `lib/features/category/presentation/pages/category_page.dart`
- `lib/features/category/presentation/utils/category_view_mode_prefs.dart`
- `lib/features/category/presentation/widgets/categories_tab_view.dart`
- `lib/features/reports/presentation/pages/reports_page.dart`
- `lib/features/schedule/presentation/pages/schedule_page.dart`
- `lib/features/schedule/presentation/widgets/schedule_form_bottom_sheet.dart`
- `lib/features/shared/presentation/utils/catalog_search_utils.dart`
- `lib/features/shared/presentation/widgets/bottom_sheets/app_bottom_sheet.dart`
- `lib/features/shared/presentation/widgets/pinned_tab_bar_header_delegate.dart`
- `lib/features/shared/presentation/widgets/shopping_list_picker_bottom_sheet.dart`
- `test/features/catalog/presentation/catalog_page_smart_search_test.dart`
- `test/features/catalog/presentation/category_items_bottom_sheet_test.dart`
- `test/features/catalog/presentation/quick_add_to_list_widget_test.dart`
- `test/features/reports/presentation/reports_page_widget_test.dart`
- `test/features/schedule/presentation/schedule_page_widget_test.dart`
- `test/features/shared/presentation/shopping_list_picker_widget_test.dart`

## Verification

- `dart format --output=none --set-exit-if-changed .` -> **Passed** (`Formatted 205 files (0 changed)`, exit code 0).
- `flutter analyze --no-fatal-infos --no-fatal-warnings` -> **Passed** (0 errors; 37 pre-existing/info lints only, exit code 0).
- `flutter test` -> **Passed** (`191 / 191` tests passed, exit code 0, including `shopping_list_picker_widget_test.dart`, `category_items_bottom_sheet_test.dart`, `reports_page_widget_test.dart`, `catalog_page_smart_search_test.dart`, `quick_add_to_list_widget_test.dart`, and `schedule_page_widget_test.dart`).
- `python3 scripts/validate_change_records.py --files docs/changes/2026-12-07-ux-collapsible-appbars-category-items-list-picker.md --require-completed` -> **Passed** (exit code 0).

## Related artifacts

- Spec: `docs/superpowers/specs/2026-12-07-ux-collapsible-appbars-category-items-list-picker-design.md`
- Plan: `docs/superpowers/plans/2026-12-07-ux-collapsible-appbars-category-items-list-picker.md`
- GitHub Issue / Project #5: Pending creation & board sync (`gh` CLI unauthenticated in sandbox; `https://github.com/users/KayesAshfaQ/projects/5`)

## Handoff

- **Commit status:** All implementation, test, and documentation changes are verified and committed on `dev` with trailer `Change-Record: docs/changes/2026-12-07-ux-collapsible-appbars-category-items-list-picker.md`.
- **Pending GitHub Issue & Project #5 sync:** `gh` CLI is not authenticated in the sandbox environment. Create/link the tracking issue on `KayesAshfaQ/grocery_planner_app`, move the Project #5 card to `Done`, and cite `#<num>` under `## Related artifacts`.
