# Change: Fractional Pricing Calculator & Modern Shopping List Card

- **ID:** `2026-12-05-fractional-pricing-calculator-and-modern-list-card`
- **Date:** 2026-12-05
- **Author:** Antigravity, for the project owner
- **Type:** fix
- **Status:** completed

## Reason

User feedback and visual review identified two remaining UX and calculation issues after UX Phase 2 (`03d4328`):
1. Fractional quantity/price inputs fail or confuse users: quantities below `0.25` (e.g., `0.1`, `0.125`, `0.2` kg) are clamped/rejected, `RegExp(r'^\d*\.?\d{0,2}')` truncates 3-decimal inputs and strips `/` in slash fractions (`1/2`, `3/4`, `1 1/2`), `QuickAddToListBottomSheet` has no editable quantity field, countable units clamp down to `0.25`, repeating-decimal totals (`100 ÷ 3 = 33.3333`) round to `33.33` on reopen (`99.99` drift), entering Unit vs Total price lacks an obvious single-input mode switch + optional discount, and `TotalPriceHintBanner` hides total-price calculation behind a reactive banner.
2. `PurchaseListCard` nests two bordered `_MetricTile` sub-cards inside the outer `Card` ("two cards inside a card") and truncates budget amounts (e.g., `of ৳5,500....`) on mobile widths.

## Acceptance criteria

1. `QuantityStepUtils` supports `minQuantity = 0.01`, `isFractionalUnit`, `stepperMinForUnit` (`0.25` fractional / `1.0` countable), smart `increment`/`decrement`, `tryParseQuantity` (decimals + `1/2` + `1 1/2`), 3-decimal `formatQuantity`, and `QuantityInputFormatter`.
2. `PriceInputUtils` supports `PriceInputMode`, `DiscountType`, `PriceCalculationResult`, `calculateBreakdown`, `tryParsePrice` (decimals + simple fractions), 4-decimal `unitPriceFromTotal`, 2-decimal rounded `totalPriceFromUnit` (`33.3333 * 3 == 100.0`), `formatDisplayInput`, and `PriceInputFormatter`.
3. `PriceCalculatorSection` replaces `TotalPriceHintBanner` with a `[ Unit Price | Total Price ]` segmented toggle above one full-width price field, a collapsible `+ Add Discount` (`৳` flat / `%`) input, a clean read-only summary card showing the auto-calculated counterpart and final total, and exact internal unit-price preservation on reopen.
4. `QuantityUpdateBottomSheet` and `QuickAddToListBottomSheet` support editable fractional quantities and `PriceCalculatorSection`; `PurchaseListEditorPage` uses rounded totals and `stepperMinForUnit`.
5. `PurchaseListCard` renders a clean single-surface Material 3 card with full-width Budget/Spend hero (zero truncation) and inline Items progress footer (and balanced full-width Items progress when unbudgeted), without nested `_MetricTile` boxes.
6. All unit/widget tests, `dart format`, `flutter analyze`, `flutter test`, and `validate_change_records.py` pass.

## Implementation Plan

- [x] Upgrade `QuantityStepUtils` and `PriceInputUtils` with fractional parsing, smart stepping, precision rounding, and discount breakdown math.
- [x] Create `PriceCalculatorSection` (`[ Unit Price | Total Price ]` single input + collapsible flat/`%` discount + summary card) and remove `TotalPriceHintBanner`.
- [x] Integrate `PriceCalculatorSection` and editable fractional quantities into `QuantityUpdateBottomSheet`, `QuickAddToListBottomSheet`, and `PurchaseListEditorPage`.
- [x] Redesign `PurchaseListCard` as a single-surface Material 3 card without nested sub-cards.
- [x] Update unit/widget tests, sync `CHANGELOG.md` and `docs/FEATURES.md`, finalize change record, and pass all quality gates.

## Changes

- Upgraded `QuantityStepUtils` (`lib/features/purchase_list/presentation/utils/quantity_step_utils.dart`): lowered `minQuantity` to `0.01`, added `isFractionalUnit` and `stepperMinForUnit`, refined `increment`/`decrement` stepping (`0.25 -> 0.5 -> 1` for fractional units; `1.0` floor for countable units), added `tryParseQuantity` (supporting decimals, `1/2`, and `1 1/2`), expanded `formatQuantity` to 3 decimals without trailing zeroes, and added `QuantityInputFormatter`.
- Upgraded `PriceInputUtils` (`lib/features/purchase_list/presentation/utils/price_input_utils.dart`): added `PriceInputMode`, `DiscountType`, `PriceCalculationResult`, `calculateBreakdown` (with flat & `%` discounts and effective discounted `unitPrice`), `tryParsePrice` (decimals + simple fractions), 2-decimal rounded `totalPriceFromUnit` (`33.3333 * 3 == 100.0`), `formatDisplayInput`, and `PriceInputFormatter`.
- Created `lib/features/shared/presentation/widgets/price_calculator_section.dart` (`PriceCalculatorController`, `PriceCalculatorSection`) with a `[ Unit Price | Total Price ]` segmented toggle above one full-width price field, collapsible `+ Add Discount` (`৳` flat / `%`) toggle, and clean read-only auto-calculated summary card, replacing the removed `lib/features/shared/presentation/widgets/total_price_hint_banner.dart`.
- Updated `QuantityUpdateBottomSheet`, `QuickAddToListBottomSheet`, and `PurchaseListEditorPage` to support editable fractional quantities, single-input Unit/Total mode switching with optional discount, exact 4-decimal precision retention on reopen, and `stepperMinForUnit` / rounded spend totals.
- Redesigned `PurchaseListCard` (`lib/features/purchase_list/presentation/widgets/purchase_list_card.dart`) into a single-surface Material 3 outlined card without nested `_MetricTile` sub-cards, giving Budget/Spend full card width with an inline Items progress footer (and promoting Items progress to full width on unbudgeted lists).
- Updated unit and widget tests in `test/features/purchase_list/presentation/bottom_sheet_and_completion_widget_test.dart` and `test/features/catalog/presentation/quick_add_to_list_widget_test.dart`, and synced `CHANGELOG.md` and `docs/FEATURES.md`.

## Files

- `CHANGELOG.md`
- `docs/FEATURES.md`
- `docs/changes/2026-12-05-fractional-pricing-calculator-and-modern-list-card.md`
- `lib/features/catalog/presentation/widgets/quick_add_to_list_bottom_sheet.dart`
- `lib/features/purchase_list/presentation/pages/purchase_list_editor_page.dart`
- `lib/features/purchase_list/presentation/utils/price_input_utils.dart`
- `lib/features/purchase_list/presentation/utils/quantity_step_utils.dart`
- `lib/features/purchase_list/presentation/widgets/purchase_list_card.dart`
- `lib/features/purchase_list/presentation/widgets/quantity_update_bottom_sheet.dart`
- `lib/features/shared/presentation/widgets/price_calculator_section.dart`
- `lib/features/shared/presentation/widgets/total_price_hint_banner.dart`
- `test/features/catalog/presentation/quick_add_to_list_widget_test.dart`
- `test/features/purchase_list/presentation/bottom_sheet_and_completion_widget_test.dart`

## Verification

- `dart format --output=none --set-exit-if-changed .` — Passed (`Formatted 182 files (0 changed) in 2.93 seconds.`).
- `flutter analyze --no-fatal-infos --no-fatal-warnings` — Passed (exit code 0; 0 errors, 33 pre-existing info/experimental-annotation notices).
- `flutter test` — Passed (`136/136` tests passed in 9s).
- `grep -rn "package:flutter/material.dart\|package:flutter/cupertino.dart\|UnimplementedError" lib/ test/` — Passed (0 `UnimplementedError` stubs; only pre-existing `legacy_material_surface.dart` bridge).
- `python3 scripts/validate_change_records.py --require-completed --files docs/changes/2026-12-05-fractional-pricing-calculator-and-modern-list-card.md` — Validated.

## Related artifacts

- GitHub Issue: [#52](https://github.com/KayesAshfaQ/grocery_planner_app/issues/52) (closed upon completion).

## Handoff

- **Current status:** Implemented, verified (`136/136` tests passing), living docs updated, and GitHub issue `#52` created and closed.
- **Pending GitHub Project #5 sync:** `gh project item-add 5 --owner KayesAshfaQ` failed with `missing required scopes [read:project]`. Once authenticated with `gh auth refresh -s project,read:project`, add `#52` to Project #5 (`PVT_kwHOAxod_M4BC9SN`) with Status `Done` (`98236657`), Priority `P1` (`0a877460`), and Size `M` (`7515a9f1`).
