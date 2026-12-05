# Unit Conversion in Quantity & Quick-Add Sheets — Design Specification

- **Date:** 2026-12-05
- **Owner:** KayesAshfaQ (authored with Antigravity)
- **Status:** Approved (2026-12-05)
- **Plan:** [2026-12-05-unit-conversion](../plans/2026-12-05-unit-conversion.md)
- **Change Record:** [2026-12-05-unit-conversion-in-quantity-sheets](../../changes/2026-12-05-unit-conversion-in-quantity-sheets.md)
- **GitHub Issue / Project #5:** [#53](https://github.com/KayesAshfaQ/grocery_planner_app/issues/53) — [Project #5](https://github.com/users/KayesAshfaQ/projects/5)

## Purpose & Decisions

Users frequently shop for items in a different unit than the catalog's default unit (e.g. a catalog item is tracked in `kg` at `120 / kg`, while the user wants to buy `500 g` or `1000 g`, or buy eggs as `6 pcs` instead of `0.5 dozen`). Previously, `QuantityUpdateBottomSheet` and `QuickAddToListBottomSheet` displayed the catalog `defaultUnit` read-only with no way to switch units or auto-convert quantities and prices.

### Approved Design Decisions (`/grill-me`, 2026-12-05)

1. **Per-Item Unit Persistence (DB v3 → v4):** Add a nullable `unit` column to `purchase_list_items` (`PurchaseItem` / `PurchaseItemModel`). Existing rows keep `unit = NULL` and fall back to `CatalogItem.defaultUnit`. Catalog `PriceHistory` snapshots normalize `unitPrice` back to `CatalogItem.defaultUnit` so Price Trend charts remain apples-to-apples.
2. **Line-Total-Preserving Price Conversion:**
   - In **Unit Price** mode, switching units auto-converts the unit price by the exact factor with high precision (up to 6 decimals for sub-cent values like `0.005 / g`), keeping an unrounded override in memory until manual edits so round-trips (`kg → lb → kg`) suffer zero rounding drift.
   - In **Total Price** mode, the total remains unchanged while the summary's per-unit rate updates cleanly.
3. **Supported Unit Families & Aliases:**
   - **Weight:** `kg`, `g`, `lb`, `oz` (with aliases like `kilogram`, `gm`, `lbs`, `ounce`).
   - **Volume:** `L`, `ml` (with aliases like `liter`, `litre`, `milliliter`).
   - **Count:** `dozen`, `pcs` (with aliases like `dz`, `piece`, `pieces`).
4. **Clean Visibility:** The unit selector appears only when the item's unit belongs to a convertible family and lists only compatible units in that family. Non-convertible (`pack`, `bottle`, `bunch`, `jar`, `loaf`) and unitless items hide the selector.
5. **One-Tap UI:** A compact M3 `ChoiceChip` row (`UnitSelectorChips`) sits directly below the quantity stepper row in both `QuantityUpdateBottomSheet` and `QuickAddToListBottomSheet`.
6. **Practical Stepping & Bounds:** Raise `QuantityStepUtils.maxQuantity` to `999999.0`, lower `minQuantity` to `0.001` (so `1 g → 0.001 kg` never clamps up), and step `g`/`ml` by `100` (stepper floor `50`), `oz`/`pcs` by `1` (floor `1`), and `kg`/`L`/`lb`/`dozen` by `0.5` (floor `0.25`).
7. **Unit-Aware Duplicate Merging:** `QuickAddToListBottomSheet` merges duplicate catalog items across compatible units cleanly (converting both quantity and unit price in the warning banner and on save).

## Architecture & Data / Schema Impact

- **Database Impact:** `AppDatabase` bumps from version `3` to `4` via `Migration(3, 4)` (`lib/core/db/migrations/migration_3_to_4.dart`) adding nullable `unit TEXT` to `purchase_list_items`, and regenerates `lib/core/db/app_database.g.dart`.
- **Clean Architecture Boundaries:**
  - `domain/`: Pure `UnitConversionUtils` in `lib/features/shared/domain/utils/unit_conversion_utils.dart` (zero Flutter/Floor imports) and `PurchaseItem.unit` with `clearUnit` flag.
  - `data/`: `PurchaseItemModel.unit`, `PurchaseLocalDataSourceImpl._recordPriceSnapshotIfEligible` catalog price normalization, and `ScheduleLocalDataSourceImpl.clonePurchaseListForRecurringTrip` preserving `unit`.
  - `presentation/`: `QuantityStepUtils`, `PriceInputUtils`, shared `UnitSelectorChips`, `PriceCalculatorController.convertUnit`, `QuantityUpdateBottomSheet`, `QuickAddToListBottomSheet`, and `PurchaseListEditorPage` (`package:material_ui/material_ui.dart` only).

## Acceptance Criteria

1. `UnitConversionUtils` accurately resolves aliases, groups families, prevents cross-family conversion, and converts quantities & unit prices without drift.
2. `AppDatabase` v4 migration adds nullable `purchase_list_items.unit` safely and preserves `unit` across CRUD, undo, and recurring schedule cloning.
3. Catalog `PriceHistory` normalizes converted per-item prices back to `CatalogItem.defaultUnit`.
4. `QuantityUpdateBottomSheet` and `QuickAddToListBottomSheet` display `UnitSelectorChips` for convertible units, auto-convert quantity & price (preserving line total), support `0.001`–`999999` bounds and `g`/`ml` 100-steppers, and hide chips for non-convertible/unitless items.
5. `QuickAddToListBottomSheet` merges cross-unit duplicates cleanly.
6. All unit, data-source, and widget tests, `dart format`, `flutter analyze`, `flutter test`, and `validate_change_records.py` pass.
