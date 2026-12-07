# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- **Collapsible AppBars, Category Items Sheet, View Toggle & Modern Shopping List Picker**:
  - Upgraded `CatalogPage`, `SchedulePage`, and `ReportsPage` with `SafeArea(bottom: false)` and floating + snap `SliverAppBar(primary: false)` scroll headers (`PinnedTabBarHeaderDelegate` pinning `TabBar`s on `CatalogPage` and `SchedulePage` while search and `TableCalendar` collapse smoothly, and `_PinnedDateRangeHeaderDelegate` pinning the `< Date Range >` navigator below the status bar on `ReportsPage`)
  - Added full-screen modal `CategoryItemsBottomSheet` (`MaterialPageRoute(fullscreenDialog: true)` over the root navigator with `Scaffold`, `AppBar` with left `×` close button, category avatar/title/live count, fixed `AppSearchBar`, rounded-tile items synced with `CatalogBloc`, Quick Add, Edit/Delete actions, and bottom-right `Add Item` Extended FAB pre-selected to the category), smart search pre-fill via `CatalogSearchUtils.hasDirectItemMatchInCategory`, optional header slots on `AppBottomSheet`, and `initialCategory` support on `CatalogItemFormBottomSheet`
  - Added persisted Grid/List view toggle (`CategoryViewModePrefs` via `SharedPreferences`) in `CatalogPage` (visible when `Categories` tab is active) and `CategoryPage`, with `CategoriesTabView` supporting both `SliverGrid` and `SliverList.separated` inside `CustomScrollView`
  - Added modern reusable `ShoppingListPickerField` and searchable `ShoppingListPickerBottomSheet` (Active/Purchased pills, item count badges, `"Already in list"` indicator, and inline `"+ Create New List"` flow) replacing `DropdownButtonFormField` in `QuickAddToListBottomSheet` and `ScheduleFormBottomSheet`

- **Catalog Interactive `TabBarView`, Cross-Tab Smart Search, Rich Product Visuals & Modern Category Picker**:
  - Upgraded `CatalogPage` with a shared top `AppSearchBar`, live match counts on Material 3 `TabBar` (`Items (N)` | `Categories (M)`), and a swipeable `TabBarView` synced with the FAB
  - Upgraded `CatalogSearchUtils.filterCatalogItems` & `resolveSmartSearch` with defensive deduplication and tiered word-prefix search (prioritizing item name/unit matches before category-name and substring fallbacks so queries like `"oil"` return only actual oils without mid-word noise), highlighting and promoting the top suggested category chips beside the active selection without overriding it, and surfacing item-matched categories with match-count pills on `CategoriesTabView`
  - Updated `AppFilterChipBar` to preserve horizontal scroll position during normal non-search chip selection so far-right chips remain visible in the viewport
  - Added `ProductVisualUtils`, animated `AppVisualAvatar`, and custom searchable `ProductVisualPickerBottomSheet` (categorized colorful grocery/household product emojis, curated grocery & Line Awesome vector icons, optional Image URL tab, and name-based auto-suggestions) for both `CatalogItemFormBottomSheet` and `CategoryFormBottomSheet`, plus one-time non-destructive `CatalogSeedService.backfillStarterItemVisualsIfNeeded` for existing seeded items
  - Added `CategoryPickerField` and searchable modal `CategoryPickerBottomSheet` with color-tinted visual badges and active checkmarks, replacing the plain `DropdownButtonFormField<Category>` in `CatalogItemFormBottomSheet`
  - Added centralized 4px-baseline spacing tokens (`AppSpacing`, `AppGap`, `AppEdgeInsets`) in `lib/config/theme/app_spacing.dart` and rolled them out across `AppTheme` and all feature UI files

### Changed

- **App-Wide Material 3 Color System & UX Overhaul** (`#54`):
  - Replaced the green-heavy palette (`#00C97B` / `#0F766E` / `#00A866`) with WCAG 2.1 AA-verified (`>=4.5:1`) Material 3 60-30-10 tokens in `AppTheme` and `AppSemanticColors`: Refined Emerald Primary (`#047857` light / `#34D399` dark), Slate-Ocean Secondary (`#0369A1` / `#38BDF8`), Warm Amber Tertiary (`#B45309` / `#FBBF24`), and expanded semantic `info`, `on*Container`, and `snackBar*Accent` tokens plus complete M3 component themes
  - Added centralized brightness-aware `AppColorPalette` (`lib/config/theme/app_color_palette.dart`) so category accents match across `CategoriesTabView`, `CatalogItemCard`, `PurchaseListEditorPage` section headers, and `CategoryBreakdownChart`
  - Overhauled `PurchaseListCard` and `PurchaseListEditorPage` UX: warm amber-orange (`semantic.warning` / `semantic.onWarning`) `"Mark Unpurchased"` swipe action vs. emerald `"Mark Purchased"`, neutral `onSurface` healthy spent/item prices, distinct Budget Used (`info` -> `warning` -> `overBudget`) vs. Items Bought (`primary` -> `success`) progress bars, and `To Buy` (`infoContainer`) / `In Progress` (`warningContainer`) / `Purchased` (`successContainer`) status pills
  - Migrated `AppToast` to floating Material 3 `inverseSurface` snackbars with semantic accent icons/actions (preventing green-on-green FAB clashes), and eliminated all remaining hardcoded `Colors.*` and hex literals across `lib/features/` and `lib/core/`

### Added

- **PurchaseList Detail UI Alignment & Hero Navigation**:
  - Unified `PurchaseListEditorPage` summary header with `PurchaseListCard` (`showOverflowMenu: false`, `enableHero: true`), replacing the bespoke `_SummaryHeaderCard` so list cards and detail summaries share identical layout, progress bars, status badges, and notes
  - Added whole-card `Hero` navigation (`purchase_list_card_<id>`) between `PurchaseListPage` and `PurchaseListEditorPage` with `GoRouter` `extra` support for frame-1 summary rendering while items load
  - Added `Edit List` and `Delete List` actions to `PurchaseListEditorPage`'s AppBar menu backed by `UpdatePurchaseListMetadataEvent`, `DeletePurchaseListFromEditorEvent`, and `AppEventBus` synchronization

- **One-Tap Unit Conversion in Quantity Update & Quick-Add Sheets** (`#53`):
  - Added pure domain `UnitConversionUtils` (`lib/features/shared/domain/utils/unit_conversion_utils.dart`) supporting Weight (`kg`, `g`, `lb`, `oz`), Volume (`L`, `ml`), and Count (`dozen`, `pcs`) conversions with case-insensitive alias canonicalization
  - Added `UnitSelectorChips` (`lib/features/shared/presentation/widgets/unit_selector_chips.dart`) and `PriceCalculatorController.convertUnit` in `QuantityUpdateBottomSheet` and `QuickAddToListBottomSheet`: tapping a compatible unit auto-converts quantity and unit price while preserving line totals (with zero round-trip drift) and hides chips for non-convertible/unitless items
  - Added nullable `unit` on `PurchaseItem` / `PurchaseItemModel` via `AppDatabase` migration v3 → v4 (`migration3to4`), preserved `unit` across undo and recurring trip cloning, normalized catalog `PriceHistory` snapshots back to `CatalogItem.defaultUnit`, and made Quick-Add duplicate merging unit-aware
  - Upgraded `QuantityStepUtils` (`minQuantity = 0.001`, `maxQuantity = 999999.0`, `100` stepping / `50` floor for `g`/`ml`) and `PriceInputUtils` (6-decimal sub-cent precision and `formatUnitPrice`)

- **Single-Input Unit/Total Price Calculator & Discount Support** (`#52`):
  - Replaced `TotalPriceHintBanner` with shared `PriceCalculatorSection` and `PriceCalculatorController` (`lib/features/shared/presentation/widgets/price_calculator_section.dart`) featuring a `[ Unit Price | Total Price ]` segmented toggle above one full-width price field, collapsible `+ Add Discount` (`৳` flat or `%`), and a clean read-only auto-calculated summary card in both `QuantityUpdateBottomSheet` and `QuickAddToListBottomSheet`
  - Made quantity directly editable (supporting decimals and slash fractions) in `QuickAddToListBottomSheet`

### Fixed

- **Quick Add Sheet Clipping & Edit Catalog Form Spacing**:
  - Added `AppEdgeInsets.sheetScrollTop` inside `QuickAddToListBottomSheet` and `QuantityUpdateBottomSheet` so the `"Target Shopping List"` floating label is never clipped against `AppBottomSheet`'s `ClipRect`
  - Eliminated the stacked `32px` vertical margin above the category selector in `CatalogItemFormBottomSheet` by grouping label and selector inside `CategoryPickerField` with `AppGap.hSm`

- **Fractional Quantity/Price Precision & Single-Surface Shopping List Card** (`#52`):
  - Fixed `QuantityStepUtils` (`minQuantity = 0.01`, `stepperMinForUnit`, smart stepping, `tryParseQuantity` for decimals & slash/mixed fractions like `1/2` / `1 1/2`, 3-decimal `formatQuantity`, and `QuantityInputFormatter`) and `PriceInputUtils` (`tryParsePrice`, `calculateBreakdown`, 2-decimal rounded `totalPriceFromUnit`, `formatDisplayInput`, `PriceInputFormatter`) so fractional inputs calculate accurately and repeating decimals (`100 ÷ 3`) no longer drift on reopen
  - Redesigned `PurchaseListCard` into a clean single-surface Material 3 outlined card without nested `_MetricTile` sub-cards, giving Budget/Spend full width (eliminating currency truncation) paired with an inline Items progress footer (and balanced full-width Items progress on unbudgeted lists)

- **UX Phase 2 — Redesigned Shopping List Cards, Total Price Input & Search-Highlighted Category Chips**:
  - Added reusable `AppProgressBar` (`AppProgressBar.compact`) widget (`lib/features/shared/presentation/widgets/app_progress_bar.dart`) with Fresh Emerald theme tokens, pill geometry, smooth fill animation, and accessibility `Semantics`, and adopted it across `PurchaseListCard`, `PurchaseListEditorPage`, `ScheduleCard`, `ScheduleDetailPage`, and `SpendingSummaryCards`
  - Redesigned `PurchaseListCard` with a modern 2-column metric tile layout featuring shorter-width `AppProgressBar` indicators for **Items Bought** and **Budget / Spend**
  - Added Total Price → Unit Price smart inline hint (`TotalPriceHintBanner` + `PriceInputUtils`) to `QuantityUpdateBottomSheet` and `QuickAddToListBottomSheet`: entering a price when `quantity != 1` reveals a 1-tap hint to treat it as Total Price and dynamically divide by quantity

### Fixed

- **List Detail Initial Loader, Quantity/Price Alignment & Search-Highlighted Category Chips**:
  - Fixed `PurchaseListEditorPage` briefly flashing an error screen before `LoadInitialDataEvent` emits `PurchaseListEditorLoadingState` by treating `PurchaseListEditorInitialState` as loading
  - Aligned quantity steppers and price inputs in `QuantityUpdateBottomSheet` and `QuickAddToListBottomSheet`, made `QuickAddToListBottomSheet` footer actions wrap cleanly on narrow viewports, and updated `_PurchaseChecklistTile` to display line totals alongside unit rates
  - Enhanced `AppFilterChipBar` (`CatalogSearchUtils.findMatchingCategoryIds`) in `AddItemBottomSheet` and `CatalogPage` to highlight search-matched category chips with an accent border positioned immediately to the right of the active selection without auto-switching the selected category

- **Flutter 3.50 `material_ui` Legacy Package Bridge (`TableCalendar` Crash & `flutter_iconpicker`)**:
  - Wrapped `MaterialApp.router` children in `MaterialUiCompatibilityBridge` inside `lib/main.dart` so unmigrated third-party UI packages (`table_calendar`, `flutter_iconpicker`) resolve Light/Dark legacy `ThemeData` and `MaterialLocalizations`
  - Added isolated `LegacyMaterialSurface` (`lib/features/shared/presentation/widgets/legacy_material_surface.dart`) and wrapped `TableCalendar<PurchaseSchedule>` inside `SchedulePage` (`Card` with `Clip.antiAlias`), fixing the `No Material widget found.` crash on `/schedule-list`
  - Added regression widget tests for `SchedulePage` (`TableCalendar` light/dark rendering, `Week`/`Month` toggle, chevron taps) and `CategoryFormBottomSheet` (`flutter_iconpicker` light/dark dialog opening)

- **UX Phase 1 — High-Impact UX Bugfixes & Item Editing Ergonomics** (`#47`):
  - Overhauled `QuantityUpdateBottomSheet` with dynamic list currency and catalog unit labels, smart unit stepping (`0.5` for weight/volume/dozen units, `1.0` default), editable decimal quantity (`>= 0.25`), clearable unit price and optional item note (`PurchaseItem.copyWith` `clearUnitPrice`/`clearNote`), and theme/semantic colors
  - Upgraded `PurchaseListEditorPage` and `PurchaseListEditorBloc` to allow tapping purchased items for price/quantity/note edits, expand the checkbox tap target to `48×48` with accessibility `Semantics` and haptic feedback, render item notes inline, add a full-load `Retry` button, and keep loaded state intact with toast feedback on inline CRUD errors
  - Fixed `PurchaseListFormBottomSheet` to preserve existing list currency on edit and use a decimal keyboard for Budget
  - Fixed `CatalogItemFormBottomSheet` to read `state.allCategories` (unaffected by category search), trim name validation, and show save feedback toast
  - Upgraded `QuickAddToListBottomSheet` to detect and merge duplicate catalog items in the target list, support smart quantity stepping, provide an inline `Create List & Add` flow when no lists exist, and add a `View List` toast action
  - Updated `ScheduleDetailPage` to use `UserSettingsService` default currency fallback and `SpendingSummaryCards` to render range-aware week/month subtitles

- **Bottom-Sheet Form Clipping, List Detail Status Actions & Purchased-Only Budget** (`#46`):
  - Added top viewport clearance inside `AppBottomSheet.form` so floating labels on the first `OutlineInputBorder` field (e.g., `List Name`) are no longer clipped
  - Added live status badge (`To Buy` / `In Progress` / `Purchased`) and AppBar `Mark Purchased` / `Move to To Buy` menu action to `PurchaseListEditorPage`, synced with `PurchaseListPage` via `AppEventBus`
  - Updated `PurchaseListEditorPage` and `PurchaseListCard` so `Spent`, budget progress, and over/left amounts count only purchased items (`isPurchased == true`), displaying `Est.` separately when unpurchased items have a unit price

### Changed

- **Flutter 3.50 / Dart 3.14 Upgrade & Material Decoupling** (`#45`):
  - Updated SDK constraints to `sdk: ^3.14.0` and `flutter: '>=3.50.0'`, migrated all 48 `package:flutter/material.dart` imports in `lib/` and `test/` to standalone `package:material_ui/material_ui.dart`, added direct `sqflite: ^2.4.6` constraint, and removed unused `cupertino_icons`
  - Applied minor/patch dependency updates (`dio ^5.11.1`, `flutter_bloc ^9.1.2`, `flutter_svg ^2.5.1`, `get_it ^8.3.0`, `intl ^0.20.3`, `shared_preferences ^2.5.6`, `table_calendar ^3.3.0`, `uuid ^4.6.0`, `bloc_test ^10.0.1`, `mocktail ^1.0.5`) and added `DioExceptionType.transformTimeout` handling in `ApiClient`
  - Fixed Flutter 3.32/3.33+ widget deprecations: migrated settings currency picker to `RadioGroup` + `RadioListTile`, updated `DropdownButtonFormField` sites from `value` to `initialValue` (preserving state-driven rebuilds with `ValueKey` in `PriceTrendChartCard`), and cleaned up minor analyzer notices
  - Aligned Android config with Flutter 3.50 template (removed redundant `kotlin-android` plugin, synced `gradle.properties` template comments, set `android:label="Grocery Planner"`, and kept explicit `compileSdk = 37` required by `flutter_local_notifications` / `androidx.core:core:1.19.0`)
  - Migrated iOS to Flutter 3.50 `UIScene` (`SceneDelegate.swift`, `FlutterImplicitEngineDelegate` in `AppDelegate.swift`, `IPHONEOS_DEPLOYMENT_TARGET = 15.0`) and SwiftPM-only plugin management, removing CocoaPods (`Podfile`, `Podfile.lock`, `Pods/`, and Xcode Pod phases)
  - Pinned CI and release workflows to `flutter-version: 3.50.0`

## [1.2.0] - 2026-11-30

### Added

- **Hybrid Material 3 Design System & Shared UI Kit** (`#31`, `#32`):
  - Fresh Emerald palette (`#00C97B` light / `#34D399` dark), bundled `Poppins` typography, `AppSemanticColors` `ThemeExtension`, clean surface AppBars, `16px` bordered cards, and full Light/Dark parity
  - Shared UI widgets: `AppSearchBar`, `AppKpiCard`, `AppSectionHeader`, `AppEmptyState`, and `AppFilterChipBar`
- **Unified Catalog & Category Screen + Seeding** (`#17`, `#18`, `#27`):
  - Merged `Category` management inside `CatalogPage` via a segmented (`Items | Categories`) switcher, live search, horizontal category filter chips, 2-column category grid, and item count badges
  - Added `CatalogSeedService` to idempotently seed 10 categories and 42 Bangladesh + universal grocery essentials on first launch
  - Added `CatalogItemCard` with URL/local `image_uri` thumbnail previews (with category-icon fallback), unit chips, and 1-tap `QuickAddToListBottomSheet`
- **Price Fluctuation Tracking & Trend Charts** (`#25`):
  - Added `PriceHistoryDao` and automatic `price_history` + `purchase_price_history` snapshot recording with same-day same-price deduplication
  - Added `PriceTrendChartCard` (`fl_chart` `LineChart`) with catalog item selector and Min/Max/Avg/Change stats in `ReportsPage`
- **Calendar Grid & Recurring Trips** (`#26`):
  - Added collapsible `table_calendar` week/month view with date markers and day filtering in `SchedulePage`
  - Added `ScheduleRecurrence` (`One-time`, `Weekly`, `Bi-weekly`, `Monthly`), countdown badges on `ScheduleCard`, and automatic list cloning + next-trip scheduling upon completion
- **Unit & BLoC Test Suite** (`#16`):
  - Added comprehensive `mocktail` and `bloc_test` suites covering `purchase_list`, `catalog`, `category`, `settings`, `reports` price trends, and `schedule` recurrence

### Changed

- Consolidated bottom navigation in `Dashboard` from 5 `BottomNavigationBar` tabs to 4 Material 3 `NavigationBar` tabs (`Lists`, `Catalog`, `Schedule`, `Reports`)
- Upgraded `AppDatabase` from version 2 to version 3 via `Migration(2, 3)` adding `recurrence_rule` to `purchase_schedules` and `idx_price_history_catalog_id` index
- Eliminated all 18 remaining `UnimplementedError` stubs across `purchase_list`, `catalog`, and `category` data sources/repositories and wired cascade list deletion with linked-schedule warning & notification cancellation (`#15`)
- Modernized `PurchaseListPage`, `PurchaseListCard`, and `PurchaseListEditorPage` with category-grouped checklists, swipe-to-purchase/delete with Undo, and inline `- / +` quantity steppers
- Completed `SettingsPage` and `SettingsBloc` (`#24`): live `ThemeMode` switching (`System`, `Light`, `Dark`), working Shopping Reminders toggle canceling/rescheduling notifications, and searchable currency picker featuring `৳` (Bangladeshi Taka — BDT)

### Removed

- Obsolete `lib/features/catalog/presentation/widgets/add_catalog_item_bottom_sheet.dart` and standalone Category bottom navigation branch

## [1.1.0] - 2026-11-29

### Added

- **Shopping Schedule Feature** (`lib/features/schedule/`):
  - Full schedule CRUD linked to existing purchase lists (`SchedulePage` with `Upcoming` / `Completed` tabs, `ScheduleDetailPage`, `ScheduleCard`, and unified `ScheduleFormBottomSheet`)
  - Store address, planning notes, completion toggling, and quick navigation to the linked purchase list editor
  - Local shopping reminder notifications via `LocalNotificationService` (`flutter_local_notifications` + `timezone`) with lead-time presets (30 min, 1 hr, 1 day, or custom time) respecting user notification settings
  - Device calendar export via `DeviceCalendarExportService` (`add_2_calendar`)
  - 32 unit and BLoC tests covering repository notification coordination and `ScheduleBloc` state transitions
- **Reports & Analytics Feature** (`lib/features/reports/`):
  - `ReportsPage` with `Weekly` / `Monthly` period toggle and previous/next period navigation
  - Summary KPI cards (Total Spent, Budget Utilization %, Purchased Items, Completed Lists) formatted using `UserSettingsService.defaultCurrency`
  - Interactive `fl_chart` `BarChart` for weekly (daily Mon–Sun) and monthly (W1–W5) spending trends
  - Interactive `fl_chart` donut `PieChart` with touch highlight and sorted legend for category spending breakdown (with `Uncategorized` fallback)
  - Real-time auto-refresh via `AppEventBus` when purchase lists or items change
  - 13 unit and BLoC tests covering analytics aggregation, date boundary clamping, and `ReportsBloc` behavior
- **Shared Navigation Component**:
  - Reusable `SettingsActionButton` widget for AppBar navigation to `/settings`

### Changed

- Replaced the `Settings` bottom navigation tab in `Dashboard` with **Reports** (`Grocery List`, `Catalog`, `Category`, `Schedule`, `Reports`)
- Moved `SettingsPage` to a top-level root route (`/settings` on `_rootNavigatorKey`) accessible via AppBar settings icon across all tabs
- Upgraded `AppDatabase` from version 1 to version 2 with safe SQLite `Migration(1, 2)` updating `purchase_schedules` (`notify_at` nullable, added `store_address`, `note`, `is_completed`)
- Migrated Floor ORM dependencies to `floor_community` and `floor_generator_community` for Flutter 3.50 / Dart 3.14 compatibility
- Replaced stale Flutter counter smoke test in `test/widget_test.dart` with an `AppTheme` smoke test

### Removed

- Obsolete placeholder pages `lib/features/dashboard/presentation/pages/schedule_page.dart` and `lib/features/dashboard/presentation/pages/reports_page.dart`

### Technical

- Added `ScheduleDao` and batch `PurchaseDao.getAllItems()` query and regenerated `lib/core/db/app_database.g.dart`
- Added injectable `NotificationService` and `CalendarExportService` abstractions in `lib/core/services/` and initialized notifications in `initAppServices()`
- Registered Schedule and Reports data sources, repositories, consolidated use cases, services, and factory BLoCs in `lib/core/di/service_locator.dart`
- Configured Android core library desugaring (`desugar_jdk_libs:2.1.4`), notification permissions/receivers, calendar `<queries>` intent, and iOS `NSCalendarsUsageDescription`
- Added dependencies: `fl_chart`, `flutter_local_notifications`, `timezone`, `add_2_calendar`, `mocktail`
- Added GitHub Actions CI (`.github/workflows/ci.yml`) for analyzer, unit/BLoC test coverage, Android test APK, and iOS no-codesign builds
- Added GitHub Actions Release CD (`.github/workflows/release.yml`) for tag-triggered APK/AAB builds with `key.properties` signing support and automated GitHub Releases from `CHANGELOG.md`

## [1.0.0] - 2025-10-22

### Added

- **Purchase List Management**: Create and update purchase lists with budget and currency, add single or bulk catalog items, update quantities and unit prices, mark items as purchased, auto-update list completion status, and track spending with a color-coded budget progress bar
- **Catalog Management**: Full CRUD for master catalog items with category linkage, default units, and shared delete confirmation dialog
- **Category Management**: Full CRUD with custom icons serialized via `CategoryIconUtils` and resolved from tree-shake-safe generated icon packs
- **Settings System**: Persistent user preferences via `SharedPreferences`, `SettingsBloc`, and cross-app `UserSettingsService`
- **Documentation**: `ARCHITECTURE.md`, `DEVELOPMENT.md`, `FEATURES.md`, `CONTRIBUTING.md`, `PRODUCT_REQUIREMENTS.md`, `SOFTWARE_REQUIREMENTS_SPECIFICATION.md`, and `FLUTTER_ARCHITECTURE_GUIDE.md`

### Changed

- Refactored routing to `GoRouter` `StatefulShellRoute.indexedStack` with `Dashboard` shell
- Normalized `PurchaseItem` schema by replacing embedded `CatalogItem` with `catalogId` foreign key and removing redundant `totalPrice` field (3NF)
- Adopted flicker-free direct BLoC state updates and unified Add/Edit form bottom sheets

### Technical

- Implemented `AppEventBus` singleton for reactive cross-BLoC synchronization
- Extracted service bootstrap into `lib/core/services/app_service.dart`
- Set up GetIt dependency injection (`lib/core/di/service_locator.dart`) and Floor SQLite local database (`grocery_app.db`)
