# Sprint 3 Execution Plan — UI Overhaul, Catalog+Category Merge & Core Polish (`v1.2.0`)

- **GitHub Milestone**: [Sprint 3: UI Overhaul, Catalog+Category Merge & Core Polish (v1.2.0)](https://github.com/KayesAshfaQ/grocery_planner_app/milestone/2)
- **Kanban Board**: [Grocery Planner project (Project #5)](https://github.com/users/KayesAshfaQ/projects/5)
- **Target Version**: `v1.2.0` (following `v1.1.0` Sprint 2 release)
- **Design References**: ProKit (`/Users/kays/dev/flutter/prokit-flutter`) + Tocly (`/Users/kays/Desktop/Tocly Flutter/Tocly`) — adapted natively to Material 3 + BLoC without importing `nb_utils`, MobX, or GetX.

---

## Sprint 3 Issue Breakdown

| Issue | Priority | Size | Title |
|---|---|---|---|
| [#31](https://github.com/KayesAshfaQ/grocery_planner_app/issues/31) | P0 | L | Hybrid Material 3 Design System & Shared UI Kit (ProKit + Tocly Tokens, Poppins, Light/Dark Parity) |
| [#32](https://github.com/KayesAshfaQ/grocery_planner_app/issues/32) | P0 | L | Modernize Purchase List, Editor, Schedule & Reports Screens with Material 3 NavigationBar & ProKit/Tocly Patterns |
| [#17](https://github.com/KayesAshfaQ/grocery_planner_app/issues/17) | P0 | L | Merge Category inside Catalog (Segmented Tabs + Filter Chips) & Remove Separate Category Bottom Nav Tab |
| [#15](https://github.com/KayesAshfaQ/grocery_planner_app/issues/15) | P0 | M | Implement Purchase List delete/cascade & eliminate remaining `purchase_list` stubs |
| [#24](https://github.com/KayesAshfaQ/grocery_planner_app/issues/24) | P0 | M | Implement Theme Mode Switching, Notification Toggle Persistence & BDT Currency |
| [#27](https://github.com/KayesAshfaQ/grocery_planner_app/issues/27) | P0 | M | Pre-populate Default Catalog, Implement Catalog Search/Filter & Remove Duplicate Sheet |
| [#18](https://github.com/KayesAshfaQ/grocery_planner_app/issues/18) | P1 | S | Icon support, unit chips, thumbnails & quick-add on catalog items |
| [#25](https://github.com/KayesAshfaQ/grocery_planner_app/issues/25) | P1 | L | Price Fluctuation Line Chart & Automatic Price History Tracking |
| [#16](https://github.com/KayesAshfaQ/grocery_planner_app/issues/16) | P1 | L | Unit & BLoC testing for Sprint 1 & Sprint 3 core modules |
| [#26](https://github.com/KayesAshfaQ/grocery_planner_app/issues/26) | P2 | M | Calendar Grid View (`table_calendar`) & Recurring Schedules |

---

## Ordered Execution Phases

### Phase 1: Hybrid Material 3 Design System & Shared UI Kit (`#31`)
- **Theme Tokens** (`lib/config/theme/app_theme.dart`):
  - Configure `fontFamily: 'Poppins'` and complete Light + Dark `TextTheme` & `ColorScheme`.
  - Add a custom `ThemeExtension` (`AppSemanticColors`) for `success`, `warning`, `overBudget`, `mutedSurface`, and `cardBorder`.
  - Standardize `CardThemeData` (`borderRadius: 16`, subtle border/elevation), pill `InputDecorationTheme`, and bottom-sheet `BottomSheetThemeData` with drag handles.
- **Shared Widgets** (`lib/features/shared/presentation/widgets/`):
  - `app_search_bar.dart` (`AppSearchBar`)
  - `app_kpi_card.dart` (`AppKpiCard`)
  - `app_section_header.dart` (`AppSectionHeader`)
  - `app_empty_state.dart` (`AppEmptyState`)
  - `app_filter_chip_bar.dart` (`AppFilterChipBar`)

### Phase 2: Bottom Navigation Consolidation & Catalog+Category Merge (`#17`, `#18`, `#27`)
- **Navigation** (`lib/config/routes/app_router.dart`, `lib/features/dashboard/presentation/pages/dashboard.dart`):
  - Remove standalone `CategoryPage` branch from `StatefulShellRoute.indexedStack`.
  - Upgrade `BottomNavigationBar` to Material 3 `NavigationBar` with 4 tabs: `Lists`, `Catalog`, `Schedule`, `Reports` (slot #3 reserved for `Recipes` in Sprint 4).
- **Catalog + Category Unified Screen** (`lib/features/catalog/`, `lib/features/category/`):
  - Add segmented control (`Items | Categories`) at the top of `CatalogPage`.
  - On `Items`: wire `AppSearchBar` + horizontal `AppFilterChipBar` of categories + modernized catalog cards with category icon badges, unit chips, optional `image_uri` thumbnail, and quick-add-to-list action.
  - On `Categories`: embed modern 2-column category grid/list with color-tinted icon badges, item count badges, search, and Add/Edit/Delete CRUD.
  - Implement stubbed methods in `catalog_data_source.dart`, `catalog_repository_impl.dart`, `category_data_source.dart`, and `category_repository_impl.dart`.
  - Delete obsolete `lib/features/catalog/presentation/widgets/add_catalog_item_bottom_sheet.dart`.
  - Seed default categories & starter catalog items idempotently on first app launch (`lib/core/services/app_service.dart`).

### Phase 3: Purchase List Core Fixes & Modernization (`#15`, `#32`)
- **Data & Domain Fixes**:
  - Implement `deletePurchaseList` in `purchase_data_source.dart` and `purchase_repository_impl.dart` (cascade delete `purchase_items`, unlink/handle `purchase_schedules`, fire `AppEventBus` refresh).
  - Implement `getPurchaseListsByStatus`, `markItemAsPurchased`, and `getPurchaseItemsByCategory`.
- **UI Modernization** (`purchase_list_page.dart`, `purchase_list_editor_page.dart`, `purchase_list_card.dart`, `add_item_bottom_sheet.dart`):
  - Add delete list action with `DeleteConfirmationDialog`.
  - Restyle list cards with ProKit `mealime`/`grocery`-inspired budget progress indicators and Tocly status pills.
  - Add category-grouped checklist, swipe-to-purchase/delete, and inline `- / +` quantity steppers in `PurchaseListEditorPage`.

### Phase 4: Settings Completion (`#24`)
- Expose `ValueNotifier<ThemeMode>` from `UserSettingsService` (`lib/core/services/user_settings_service.dart`) and persist theme updates via `SettingsBloc`.
- Bind `GroceryPlannerApp` (`lib/main.dart`) to reactively rebuild `MaterialApp.router(themeMode: ...)`.
- Persist Notifications toggle and cancel/reschedule upcoming reminders via `NotificationService`.
- Expand currency selector with `৳` (BDT) and currency names; restyle `SettingsPage` with ProKit-inspired grouped rounded cards.

### Phase 5: Price Trends, Reports & Schedule Polish (`#25`, `#26`, `#32`)
- **Price History & Trends** (`#25`):
  - Create `PriceHistoryDao` for existing `price_history` and `purchase_price_history` tables and register in `AppDatabase`.
  - Record price snapshots whenever a purchase item's `unitPrice` is saved/updated.
  - Add catalog item selector + `fl_chart` `LineChart` + Min/Max/Avg/Delta cards to `ReportsPage`.
- **Reports & Schedule UI** (`#26`, `#32`):
  - Upgrade `SpendingSummaryCards` with Tocly-style 2×2 KPI cards (`AppKpiCard`) and trend/status badges.
  - Add Floor `Migration(2, 3)` (`AppDatabase` v3) adding `recurrence_rule` to `purchase_schedules` and an index on `price_history`.
  - Add collapsible `table_calendar` view, countdown badges, and recurring trip cadence (`One-time`, `Weekly`, `Bi-weekly`, `Monthly`) with automatic list cloning on completion to `SchedulePage`, `ScheduleCard`, `ScheduleDetailPage`, and `ScheduleFormBottomSheet`.

### Phase 6: Core Unit & BLoC Test Suite (`#16`)
- Add unit and BLoC tests under `test/features/`:
  - `purchase_list/` (cascade delete, status filters, budget totals, BLoC states)
  - `catalog/` (seeding, search, category filter, BLoC states)
  - `category/` (CRUD, lookup, search, BLoC states)
  - `settings/` (theme persistence, notifications toggle, currency update, BLoC states)
  - `reports/` (price history recording & price-trend aggregation)

---

## Verification & Definition of Done

1. Zero `UnimplementedError` remaining anywhere in `lib/`:
   ```bash
   grep -rn "UnimplementedError" lib/
   ```
2. Regenerate Floor/code-gen outputs if DAOs changed:
   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```
3. Static analysis passes cleanly:
   ```bash
   flutter analyze --no-fatal-infos --no-fatal-warnings
   ```
4. Full test suite & coverage pass:
   ```bash
   flutter test --coverage --reporter expanded
   ```
5. Manual Light & Dark mode visual check across all 4 bottom nav tabs (`Lists`, `Catalog [Items | Categories]`, `Schedule`, `Reports`) and `/settings`.
