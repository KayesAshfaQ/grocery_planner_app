# Change: UX Phase 2 — Shopping List Cards, Total Price Input, Search-Highlighted Categories & List Detail Fixes

- **ID:** `2026-12-05-ux-phase-2-cards-pricing-search-polish`
- **Date:** 2026-12-05
- **Author:** Antigravity, for the project owner
- **Type:** feature
- **Status:** completed

## Reason

User feedback and visual review identified five UX defects and visual polish opportunities across Shopping Lists, List Detail, Catalog, Schedules, and Reports:
1. Opening the List Detail screen (`PurchaseListEditorPage`) briefly flashes an error state before `LoadInitialDataEvent` emits `PurchaseListEditorLoadingState` because `PurchaseListEditorInitialState` falls through to the error UI.
2. Entering a total paid amount (e.g., `৳500` for `5 L` of oil) in `QuantityUpdateBottomSheet` or `QuickAddToListBottomSheet` requires manual mental division to derive the unit price.
3. Searching in `AddItemBottomSheet` or `CatalogPage` does not highlight matching categories in the category chip bar without altering the user's current category selection.
4. `PurchaseListCard` uses full-width stacked progress bars and needs a modern Fresh Emerald 2-column metric layout backed by a reusable, theme-matched `AppProgressBar` widget adopted across the app.
5. Item quantity and price layouts are visually misaligned across `QuantityUpdateBottomSheet`, `QuickAddToListBottomSheet`, and `_PurchaseChecklistTile` (which also lacks a clear line total alongside unit rate).

## Acceptance criteria

1. `PurchaseListEditorPage` renders `CircularProgressIndicator` (never an error screen) for `PurchaseListEditorInitialState`.
2. Shared `AppProgressBar` (`AppProgressBar.compact`) is implemented in `lib/features/shared/presentation/widgets/app_progress_bar.dart` and adopted in `PurchaseListCard`, `PurchaseListEditorPage`, `ScheduleCard`, `ScheduleDetailPage`, and `SpendingSummaryCards`.
3. `PurchaseListCard` displays a modern 2-column metric layout with shorter-width `AppProgressBar` indicators for items bought and budget/spend while preserving all statuses, counts, notes, and overflow actions without overflow on narrow (`360px`) viewports.
4. `QuantityUpdateBottomSheet` and `QuickAddToListBottomSheet` show a friendly inline hint when `quantity != 1` and a positive price is entered, letting the user toggle Total Price mode to divide by quantity dynamically and persist the derived `unitPrice`.
5. Quantity and price UI alignment is fixed in `QuantityUpdateBottomSheet`, `QuickAddToListBottomSheet`, and `_PurchaseChecklistTile` (with line total + unit rate shown on tiles).
6. `AppFilterChipBar` highlights search-matched category chips (`CatalogSearchUtils.findMatchingCategoryIds`) with an accent border positioned immediately to the right of the selected chip without auto-switching `selectedValue` in both `AddItemBottomSheet` and `CatalogPage`.
7. All new and existing unit/widget tests, `dart format`, `flutter analyze`, `flutter test`, and `validate_change_records.py` pass.

## Implementation Plan

- [x] Create `AppProgressBar`, `PriceInputUtils`, and `CatalogSearchUtils`.
- [x] Fix `PurchaseListEditorPage` initial state loader, adopt `AppProgressBar`, and polish `_PurchaseChecklistTile` line total + alignment.
- [x] Redesign `PurchaseListCard` with 2-column short `AppProgressBar` metric tiles and adopt `AppProgressBar` in `ScheduleCard`, `ScheduleDetailPage`, and `SpendingSummaryCards`.
- [x] Add Total Price -> Unit Price smart inline hint (`TotalPriceHintBanner`) and fix Quantity/Price layout alignment in `QuantityUpdateBottomSheet` and `QuickAddToListBottomSheet`.
- [x] Enhance `AppFilterChipBar` with `highlightedValues` + positioning beside the selected chip and wire into `AddItemBottomSheet` and `CatalogPage`.
- [x] Add comprehensive unit and widget tests, update `CHANGELOG.md` & `docs/FEATURES.md`, and pass all quality gates.

## Changes

- Created `AppProgressBar` (`AppProgressBar.compact`) in `lib/features/shared/presentation/widgets/app_progress_bar.dart` with Fresh Emerald semantic colors, configurable width/height, pill border radius, `TweenAnimationBuilder` fill animation, and `Semantics` accessibility values.
- Created `PriceInputUtils` (`lib/features/purchase_list/presentation/utils/price_input_utils.dart`) for `unitPriceFromTotal` (4-decimal rounding + invalid input guards), `totalPriceFromUnit`, and `shouldOfferTotalPriceMode`.
- Created `CatalogSearchUtils` (`lib/features/shared/presentation/utils/catalog_search_utils.dart`) to rank matching category IDs with direct category-name matches first, followed by categories containing matching catalog items.
- Extracted shared `TotalPriceHintBanner` (`lib/features/shared/presentation/widgets/total_price_hint_banner.dart`) so both `QuantityUpdateBottomSheet` and `QuickAddToListBottomSheet` share a single animated Total Price <-> Unit Price toggle pill without duplicated UI logic.
- Fixed `PurchaseListEditorPage` (`lib/features/purchase_list/presentation/pages/purchase_list_editor_page.dart`) to show `CircularProgressIndicator` on `PurchaseListEditorInitialState`, adopted `AppProgressBar` in `_SummaryHeaderCard`, and updated `_PurchaseChecklistTile` to display line total + unit rate (`• price / unit`) when `quantity != 1` with centered stepper/badge alignment.
- Redesigned `PurchaseListCard` (`lib/features/purchase_list/presentation/widgets/purchase_list_card.dart`) with a 2-column `_MetricTile` layout pairing shorter-width `AppProgressBar.compact` bars for **Items** and **Budget / Spend**; adopted `AppProgressBar` across `ScheduleCard`, `ScheduleDetailPage`, and `SpendingSummaryCards`.
- Updated `QuantityUpdateBottomSheet` and `QuickAddToListBottomSheet` to align quantity stepper & price controls, wrap `QuickAddToListBottomSheet` footer actions cleanly in a `Wrap` on `360px` viewports, offer the 1-tap Total Price hint when `quantity != 1`, and persist the derived `unitPrice`.
- Enhanced `AppFilterChipBar` (`lib/features/shared/presentation/widgets/app_filter_chip_bar.dart`) with `highlightedValues` and `positionHighlightedAfterSelected` so search-matched category chips render with a primary accent border immediately to the right of the selected chip without changing `selectedValue`, and wired it into `AddItemBottomSheet` and `CatalogPage`.
- Added unit and widget tests in `test/features/shared/presentation/app_progress_bar_and_filter_chip_test.dart`, `test/features/purchase_list/presentation/bottom_sheet_and_completion_widget_test.dart`, and `test/features/catalog/presentation/quick_add_to_list_widget_test.dart`, and synced `CHANGELOG.md` and `docs/FEATURES.md`.

## Files

- `CHANGELOG.md`
- `docs/FEATURES.md`
- `docs/changes/2026-12-05-ux-phase-2-cards-pricing-search-polish.md`
- `lib/features/catalog/presentation/pages/catalog_page.dart`
- `lib/features/catalog/presentation/widgets/quick_add_to_list_bottom_sheet.dart`
- `lib/features/purchase_list/presentation/pages/purchase_list_editor_page.dart`
- `lib/features/purchase_list/presentation/utils/price_input_utils.dart`
- `lib/features/purchase_list/presentation/widgets/add_item_bottom_sheet.dart`
- `lib/features/purchase_list/presentation/widgets/purchase_list_card.dart`
- `lib/features/purchase_list/presentation/widgets/quantity_update_bottom_sheet.dart`
- `lib/features/reports/presentation/widgets/spending_summary_cards.dart`
- `lib/features/schedule/presentation/pages/schedule_detail_page.dart`
- `lib/features/schedule/presentation/widgets/schedule_card.dart`
- `lib/features/shared/presentation/utils/catalog_search_utils.dart`
- `lib/features/shared/presentation/widgets/app_filter_chip_bar.dart`
- `lib/features/shared/presentation/widgets/app_progress_bar.dart`
- `lib/features/shared/presentation/widgets/total_price_hint_banner.dart`
- `test/features/catalog/presentation/quick_add_to_list_widget_test.dart`
- `test/features/purchase_list/presentation/bottom_sheet_and_completion_widget_test.dart`
- `test/features/shared/presentation/app_progress_bar_and_filter_chip_test.dart`

## Verification

- `dart format --output=none --set-exit-if-changed .` — Passed (`Formatted 182 files (0 changed) in 3.06 seconds.`).
- `flutter analyze --no-fatal-infos --no-fatal-warnings` — Passed (exit code 0; 0 errors, 33 pre-existing info/experimental-annotation notices).
- `flutter test` — Passed (`135/135` tests passed in 9s).
- `grep -rn "package:flutter/material.dart\|package:flutter/cupertino.dart\|UnimplementedError" lib/ test/` — Passed (0 `UnimplementedError` stubs; only pre-existing `legacy_material_surface.dart` bridge).
- `python3 scripts/validate_change_records.py --require-completed --files docs/changes/2026-12-05-ux-phase-2-cards-pricing-search-polish.md` — Passed (`Successfully validated 1 change record file(s).`).

## Related artifacts

- Plan: UX Phase 2 plan in current session (complements [2026-12-05-v1-2-x-ux-improvements-design](../superpowers/specs/2026-12-05-v1-2-x-ux-improvements-design.md)).
- GitHub Issue: [#51](https://github.com/KayesAshfaQ/grocery_planner_app/issues/51) (closed upon completion).

## Handoff

- **Current status:** Implemented, verified (`135/135` tests passing), living docs updated, and GitHub issue `#51` created and closed.
- **Pending GitHub Project #5 sync:** `gh project item-list 5 --owner KayesAshfaQ` failed with `missing required scopes [read:project]`. Once authenticated with `gh auth refresh -s project,read:project`, add `#51` to Project #5 (`PVT_kwHOAxod_M4BC9SN`) with Status `Done` (`98236657`), Priority `P1` (`0a877460`), and Size `M` (`7515a9f1`).
