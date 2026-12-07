# Collapsible AppBars, Category Items Sheet, Category View Toggle & Modern Shopping List Picker — Design Specification

- **Date:** 2026-12-07
- **Owner:** KayesAshfaQ (authored with Antigravity)
- **Status:** Approved (2026-12-07)
- **Plan:** [2026-12-07-ux-collapsible-appbars-category-items-list-picker](../plans/2026-12-07-ux-collapsible-appbars-category-items-list-picker.md)
- **Change Record:** [2026-12-07-ux-collapsible-appbars-category-items-list-picker](../../changes/2026-12-07-ux-collapsible-appbars-category-items-list-picker.md)
- **GitHub Issue / Project #5:** Pending creation & board sync (`gh` CLI unauthenticated in sandbox; see change record `## Handoff`)

## Purpose & Approved Decisions

Four UX and navigation improvements were requested across Catalog, Categories, Schedule, Reports, and Quick Add:
1. **Collapsible AppBars:** `CatalogPage`, `SchedulePage`, and `ReportsPage` used static pinned `AppBar`s, consuming vertical space while scrolling (especially on `SchedulePage` with `TableCalendar` and `CatalogPage` with search + tabs).
2. **Category Tap → Items Sheet:** Tapping a category card previously opened the Category edit form instead of browsing items inside that category.
3. **Category Grid / List View Toggle:** Category browsing only offered a 2-column grid with no way to switch to a compact list layout.
4. **Modern Shopping List Picker:** `QuickAddToListBottomSheet` (and `ScheduleFormBottomSheet`) used a legacy `DropdownButtonFormField` for selecting a target shopping list.

### Approved Decisions (`/grill-me`, 2026-12-07)

1. **Floating + Snap Collapsible AppBars (`Catalog`, `Schedule`, `Reports`) with Safe Area & Pinned Reports Date Bar:**
   - **Catalog:** `SafeArea(bottom: false)` wrapping `NestedScrollView(floatHeaderSlivers: true)` with a floating + snap `SliverAppBar(primary: false)`, collapsing shared `AppSearchBar` (`SliverToBoxAdapter`), and pinned `TabBar` (`SliverPersistentHeader` via `PinnedTabBarHeaderDelegate`). Inner `Items` and `Categories` views use `CustomScrollView` sharing `PrimaryScrollController`.
   - **Schedule:** `SafeArea(bottom: false)` wrapping `NestedScrollView(floatHeaderSlivers: true)` with a floating + snap `SliverAppBar(primary: false)`, collapsing `TableCalendar` card (`LegacyMaterialSurface` preserved) and date filter chip (`SliverToBoxAdapter`), and pinned `Upcoming | Completed` `TabBar` (`PinnedTabBarHeaderDelegate`).
   - **Reports:** `SafeArea(bottom: false)` wrapping `RefreshIndicator` + `CustomScrollView` with a floating + snap `SliverAppBar(primary: false)`, scrolling `Weekly | Monthly` `SegmentedButton`, and pinned `< Date Range >` navigator (`_PinnedDateRangeHeaderDelegate`) above scrolling charts.
2. **Full-Screen Modal Category Items Page (`CategoryItemsBottomSheet`):**
   - Pushed as a root-navigator full-screen modal (`MaterialPageRoute(fullscreenDialog: true)`) with a `Scaffold` + fixed `AppBar` (left `×` close button, category `AppVisualAvatar`, category title, and live item count), fixed `AppSearchBar`, and bottom-right `Add Item` Extended FAB opening `CatalogItemFormBottomSheet.showAdd(context, initialCategory: category)`.
   - Reuses the rounded-card item styling of `CategoryPickerBottomSheet`, live-synced with `CatalogBloc` (`MultiBlocProvider` passing `CatalogBloc` + `CategoryBloc`), with full item actions (tap/button Quick Add via `QuickAddToListBottomSheet`, `•••` Edit/Delete).
   - Smart search pre-fill: pre-fills the search bar with `CatalogPage`'s active query only when `CatalogSearchUtils.hasDirectItemMatchInCategory` is true (never when the query only matched the category name itself).
3. **Persisted Category Grid / List View Toggle:**
   - AppBar `IconButton` shown on `CatalogPage` when the `Categories` tab is active (and always on standalone `CategoryPage`).
   - Defaults to `CategoryViewMode.grid` and persists across sessions via `SharedPreferences` (`CategoryViewModePrefs`).
   - `CategoriesTabView` supports both `SliverGrid` (2-column cards) and `SliverList.separated` (compact horizontal cards) inside `CustomScrollView`, keeping Edit/Delete in the `•••` menu while tapping the card triggers `onCategoryTap`.
4. **Modern Reusable Shopping List Picker (`ShoppingListPickerField` + `ShoppingListPickerBottomSheet`):**
   - Modeled on `CategoryPickerField` & `CategoryPickerBottomSheet`, backed by `FormField<PurchaseList>` so form validation works natively.
   - Displays Active/Purchased status pills, item count badges, optional amber `"Already in list"` pill (when adding a catalog item already in that list), search bar, and inline `"+ Create New List"` creation flow (plus one-tap quick create when search yields no matches).
   - Shared across both `QuickAddToListBottomSheet` and `ScheduleFormBottomSheet`.

## Architecture & Guardrails

- **Database Impact:** None (`AppDatabase` stays at v4; zero Floor migrations).
- **Material Imports:** Strictly `package:material_ui/material_ui.dart` (keep `LegacyMaterialSurface` around `TableCalendar`).
- **`NestedScrollView` Scroll Sync:** `floatHeaderSlivers: true` with no custom `ScrollController` on inner tab scroll views so they share `PrimaryScrollController` cleanly.
- **Test Isolation:** `CategoryViewModePrefs` and `ShoppingListPicker` callers guard `sl.isRegistered<...>()` before resolving optional dependencies (`SharedPreferences`, `AddPurchaseListUsecase`).

## Acceptance Criteria

1. `CatalogPage`, `SchedulePage`, and `ReportsPage` wrap their scroll views in `SafeArea(bottom: false)` with floating + snap `SliverAppBar(primary: false)` headers (`CatalogPage` & `SchedulePage` pin their `TabBar`s; `ReportsPage` pins its `< Date Range >` navigator).
2. Tapping a category in `CategoriesTabView` opens `CategoryItemsBottomSheet` as a full-screen modal (`fullscreenDialog: true`) with a left `×` close button, fixed search bar with smart search pre-fill, Quick Add, Edit/Delete, and bottom-right `Add Item` Extended FAB pre-assigned to that category.
3. `CatalogPage` (on Categories tab only) and `CategoryPage` show a Grid/List toggle `IconButton` that switches `CategoriesTabView` between Grid and List and persists via `SharedPreferences`.
4. `QuickAddToListBottomSheet` and `ScheduleFormBottomSheet` use `ShoppingListPickerField` + `ShoppingListPickerBottomSheet` with search, Active/Purchased & item count pills, `"Already in list"` badges, and `"+ Create New List"`.
5. `dart format --output=none --set-exit-if-changed .`, `flutter analyze --no-fatal-infos --no-fatal-warnings`, `flutter test`, and `python3 scripts/validate_change_records.py` pass cleanly.
