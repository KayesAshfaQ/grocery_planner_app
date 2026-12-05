# Change: Unit Conversion in Quantity Update & Quick-Add Sheets

- **ID:** `2026-12-05-unit-conversion-in-quantity-sheets`
- **Date:** 2026-12-05
- **Author:** Antigravity, for the project owner
- **Type:** feature
- **Status:** completed

## Reason

Users updating item quantities/prices or quick-adding catalog items often buy in a different unit than the catalog item's default unit (e.g. buying `500 g` or `1000 g` of an item tracked per `kg`, or `6 pcs` instead of `0.5 dozen`). Previously, `QuantityUpdateBottomSheet` and `QuickAddToListBottomSheet` showed the unit read-only without any way to switch units or auto-convert quantities and prices.

## Acceptance criteria

1. `UnitConversionUtils` resolves aliases across Weight (`kg`, `g`, `lb`, `oz`), Volume (`L`, `ml`), and Count (`dozen`, `pcs`), and converts quantities and unit prices accurately without cross-family conversion.
2. `PurchaseItem` / `PurchaseItemModel` persist an optional `unit` column via `AppDatabase` migration v3 → v4 (`migration3to4`), falling back to `CatalogItem.defaultUnit` when `null`.
3. `PurchaseLocalDataSourceImpl` normalizes catalog `PriceHistory` snapshots back to `CatalogItem.defaultUnit` when `item.unit` differs, and `ScheduleLocalDataSourceImpl` preserves `item.unit` when cloning recurring trips.
4. `QuantityStepUtils` supports `0.001`–`999999` bounds and `g`/`ml` stepping (`100` step, `50` floor); `PriceInputUtils` preserves up to 6 decimals for sub-cent unit prices.
5. `QuantityUpdateBottomSheet` and `QuickAddToListBottomSheet` render a compact one-tap `UnitSelectorChips` row for convertible items (hidden for non-convertible/unitless items), auto-convert quantity and price while preserving line total, and handle unit-aware duplicate merging in Quick-Add.
6. `PurchaseListEditorPage` displays `item.unit ?? catalogItem?.defaultUnit`, preserves `unit` on Undo, and formats sub-cent unit prices cleanly.
7. All unit, data-source, and widget tests, living docs, `dart format`, `flutter analyze`, `flutter test`, and `validate_change_records.py` pass.

## Changes

- Created pure domain `UnitConversionUtils` (`lib/features/shared/domain/utils/unit_conversion_utils.dart`) supporting Weight (`kg`, `g`, `lb`, `oz`), Volume (`L`, `ml`), and Count (`dozen`, `pcs`) canonicalization, family grouping, quantity conversion, and inverse unit-price conversion with IEEE-754 float-noise cleanup.
- Added nullable `unit` field to `PurchaseItem` (`lib/features/shared/domain/entities/purchase_item.dart`, with `clearUnit` flag) and `PurchaseItemModel` (`lib/features/shared/data/models/purchase_item_model.dart`), added `migration3to4` (`lib/core/db/migrations/migration_3_to_4.dart`), bumped `AppDatabase` to version `4` (`lib/core/db/app_database.dart`), registered `migration3to4` in `lib/main.dart`, and regenerated `lib/core/db/app_database.g.dart`.
- Updated `PurchaseLocalDataSourceImpl._recordPriceSnapshotIfEligible` (`lib/features/purchase_list/data/datasources/purchase_data_source.dart`) to normalize catalog `PriceHistory` snapshots back to `CatalogItem.defaultUnit` when `item.unit` differs, and updated `ScheduleLocalDataSourceImpl.clonePurchaseListForNextTrip` (`lib/features/schedule/data/datasources/schedule_data_source.dart`) to copy `item.unit`.
- Updated `QuantityStepUtils` (`lib/features/purchase_list/presentation/utils/quantity_step_utils.dart`) with `minQuantity = 0.001`, `maxQuantity = 999999.0`, and `100` step / `50` floor for `g`/`ml`; updated `PriceInputUtils` (`lib/features/purchase_list/presentation/utils/price_input_utils.dart`) with 6-decimal sub-cent precision, `formatUnitPrice`, and 6-decimal `PriceInputFormatter`.
- Created shared `UnitSelectorChips` (`lib/features/shared/presentation/widgets/unit_selector_chips.dart`) and added `PriceCalculatorController.convertUnit` + `PriceInputUtils.formatUnitPrice` rendering in `PriceCalculatorSection` (`lib/features/shared/presentation/widgets/price_calculator_section.dart`).
- Integrated `UnitSelectorChips`, exact-quantity round-trip preservation, and unit-aware persistence/merging into `QuantityUpdateBottomSheet` (`lib/features/purchase_list/presentation/widgets/quantity_update_bottom_sheet.dart`), `QuickAddToListBottomSheet` (`lib/features/catalog/presentation/widgets/quick_add_to_list_bottom_sheet.dart`), and `PurchaseListEditorPage` (`lib/features/purchase_list/presentation/pages/purchase_list_editor_page.dart`).
- Added comprehensive tests across `test/features/shared/domain/unit_conversion_utils_test.dart`, `test/features/purchase_list/presentation/bottom_sheet_and_completion_widget_test.dart`, `test/features/catalog/presentation/quick_add_to_list_widget_test.dart`, `test/features/purchase_list/data/purchase_local_data_source_test.dart`, and `test/features/schedule/data/schedule_repository_impl_test.dart`, and synced `CHANGELOG.md`, `docs/FEATURES.md`, and `docs/ARCHITECTURE.md`.

## Files

- `CHANGELOG.md`
- `docs/ARCHITECTURE.md`
- `docs/FEATURES.md`
- `docs/changes/2026-12-05-unit-conversion-in-quantity-sheets.md`
- `docs/superpowers/plans/2026-12-05-unit-conversion.md`
- `docs/superpowers/specs/2026-12-05-unit-conversion-design.md`
- `lib/core/db/app_database.dart`
- `lib/core/db/app_database.g.dart`
- `lib/core/db/migrations/migration_3_to_4.dart`
- `lib/features/catalog/presentation/widgets/quick_add_to_list_bottom_sheet.dart`
- `lib/features/purchase_list/data/datasources/purchase_data_source.dart`
- `lib/features/purchase_list/presentation/pages/purchase_list_editor_page.dart`
- `lib/features/purchase_list/presentation/utils/price_input_utils.dart`
- `lib/features/purchase_list/presentation/utils/quantity_step_utils.dart`
- `lib/features/purchase_list/presentation/widgets/quantity_update_bottom_sheet.dart`
- `lib/features/schedule/data/datasources/schedule_data_source.dart`
- `lib/features/shared/data/models/purchase_item_model.dart`
- `lib/features/shared/domain/entities/purchase_item.dart`
- `lib/features/shared/domain/utils/unit_conversion_utils.dart`
- `lib/features/shared/presentation/widgets/price_calculator_section.dart`
- `lib/features/shared/presentation/widgets/unit_selector_chips.dart`
- `lib/main.dart`
- `test/features/catalog/presentation/quick_add_to_list_widget_test.dart`
- `test/features/purchase_list/data/purchase_local_data_source_test.dart`
- `test/features/purchase_list/presentation/bottom_sheet_and_completion_widget_test.dart`
- `test/features/schedule/data/schedule_repository_impl_test.dart`
- `test/features/shared/domain/unit_conversion_utils_test.dart`

## Verification

- `flutter pub run build_runner build --delete-conflicting-outputs` — Passed (exit code 0, wrote 2 outputs including `lib/core/db/app_database.g.dart`).
- `dart format --output=none --set-exit-if-changed .` — Passed (`Formatted 186 files (0 changed) in 1.06 seconds.`).
- `flutter analyze --no-fatal-infos --no-fatal-warnings` — Passed (exit code 0; 0 errors, 33 pre-existing info/experimental-annotation notices).
- `flutter test` — Passed (`151/151` tests passed in 9s).
- `grep -rn "package:flutter/material.dart\|package:flutter/cupertino.dart\|UnimplementedError" lib/ test/` — Passed (0 `UnimplementedError` stubs; only pre-existing `legacy_material_surface.dart` bridge).
- `python3 scripts/validate_change_records.py --require-completed --files docs/changes/2026-12-05-unit-conversion-in-quantity-sheets.md` — Validated.

## Related artifacts

- Design Spec: [2026-12-05-unit-conversion-design.md](../superpowers/specs/2026-12-05-unit-conversion-design.md)
- Implementation Plan: [2026-12-05-unit-conversion.md](../superpowers/plans/2026-12-05-unit-conversion.md)
- GitHub Issue: [#53](https://github.com/KayesAshfaQ/grocery_planner_app/issues/53) (closed upon completion).

## Handoff

- **Current status:** Implemented, verified (`151/151` tests passing), living docs updated, and GitHub issue `#53` created and closed.
- **Pending GitHub Project #5 sync:** `gh project item-add 5 --owner KayesAshfaQ` failed with `missing required scopes [read:project]`. Once authenticated with `gh auth refresh -s project,read:project`, add `#53` to Project #5 (`PVT_kwHOAxod_M4BC9SN`) with Status `Done` (`98236657`), Priority `P1` (`0a877460`), and Size `M` (`7515a9f1`).
