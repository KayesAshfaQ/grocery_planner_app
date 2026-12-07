# Features Documentation

## Overview

The Grocery Planner App provides comprehensive grocery shopping management with the following key features:

## 1. Purchase List Management

### Description
Create and manage multiple purchase lists for different shopping trips.

### Capabilities
- Create new purchase lists with name, budget, and currency
- Inspect list progress and budget utilization on clean single-surface shopping list cards with color-coded status pills (`To Buy` slate-blue, `In Progress` amber, `Purchased` emerald), neutral financial figures, and distinct Budget Used vs. Items Bought progress bars, and open the detail editor via a matching Hero card transition with AppBar edit/delete/completion actions
- Add items from catalog (with search-highlighted category chips beside the active filter) or quick-add directly from the catalog
- Enter fractional quantities (decimals or `1/2` fractions), switch compatible units one-tap (`kg` ↔ `g` ↔ `lb` ↔ `oz`, `L` ↔ `ml`, `dozen` ↔ `pcs`) with automatic quantity & line-total-preserving price conversion, and choose Unit Price or Total Price in a single-input calculator with optional flat/`%` discount and live summary breakdown
- Mark items as purchased (emerald swipe) or unpurchased (warm amber-orange swipe) with accessible tap targets and non-intrusive Material 3 snackbar feedback
- Track total cost per list
- View purchase history

### User Flow
1. Navigate to Purchase Lists screen
2. Tap "Add" to create new list
3. Add items from catalog or create new items
4. During shopping, mark items as purchased
5. View completed lists in history

## 2. Catalog & Category Management (Unified in Sprint 3)

### Description
Maintain a master catalog of frequently purchased grocery items and organize them into customizable categories from a unified `Catalog` tab (`Items | Categories`) using a Material 3 `TabBar` / `TabBarView` and shared cross-tab smart search.

### Capabilities
- Pre-populate common grocery items and default categories with distinct colorful product visuals on first launch (with one-time backfill for existing seeded items)
- Scroll comfortably with a collapsible floating/snap `SliverAppBar` and shared top `AppSearchBar` above a pinned `Items | Categories` `TabBar`
- Add and edit catalog items with name, unit, barcode, auto-suggested/custom rich visuals (`ProductVisualPickerBottomSheet`: colorful product emojis, curated/Line Awesome icons, or image URLs), and a modern searchable `CategoryPickerBottomSheet`
- Search items and categories together from a single top `AppSearchBar` with deduplicated word-prefix matching, live tab match counts, top suggested category chip highlighting beside the active filter without changing selection, and item-matched badges on the `Categories` tab
- Toggle Categories between 2-column Grid and compact List views from the AppBar (persisted via `SharedPreferences`), and tap any category to open a full-screen modal `CategoryItemsBottomSheet` (with left `×` close button, fixed search bar with smart search pre-fill, Quick Add, Edit/Delete, and bottom-right `Add Item` FAB pre-assigned to that category)
- Quick-add catalog items directly into an active or newly created purchase list via a modern searchable `ShoppingListPickerBottomSheet` (with Active/Purchased badges, `"Already in list"` indicators, one-tap unit conversion, and unit-aware duplicate merging)
- Create, edit, and delete custom categories with rich emojis or tree-shake-safe vector icons

### Default Categories (Seeded on First Launch)
- Rice & Grains
- Lentils & Oil
- Vegetables
- Fruits
- Meat & Fish
- Dairy & Eggs
- Spices & Condiments
- Bakery & Snacks
- Beverages
- Household & Care

## 4. Shopping Schedule

### Description
Plan shopping trips with reminders and notifications.

### Capabilities
- Browse scheduled trips with a collapsible floating/snap `SliverAppBar`, collapsing `TableCalendar`, and pinned `Upcoming | Completed` tabs
- Schedule future shopping trips with a modern searchable `ShoppingListPickerBottomSheet` (including inline list creation)
- Set location/store for each trip
- Add notes and planning details
- Receive notifications before scheduled trips
- Link purchase lists to scheduled trips

### User Flow
1. Navigate to Schedule screen
2. Select date for shopping trip
3. Add store location and notes
4. Link to existing purchase list
5. Get reminder notification

## 5. Reports & Analytics

### Description
Track spending patterns and purchase history.

### Capabilities
- Browse analytics with a collapsible floating/snap `SliverAppBar` (with `SafeArea` and pinned `< Date Range >` navigator) and pull-to-refresh
- Weekly spending reports
- Monthly spending summaries
- Category-wise spending breakdown
- Price fluctuation tracking
- Purchase frequency analysis

### Visualizations
- Bar charts for weekly/monthly spending
- Line graphs for price trends
- Pie charts for category distribution
- Comparison charts for different periods

## 6. Settings & Preferences

### Description
Customize app behavior and appearance.

### Capabilities
- Theme selection (Light/Dark/System)
- Default currency setting
- Notification preferences
- Data backup and restore
- Clear app data

### Available Settings
- **Appearance**: Theme mode, color scheme
- **Notifications**: Shopping reminders, price alerts
- **Currency**: Default currency symbol and format
- **Data**: Import/export, backup, clear cache

## Upcoming Features

### Planned Enhancements
- [ ] Barcode scanning for quick item addition
- [ ] Shared shopping lists with family members
- [ ] Recipe integration with ingredient lists
- [ ] Store layout mapping for efficient shopping
- [ ] Budget tracking and spending limits
- [ ] Coupon and discount management
- [ ] Multi-language support
- [ ] Cloud sync across devices

## Feature Implementation Status

> Full multi-sprint roadmap and UI kit mapping: [ROADMAP.md](ROADMAP.md) · Sprint 3 execution plan: [SPRINT_3_PLAN.md](SPRINT_3_PLAN.md)

| Feature | Status | Notes |
|---------|--------|-------|
| Purchase List Management | ✅ Complete | Core CRUD, cascade delete & zero stubs completed in `v1.2.0` ([#15](https://github.com/KayesAshfaQ/grocery_planner_app/issues/15)) |
| Catalog & Category Management | ✅ Complete | Merged into unified `Catalog` (`Items \| Categories`) + search, icons & default seeding in `v1.2.0` ([#17](https://github.com/KayesAshfaQ/grocery_planner_app/issues/17), [#18](https://github.com/KayesAshfaQ/grocery_planner_app/issues/18), [#27](https://github.com/KayesAshfaQ/grocery_planner_app/issues/27)) |
| Shopping Schedule | ✅ Complete | CRUD, reminders & device calendar export ([#21](https://github.com/KayesAshfaQ/grocery_planner_app/issues/21)); calendar grid & recurring trips completed in `v1.2.0` ([#26](https://github.com/KayesAshfaQ/grocery_planner_app/issues/26)) |
| Reports & Analytics | ✅ Complete | Weekly/monthly spending bars & category donut ([#22](https://github.com/KayesAshfaQ/grocery_planner_app/issues/22)); price-trend line chart completed in `v1.2.0` ([#25](https://github.com/KayesAshfaQ/grocery_planner_app/issues/25)) |
| Settings | ✅ Complete | Reactive Light/Dark/System theme, notifications toggle & searchable currency picker with `৳` completed in `v1.2.0` ([#24](https://github.com/KayesAshfaQ/grocery_planner_app/issues/24)) |
| Hybrid Material 3 UI Overhaul | ✅ Complete | ProKit + Tocly inspired design system, `Poppins`, Light/Dark parity & shared UI kit completed in `v1.2.0` ([#31](https://github.com/KayesAshfaQ/grocery_planner_app/issues/31), [#32](https://github.com/KayesAshfaQ/grocery_planner_app/issues/32)) |
| Recipes & Meal Planning | 📋 Sprint 4 | DB v4 schema ([#33](https://github.com/KayesAshfaQ/grocery_planner_app/issues/33)), 5th nav tab & add-to-list ([#29](https://github.com/KayesAshfaQ/grocery_planner_app/issues/29)), composer/cooking mode ([#34](https://github.com/KayesAshfaQ/grocery_planner_app/issues/34)), weekly planner ([#35](https://github.com/KayesAshfaQ/grocery_planner_app/issues/35)) |
| Localization (EN / BN) | 📋 Sprint 5 | `flutter_localizations` + ARB + language switcher ([#36](https://github.com/KayesAshfaQ/grocery_planner_app/issues/36)) |
| Barcode Scanner & Export/Backup | 📋 Sprint 5 | `mobile_scanner` quick-add ([#37](https://github.com/KayesAshfaQ/grocery_planner_app/issues/37)), Text/PDF share ([#38](https://github.com/KayesAshfaQ/grocery_planner_app/issues/38)), local backup/restore ([#39](https://github.com/KayesAshfaQ/grocery_planner_app/issues/39)) |
| AI Smart Assistant | 📋 Sprint 6 | Offline heuristics + Gemini / Firebase AI Logic ([#28](https://github.com/KayesAshfaQ/grocery_planner_app/issues/28)) |
| Auth, Cloud Sync & Family Sharing | 📋 Sprint 6 | Optional sign-in ([#40](https://github.com/KayesAshfaQ/grocery_planner_app/issues/40)), cloud sync ([#41](https://github.com/KayesAshfaQ/grocery_planner_app/issues/41)), real-time shared lists ([#42](https://github.com/KayesAshfaQ/grocery_planner_app/issues/42)) |

## Technical Implementation

Each feature follows Clean Architecture with:
- **Domain Layer**: Business entities and use cases
- **Data Layer**: Local database (Floor) persistence
- **Presentation Layer**: BLoC state management with Material3 UI

For detailed technical implementation, see [ARCHITECTURE.md](ARCHITECTURE.md).
