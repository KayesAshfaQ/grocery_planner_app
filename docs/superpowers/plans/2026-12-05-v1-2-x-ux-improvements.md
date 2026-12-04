# `v1.2.x` Phased UX Improvements Implementation Plan

- **Date:** 2026-12-05
- **Status:** In Progress (Phase 1 completed; Phase 2 ready)
- **Specification:** [2026-12-05-v1-2-x-ux-improvements-design](../specs/2026-12-05-v1-2-x-ux-improvements-design.md)
- **Change record:**
  - Phase 1: [2026-12-05-ux-phase-1-bugfixes-item-ergonomics](../../changes/2026-12-05-ux-phase-1-bugfixes-item-ergonomics.md)
- **GitHub Issues / Project #5:**
  - Phase 1: [#47](https://github.com/KayesAshfaQ/grocery_planner_app/issues/47)
  - Phase 2: [#48](https://github.com/KayesAshfaQ/grocery_planner_app/issues/48)
  - Phase 3: [#49](https://github.com/KayesAshfaQ/grocery_planner_app/issues/49)
  - Phase 4: [#50](https://github.com/KayesAshfaQ/grocery_planner_app/issues/50)

**Goal:** Deliver a 4-phase UX polish across Lists, Catalog/Categories, Schedule, and Reports without altering the existing visual UI or requiring a Floor DB migration.
**Architecture:** Pure Clean Architecture enhancements using existing `AppDatabase` v3 tables (`PurchaseItem.note`, `double quantity`, `price_history`, `purchase_schedules`), BLoC non-destructive feedback states, `AppEventBus` synchronization, and `package:material_ui/material_ui.dart` widgets.
**Tech Stack:** Flutter 3.50, Dart 3.14, `flutter_bloc`, `equatable`, `dartz`, `GetIt`, `GoRouter`, `fl_chart`, `table_calendar`, `mocktail`, `bloc_test`.

---

## Phase 1 — High-Impact UX Bugfixes & Item Editing Ergonomics (`#47`)

- [x] Create GitHub Issues `#47`–`#50` and initialize Phase 1 change record
- [x] **1.1 Entity clear flags (`PurchaseItem`)**
  - Add `clearUnitPrice` and `clearNote` to `lib/features/shared/domain/entities/purchase_item.dart`
  - Unit tests in `test/features/purchase_list/presentation/bottom_sheet_and_completion_widget_test.dart`
- [x] **1.2 Smart quantity stepping (`QuantityStepUtils`)**
  - Create `lib/features/purchase_list/presentation/utils/quantity_step_utils.dart` (`0.5` step for weight/volume/dozen units, `1.0` default, `min = 0.25`, clean decimal formatting)
- [x] **1.3 `QuantityUpdateBottomSheet` overhaul**
  - Modify `lib/features/purchase_list/presentation/widgets/quantity_update_bottom_sheet.dart`: dynamic `currencySymbol` & `unit`, decimal stepper + editable field, numeric price formatter + clear button, optional `note` field, semantic/theme colors
- [x] **1.4 Non-destructive editor BLoC errors & 48px checklist ergonomics**
  - Modify `lib/features/purchase_list/presentation/blocs/purchase_list_editor/purchase_list_editor_state.dart` and `purchase_list_editor_bloc.dart` (`feedbackMessage`, `isErrorFeedback`, `clearFeedback`)
  - Modify `lib/features/purchase_list/presentation/pages/purchase_list_editor_page.dart` (allow tapping purchased items, `48×48` checkbox hit target + `Semantics`, display `item.note`, `HapticFeedback.selectionClick()`, smart stepping, full-load Retry button)
- [x] **1.5 Form, currency, Quick-Add & summary label fixes**
  - Modify `lib/features/purchase_list/presentation/widgets/purchase_list_form_bottom_sheet.dart` (preserve existing list currency on edit, decimal budget keyboard, `textInputAction`/`textCapitalization`)
  - Modify `lib/features/catalog/presentation/widgets/catalog_item_form_bottom_sheet.dart` (use `state.allCategories`, trimmed validation, success toast)
  - Modify `lib/features/catalog/presentation/widgets/quick_add_to_list_bottom_sheet.dart` (duplicate item detection & merge via `UpdatePurchaseItemUsecase`, smart step + decimal price formatter, inline `Create List & Add`, `"View List"` toast action)
  - Modify `lib/features/schedule/presentation/pages/schedule_detail_page.dart` (`UserSettingsService` currency fallback)
  - Modify `lib/features/reports/presentation/widgets/spending_summary_cards.dart` (range-aware week/month subtitle)
- [x] **1.6 Phase 1 TDD tests & quality gates**
  - Update `purchase_list_editor_bloc_test.dart`, `bottom_sheet_and_completion_widget_test.dart`
  - Add `quick_add_to_list_widget_test.dart`, `catalog_item_form_widget_test.dart`, `spending_summary_cards_widget_test.dart`
  - Run `dart format`, `flutter analyze`, `flutter test`, `validate_change_records.py` and commit

## Phase 2 — Core Shopping Flow Boosters (`#48`)

- [ ] **2.1 Inline custom & Save-to-Catalog creation in `AddItemBottomSheet`** (`+ Save '<query>' to Catalog & Add` + `Add once to this list only` + `+1` on already-in-list rows)
- [ ] **2.2 1-tap `Last paid` price suggestion chip** (`getLatestPriceForCatalogItem` on `GetPriceTrendUsecase`, wired into `QuantityUpdateBottomSheet` & `QuickAddToListBottomSheet`)
- [ ] **2.3 Duplicate List ("Shop Again")** (`AddPurchaseListUsecase.duplicate` + `DuplicatePurchaseListEvent`, pre-filled name/budget sheet keeping quantities, notes & unit prices as estimates with unchecked items)
- [ ] **2.4 In-editor management & filtering** (`UpdatePurchaseListMetadataEvent`, `BulkSetItemsPurchasedEvent`, `ClearPurchasedItemsEvent`, `All | To Buy | Bought` filter chips, tappable `"No budget set"`, `Schedule Trip` shortcut)
- [ ] **2.5 Lists search/sort, universal Undo & immediate post-create navigation** to `PurchaseListEditorPage`

## Phase 3 — Catalog, Categories & Schedule Workflow Ergonomics (`#49`)

- [ ] **3.1 Catalog & Categories UX** (`CatalogItemCard` tap -> Edit Item, cart icon -> Quick Add; tap Category card -> switch to filtered Items tab; pre-select active category chip on Add Item; quick unit chips; item-count delete warning; Clear Search & Retry buttons)
- [ ] **3.2 Shopping Schedule UX** (pass `_selectedDay` into `ScheduleFormBottomSheet.showAdd`, `Upcoming (N)` / `Completed (M)` tab counts + auto-switch on selected day, visible `⋮` menu on `ScheduleCard`, remove duplicate detail buttons, notifications-paused warning banner with Settings shortcut)

## Phase 4 — Reports Analytics Polish & Cross-App Consistency (`#50`)

- [ ] **4.1 Reports & Analytics UX** (previous-period spending delta badge on `Total Spent`, disable `Next` chevron on current period, searchable `PriceTrendChartCard` item picker sheet, single-point helper caption)
- [ ] **4.2 Cross-app consistency & wrap-up** (`RefreshIndicator` parity on `PurchaseListPage` & `CatalogPage`, BLoC-driven feedback toasts after persistence, `CategoryFormBottomSheet` & `SettingsActionButton` polish, living docs sync)

---

## Execution log

- **2026-12-05:** Created GitHub Issues `#47`–`#50`; Project #5 CLI item-add blocked by missing `read:project` token scope (documented for sync).
- **2026-12-05:** Completed Phase 1 (`#47`) implementation and verification (`119/119` Flutter tests passing, `dart format` 0 diffs, `flutter analyze` 0 errors, `0` `UnimplementedError` stubs).

## Final implementation decisions

- **Phase 1:** Guarded `UserSettingsService.instance` via `sl.isRegistered<UserSettingsService>()` and `GoRouter.maybeOf(context)` pop fallback in bottom sheets so isolated widget tests work cleanly without altering production routing or DI.

## Verification

- Phase 1: `dart format --output=none --set-exit-if-changed .` (Passed, 174 files, 0 changed), `flutter analyze --no-fatal-infos --no-fatal-warnings` (Passed, 0 errors), `flutter test` (Passed, 119/119), `grep -rn "UnimplementedError" lib/` (Passed, 0 matches).

## Handoff

- **Next Phase:** Phase 2 (`#48`) upon user review of Phase 1.
- **Pending Kanban Sync:** Run `gh auth refresh -s project,read:project` and add issues `#47` (`Done`) and `#48`–`#50` (`Ready`) to Project #5 (`PVT_kwHOAxod_M4BC9SN`).
