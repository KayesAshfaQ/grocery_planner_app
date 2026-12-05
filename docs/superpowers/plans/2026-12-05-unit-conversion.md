# Unit Conversion in Quantity & Quick-Add Sheets Implementation Plan

- **Date:** 2026-12-05
- **Status:** Completed
- **Specification:** [2026-12-05-unit-conversion-design](../specs/2026-12-05-unit-conversion-design.md)
- **Change record:** [2026-12-05-unit-conversion-in-quantity-sheets](../../changes/2026-12-05-unit-conversion-in-quantity-sheets.md)
- **GitHub Issue / Project #5:** [#53](https://github.com/KayesAshfaQ/grocery_planner_app/issues/53) — [Project #5](https://github.com/users/KayesAshfaQ/projects/5)

**Goal:** Add one-tap unit conversion with automatic quantity and line-total-preserving price conversion to `QuantityUpdateBottomSheet` and `QuickAddToListBottomSheet`, backed by per-item `unit` persistence (`AppDatabase` v4) and catalog `PriceHistory` normalization.

**Architecture:** Pure domain `UnitConversionUtils`, `PurchaseItem.unit` + `Migration(3, 4)`, data-layer price normalization, sub-cent precision & small-bulk stepping utilities, shared `UnitSelectorChips` + `PriceCalculatorController.convertUnit`, and unit-aware duplicate merging.

---

## Steps

- [x] **Step 1 — Workflow Setup:** Create Tier 3 spec/plan/change-record and link GitHub Issue on Project #5.
- [x] **Step 2 — Pure Domain `UnitConversionUtils` (TDD):** Write failing tests in `test/features/shared/domain/unit_conversion_utils_test.dart` and implement `lib/features/shared/domain/utils/unit_conversion_utils.dart`.
- [x] **Step 3 — Entity, Floor Model & DB Migration v3 → v4:** Update `PurchaseItem`, `PurchaseItemModel`, `AppDatabase` (`version: 4`), `main.dart`, add `migration_3_to_4.dart`, and run `build_runner`.
- [x] **Step 4 — Data Layer:** Normalize catalog `PriceHistory` snapshots back to `CatalogItem.defaultUnit` in `PurchaseLocalDataSourceImpl` and preserve `unit` in `ScheduleLocalDataSourceImpl.clonePurchaseListForRecurringTrip`.
- [x] **Step 5 — Presentation Utilities:** Upgrade `QuantityStepUtils` (`minQuantity = 0.001`, `maxQuantity = 999999.0`, `g`/`ml` 100-step / 50-min) and `PriceInputUtils` (6-decimal sub-cent support, `formatUnitPrice`, 6-decimal formatter).
- [x] **Step 6 — Shared Widgets:** Create `UnitSelectorChips` and add `PriceCalculatorController.convertUnit` + `formatUnitPrice` rendering in `PriceCalculatorSection`.
- [x] **Step 7 — Sheets & List Editor:** Wire `UnitSelectorChips` and conversion into `QuantityUpdateBottomSheet`, `QuickAddToListBottomSheet` (with unit-aware duplicate merge), and `PurchaseListEditorPage` (`item.unit ?? catalogItem?.defaultUnit`, Undo `unit`, sub-cent display).
- [x] **Step 8 — Tests, Living Docs & Quality Gates:** Complete unit/widget/data tests, update `CHANGELOG.md`, `docs/FEATURES.md`, `docs/ARCHITECTURE.md`, finalize change record, and pass `build_runner`, `dart format`, `flutter analyze`, `flutter test`, and `validate_change_records.py`.
