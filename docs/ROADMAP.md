# Grocery Planner App — Product Roadmap (Sprints 1–6)

This document defines the detailed feature specifications, UI kit reference mappings, database migration path, and multi-sprint delivery plan for the **Grocery Planner App** (`KayesAshfaQ/grocery_planner_app`).

- **GitHub Kanban Board**: [Grocery Planner project (Project #5)](https://github.com/users/KayesAshfaQ/projects/5)
- **Sprint 3 Execution Guide**: [SPRINT_3_PLAN.md](SPRINT_3_PLAN.md)
- **Feature Status Matrix**: [FEATURES.md](FEATURES.md)
- **Product Requirements**: [PRODUCT_REQUIREMENTS.md](PRODUCT_REQUIREMENTS.md)

---

## UI Kit Reference Mapping & Clean Architecture Rules

We reference two local Flutter UI kits as visual & UX inspiration while strictly preserving our app's Clean Architecture (`BLoC` + `GetIt` + `GoRouter` + `Floor`):

- **ProKit Flutter** (`/Users/kays/dev/flutter/prokit-flutter`) — mobile consumer flows (`grocery`, `mealime`, `appetit`, `recipe`, `walletApp`)
- **Tocly Flutter** (`/Users/kays/Desktop/Tocly Flutter/Tocly`) — crisp KPI cards, badges, progress indicators, calendar, and analytics polish

> [!IMPORTANT]
> **Architecture Rule:** Never import `nb_utils`, `MobX`, or `GetX` from ProKit or Tocly. Extract only layout structures, spacing, visual hierarchy, color accents, and interaction patterns into native **Material 3** widgets backed by `AppTheme` and our BLoC architecture.

| App Area | ProKit Reference | Tocly Reference | Target Implementation |
|---|---|---|---|
| **Design System & Shared Kit** | `grocery` (`#00C97B` / `#E7FAEE`), `mealime` (`#83CB43`) | `cards_screen`, `badges_screen`, `progress_screen` | Hybrid Material 3 `AppTheme` + bundled `Poppins` + Light/Dark parity + shared `AppSearchBar`, `AppKpiCard`, `AppSectionHeader`, `AppEmptyState`, `AppFilterChipBar` |
| **Purchase Lists & Editor** | `mealime` (`MIAGroceryFragment`, `MIAAddGroceryScreen`), `grocery` (`GrocerySaveCart`, `GroceryOrderHistory`) | `progress_screen`, `badges_screen` | Budget progress header, status pills, category-grouped checklist, swipe-to-purchase/delete, inline `- / +` steppers |
| **Catalog + Category (Merged)** | `grocery` (`GroceryDashboard`, `GroceryCategoryList`, `GrocerySubCategoryList`, `GrocerySearch`, `GroceryProductDescription`) | `tabs_screen`, `list_group_screen` | Segmented top control (`Items \| Categories`) inside `CatalogPage`, horizontal category filter chips, category icon cards, live search, quick-add to list |
| **Shopping Schedule** | `mealime` (`MIASetReminderScreen`), `grocery` (`GroceryNotification`) | `calendar_screen`, `alerts_screen` | `table_calendar` week/month view, countdown badges (`In 2 days`), reminder status pills, recurring schedule cadence |
| **Reports & Analytics** | `walletApp` (`WAStatisticsScreen`, `WAStatisticsChartComponent`, `WACategoriesComponent`) | `dashboard_screen`, `chart_screen` | 2×2 Tocly-style KPI cards with trend deltas, weekly/monthly `BarChart`, category donut `PieChart`, and item `LineChart` price trends |
| **Recipes & Meal Planning** | `mealime` (`MIAMealPlanFragment`, `MIASingleMealScreen`, `MIAInstructionStepScreen`, `MIACollectionScreen`), `appetit` (`AAddRecipeScreen`, `AHomeFragment`), `recipe` (`RCRecipeScreen`) | `form_wizard_screen` | 5th bottom nav tab (`Recipes`), multi-step recipe composer, servings scaler, step-by-step cooking mode, weekly meal plan, one-tap add ingredients to list |
| **Settings & Theme** | `mealime` (`MIASettingsFragment`), `grocery` (`GroceryProfile`) | `right_bar` theme customizer, `profile_screen` | Grouped rounded cards with tinted icon containers, reactive `ThemeMode` switcher, notifications toggle, EN/BN language switcher, backup/restore |

---

## Detailed Feature Plans (Plans A–E)

### Plan A — Hybrid Material 3 Design System & Navigation Consolidation
1. **Material 3 Theme & Design Tokens** (`#31`):
   - Wire bundled `Poppins` font family globally across `TextTheme` in `AppTheme` (`lib/config/theme/app_theme.dart`) for Light & Dark modes.
   - Add semantic `ThemeExtension` tokens (`success`, `warning`, `overBudget`, `mutedSurface`, `cardBorder`).
   - Standardize `16px` card corners, soft tonal borders, pill search inputs, and drag-handle bottom sheets.
2. **Shared UI Kit Widgets** (`#31`):
   - `AppSearchBar`, `AppKpiCard`, `AppSectionHeader`, `AppEmptyState`, `AppFilterChipBar`.
3. **Navigation Consolidation** (`#17`, `#32`):
   - Upgrade `BottomNavigationBar` in `Dashboard` to Material 3 `NavigationBar`.
   - Remove standalone `Category` bottom nav branch (`AppRouter` + `Dashboard`), merging Category management inside `CatalogPage`.
   - **Sprint 3 Nav (4 tabs):** `Lists` · `Catalog` · `Schedule` · `Reports` (Settings in AppBar).
   - **Sprint 4 Nav (5 tabs):** `Lists` · `Catalog` · `Recipes` · `Schedule` · `Reports`.
4. **Screen Modernization** (`#32`):
   - Restyle `PurchaseListPage`, `PurchaseListEditorPage`, `SchedulePage`, `ScheduleDetailPage`, `ReportsPage`, and `SettingsPage` using the shared UI kit.

### Plan B — Catalog+Category Merge, Core Gaps & Price Trends
1. **Catalog & Category Consolidation** (`#17`, `#18`, `#27`):
   - Segmented tabs (`Items | Categories`) in `CatalogPage`.
   - `Items` tab: live `AppSearchBar`, horizontal category filter chips (`All` + user categories with icons), category icon badges, unit chips, optional `image_uri` thumbnails, and quick-add-to-list action.
   - `Categories` tab: 2-column grid/list with color-tinted icon badges, item-count pills, search, and full Add/Edit/Delete CRUD.
   - Pre-populate curated starter categories & common grocery items on first launch.
   - Implement stubbed queries (`searchCatalogs`, `getCatalogsByCategory`, `getCatalogById`, `getCategoryById`, `searchCategories`) and remove unused `add_catalog_item_bottom_sheet.dart`.
2. **Purchase List Core Fixes** (`#15`):
   - Implement `deletePurchaseList` with cascade deletion of `purchase_items` and safe schedule unlinking.
   - Implement remaining stubs (`getPurchaseListsByStatus`, `markItemAsPurchased`, `getPurchaseItemsByCategory`) so zero `UnimplementedError` stubs remain in `lib/`.
3. **Complete Settings** (`#24`):
   - Reactive `ValueNotifier<ThemeMode>` in `UserSettingsService` bound to `MaterialApp.router` (`Light` / `Dark` / `System`).
   - Functional Notifications toggle canceling/rescheduling reminders via `NotificationService`.
   - Searchable currency picker including `৳` (BDT).
4. **Price Fluctuation Tracking & Trend Charts** (`#25`):
   - Add `PriceHistoryDao` for existing `price_history` / `purchase_price_history` tables.
   - Auto-record unit price snapshots when purchase items are saved/updated.
   - Interactive `fl_chart` `LineChart` in `ReportsPage` with catalog item selector and Min/Max/Avg/Delta stats.
5. **Schedule Enhancements** (`#26`):
   - Collapsible `table_calendar` view with scheduled-date markers, countdown pills, and recurring schedule cadence (`Weekly`, `Bi-weekly`, `Monthly`).
6. **Core Unit & BLoC Test Suite** (`#16`):
   - Comprehensive tests for `purchase_list`, `catalog`, `category`, `settings`, and `price_history`.

### Plan C — Recipes & Meal Planning
1. **Database v4 & Recipe Domain** (`#33`):
   - `Migration(3, 4)` extending `recipes` & `recipe_ingredients` with metadata (`description`, `prep_time_min`, `cook_time_min`, `servings`, `image_uri`, `meal_type`, `is_favorite`, `created_at`) and adding `MealPlanEntry` + `RecipeDao` / `MealPlanDao`.
2. **Recipe Library & One-Tap Shopping List Export** (`#29`):
   - 5th bottom nav tab (`Recipes`) with search, meal-type filter chips, and `RecipeDetailPage`.
   - One-tap "Add Ingredients to Shopping List" with target list selection, "already at home" checkboxes, and automatic quantity merge/dedup.
3. **Multi-Step Composer, Servings Scaler & Cooking Mode** (`#34`):
   - 3-step composer (Basics → Catalog-linked Ingredients → Ordered Steps), live servings multiplier, and full-screen step-by-step cooking cards.
4. **Weekly Meal Planner & Collections** (`#35`):
   - 7-day meal slot grid (`Breakfast`, `Lunch`, `Dinner`, `Snack`), favorites/custom collections, and batch weekly grocery list generation.

### Plan D — Localization (EN/BN), Barcode Quick-Add & Export/Backup
1. **English & Bengali Localization** (`#36`):
   - `flutter_localizations` + `l10n.yaml` + `app_en.arb` / `app_bn.arb`, reactive `Locale` in `UserSettingsService`, and Language Selector in Settings.
2. **Barcode Scanner Quick-Add** (`#37`):
   - `mobile_scanner` matching `CatalogItemModel.barcode` offline first, with optional OpenFoodFacts API fallback via `dio`.
3. **Share & PDF Export** (`#38`):
   - Share shopping lists as formatted Plain Text / Markdown or styled PDF, plus PDF export for spending reports.
4. **Local Backup & Restore** (`#39`):
   - Versioned JSON export/import of all SQLite tables + `UserSettings`, plus double-confirmed "Clear App Data" in Settings.

### Plan E — AI Smart Assistant & Cloud Sync / Sharing
1. **AI Smart Shopping Assistant** (`#28`):
   - **Offline Heuristics (zero API key required):** restock cadence predictions, budget overrun warnings, cheapest-period insights.
   - **Gemini / Firebase AI Logic (with optional BYOK API key in Settings):** natural-language list builder, budget coach, and pantry/list-to-recipe suggestions.
2. **Optional Authentication** (`#40`):
   - Google / Apple / Email sign-in keeping 100% offline-first guest usage intact.
3. **Cloud Backup & Cross-Device Sync** (`#41`):
   - `AppDatabase` v5 sync metadata (`uuid`, `updated_at`, `is_deleted`, `sync_status`) + background `SyncService` driven by `connectivity_plus` and `AppEventBus`.
4. **Real-Time Shared Family Shopping Lists** (`#42`):
   - Shareable invite codes/links, collaborator roles, and live item check-off synchronization.

---

## Multi-Sprint Release Schedule

| Sprint | Milestone | Target Version | DB Version | Focus & Linked Issues |
|---|---|---|---|---|
| **Sprint 1** | — | `v1.0.0` | `v1` | Core MVP: Purchase Lists, Catalog, Categories, Settings foundation |
| **Sprint 2** | [Milestone #1](https://github.com/KayesAshfaQ/grocery_planner_app/milestone/1) | `v1.1.0` | `v2` | Shopping Schedule, Reminders, Calendar Export, Reports & Analytics, CI/CD (`#21`, `#22`, `#23` — PR #30) |
| **Sprint 3** | [Milestone #2](https://github.com/KayesAshfaQ/grocery_planner_app/milestone/2) | `v1.2.0` | `v3` | Hybrid M3 Design System (`#31`, `#32`), Catalog+Category Merge (`#17`, `#18`, `#27`), Delete List & Stubs (`#15`), Settings (`#24`), Price Trends (`#25`), Calendar & Recurring Trips (`#26`), Core Tests (`#16`) |
| **Sprint 4** | [Milestone #3](https://github.com/KayesAshfaQ/grocery_planner_app/milestone/3) | `v1.3.0` | `v4` | DB v4 Recipe Schema (`#33`), Recipes Tab & Add-to-List (`#29`), Composer/Cooking Mode/Scaler (`#34`), Weekly Meal Planner & Collections (`#35`) |
| **Sprint 5** | [Milestone #4](https://github.com/KayesAshfaQ/grocery_planner_app/milestone/4) | `v1.4.0` | `v4` | EN/BN Localization (`#36`), Barcode Quick-Add (`#37`), Text/PDF Export (`#38`), Local Backup & Restore (`#39`) |
| **Sprint 6** | [Milestone #5](https://github.com/KayesAshfaQ/grocery_planner_app/milestone/5) | `v2.0.0` | `v5` | AI Smart Assistant (`#28`), Optional Auth (`#40`), Encrypted Cloud Sync (`#41`), Real-Time Shared Family Lists (`#42`) |

---

## Maintenance & Dependency Backlog

Deferred major dependency upgrades identified during the Flutter 3.50 / Dart 3.14 migration (`#45`), to be scheduled separately with dedicated migration testing:

- `go_router` (`^15.1.3` -> `18.x`)
- `get_it` (`^8.3.0` -> `9.x`)
- `connectivity_plus` (`^6.1.5` -> `7.x`)
- `equatable` (`^2.0.7` -> `3.x`)
