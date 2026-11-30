# Sprint 3 Implementation Plan — UI Overhaul, Catalog+Category Merge & Core Polish (`v1.2.0`)

## Goal & Confirmed Decisions

Deliver all **10 Sprint 3 issues** (`#31`, `#32`, `#17`, `#15`, `#24`, `#27`, `#18`, `#25`, `#16`, `#26`) on branch `sprint_3` created from `sprint_2`, bumping the app version to `1.2.0+3`.

| Area | Locked-in Decision |
|---|---|
| **Scope & Branching** | All 10 issues (P0 + P1 + P2) in ordered phases on `sprint_3` branched off `sprint_2` HEAD, ending with `1.2.0+3`. |
| **Visual System (`#31`, `#32`)** | ProKit Fresh Emerald (`#00C97B` light / `#34D399` dark), bundled `Poppins` typography, clean surface-colored `AppBar` with bold title, `16px` bordered cards, Light & Dark parity. No `nb_utils`, MobX, or GetX imports. |
| **Database Schema (`#26`)** | Clean Floor `Migration(2, 3)` adding `recurrence_rule` to `purchase_schedules` (`AppDatabase` v3; roadmap updated so Recipes moves to DB v4). |
| **Seed Data (`#27`)** | Idempotent first-launch seed of 42 Bangladesh + universal grocery essentials across 10 icon-backed categories. |
| **Catalog Thumbnails & Quick-Add (`#18`)** | URL/local-file `image_uri` preview with graceful category-icon fallback; Quick-Add opens a 1-tap sheet pre-selecting the most recent active list. |
| **Cascade Delete (`#15`)** | Deleting a purchase list cascade-deletes its items, item price history, and linked schedules + cancels their local notifications; delete dialog warns when schedules are attached. |
| **Price History (`#25`)** | Record snapshot to `price_history` (+ item audit in `purchase_price_history`) whenever a catalog-linked item is saved/updated with `unitPrice > 0`, deduplicating identical price on the same calendar day. |
| **Recurring Trip Completion (`#26`)** | Completing a recurring trip auto-creates the next occurrence (`+7d` / `+14d` / `+1mo`) linked to a freshly cloned `PurchaseList` (items reset to unpurchased) + schedules its reminder. |

## Execution Phases

1. **Phase 0 — Git Branch, Dependencies & DB v3 Foundation**:
   - Branch `sprint_3` from `sprint_2`, add `table_calendar: ^3.2.0`, create `ScheduleRecurrence`, add `recurrence_rule` to `PurchaseSchedule` / `PurchaseScheduleModel`, create `migration2to3` and `PriceHistoryDao`, update DAOs (`PurchaseDao`, `CatalogItemDao`, `CategoryDao`, `ScheduleDao`), bump `AppDatabase` to v3, and regenerate Floor code.
2. **Phase 1 — Hybrid Material 3 Design System & Shared UI Kit (`#31`)**:
   - Create `AppSemanticColors` `ThemeExtension`, overhaul `AppTheme` (Fresh Emerald + Poppins + Light/Dark parity), build `AppSearchBar`, `AppKpiCard`, `AppSectionHeader`, `AppEmptyState`, `AppFilterChipBar`, and modernize `AppBottomSheet`.
3. **Phase 2 — Navigation Consolidation & Catalog+Category Merge (`#17`, `#18`, `#27`)**:
   - Remove standalone Category shell branch in `AppRouter`, upgrade `Dashboard` to 4-tab Material 3 `NavigationBar` (`Lists`, `Catalog`, `Schedule`, `Reports`), implement all Catalog/Category stubs, add `CatalogSeedService`, delete unused `add_catalog_item_bottom_sheet.dart`, and build `CatalogItemCard`, `QuickAddToListBottomSheet`, and `CategoriesTabView`.
4. **Phase 3 — Purchase List Cascade Delete, Stubs & Modernization (`#15`, `#32`)**:
   - Fix `PurchaseListModel.fromEntity` currency persistence, eliminate all `purchase_list` stubs, wire cascade delete + linked schedule warning + notification cancellation, fix BLoC EventBus/`fold` async bugs, and modernize `PurchaseListPage`, `PurchaseListCard`, `PurchaseListEditorPage` (category grouping, swipes, inline steppers), and `AddItemBottomSheet`.
5. **Phase 4 — Reactive Settings Completion (`#24`)**:
   - Add `cancelAllReminders()` in `NotificationService`, expose `themeModeNotifier` & `currencyNotifier` in `UserSettingsService`, bind `MaterialApp.router`, complete `SettingsBloc`, and restyle `SettingsPage` with live Theme picker, Notifications toggle, and searchable Currency Picker featuring `৳` (BDT).
6. **Phase 5 — Price Trends, Reports & Schedule Polish (`#25`, `#26`, `#32`)**:
   - Add automatic price snapshot recording with same-day deduplication, `PriceTrendReport` & `PriceTrendChartCard` (`fl_chart` `LineChart`) in `ReportsPage`, collapsible `TableCalendar` in `SchedulePage`, countdown & recurrence chips in `ScheduleCard`/`ScheduleFormBottomSheet`/`ScheduleDetailPage`, and recurring trip auto-cloning on completion.
7. **Phase 6 — Unit & BLoC Tests, Docs & Release Prep (`#16`)**:
   - Register all new dependencies in `service_locator.dart`, write `mocktail` + `bloc_test` suites across all core modules, bump `pubspec.yaml` to `1.2.0+3`, and update `CHANGELOG.md`, `ROADMAP.md`, `SPRINT_3_PLAN.md`, and `FEATURES.md`.
