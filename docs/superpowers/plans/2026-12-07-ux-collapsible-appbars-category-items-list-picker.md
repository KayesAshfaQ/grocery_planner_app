# Collapsible AppBars, Category Items Sheet, Category View Toggle & Modern Shopping List Picker — Implementation Plan

- **Date:** 2026-12-07
- **Spec:** [2026-12-07-ux-collapsible-appbars-category-items-list-picker-design](../specs/2026-12-07-ux-collapsible-appbars-category-items-list-picker-design.md)
- **Change Record:** [2026-12-07-ux-collapsible-appbars-category-items-list-picker](../../changes/2026-12-07-ux-collapsible-appbars-category-items-list-picker.md)
- **GitHub Issue / Project #5:** Pending creation & board sync (`gh` CLI unauthenticated in sandbox; see change record `## Handoff`)

## Phased TDD Implementation Steps

### Phase 1: Shared UI Primitives & Search Helper
1. Extend `AppBottomSheet` with optional `titleLeading`, `subtitle`, and `headerTrailing` parameters.
2. Create `lib/features/shared/presentation/widgets/pinned_tab_bar_header_delegate.dart`.
3. Add `CatalogSearchUtils.hasDirectItemMatchInCategory` in `lib/features/shared/presentation/utils/catalog_search_utils.dart`.
4. Create `lib/features/shared/presentation/widgets/shopping_list_picker_bottom_sheet.dart` (`ShoppingListPickerField` + `ShoppingListPickerBottomSheet`).
5. Add unit/widget tests in `test/features/shared/presentation/shopping_list_picker_widget_test.dart`.

### Phase 2: Category View Persistence, Item Form Pre-selection & Category Items Sheet
1. Create `lib/features/category/presentation/utils/category_view_mode_prefs.dart` (`CategoryViewMode` + `SharedPreferences` persistence).
2. Add optional `initialCategory` to `CatalogItemFormBottomSheet` (`CatalogItemFormConfig.forAdd` / `showAdd`).
3. Create `lib/features/catalog/presentation/widgets/category_items_bottom_sheet.dart` (full-screen modal `MaterialPageRoute(fullscreenDialog: true)` with `Scaffold`, `AppBar` left close button, fixed `AppSearchBar`, and bottom-right `Add Item` Extended FAB).
4. Refactor `lib/features/category/presentation/widgets/categories_tab_view.dart` to `CustomScrollView` supporting Grid/List modes and `onCategoryTap`.
5. Update `lib/features/category/presentation/pages/category_page.dart` with `CatalogBloc`, view toggle, and category tap handling.
6. Add widget tests in `test/features/catalog/presentation/category_items_bottom_sheet_test.dart`.

### Phase 3: Collapsible AppBars (`CatalogPage`, `SchedulePage`, `ReportsPage`)
1. Refactor `CatalogPage` and `_CatalogItemsTabView` to `SafeArea(bottom: false)` + `NestedScrollView` + floating/snap `SliverAppBar(primary: false)` + collapsing `AppSearchBar` + pinned `TabBar` + Categories-only Grid/List toggle + smart `CategoryItemsBottomSheet` handoff.
2. Refactor `SchedulePage` to `SafeArea(bottom: false)` + `NestedScrollView` + floating/snap `SliverAppBar(primary: false)` + collapsing `TableCalendar` / date filter chip + pinned `TabBar`.
3. Refactor `ReportsPage` to `SafeArea(bottom: false)` + `CustomScrollView` + floating/snap `SliverAppBar(primary: false)` + scrolling `Weekly | Monthly` toggle + pinned `_PinnedDateRangeHeaderDelegate` inside `RefreshIndicator`.
4. Update `catalog_page_smart_search_test.dart`, `schedule_page_widget_test.dart`, and add `reports_page_widget_test.dart`.

### Phase 4: Modern Shopping List Picker Integration
1. Integrate `ShoppingListPickerField` into `QuickAddToListBottomSheet` (with `"Already in list"` IDs and inline `onCreateNewList`).
2. Integrate `ShoppingListPickerField` into `ScheduleFormBottomSheet` (with validation and optional inline list creation).
3. Update `quick_add_to_list_widget_test.dart` and `schedule_page_widget_test.dart`.

### Phase 5: Living Docs & Quality Gates
1. Sync `CHANGELOG.md` and `docs/FEATURES.md`.
2. Finalize `docs/changes/2026-12-07-ux-collapsible-appbars-category-items-list-picker.md`.
3. Run `dart format`, `flutter analyze`, `flutter test`, and `python3 scripts/validate_change_records.py`.
