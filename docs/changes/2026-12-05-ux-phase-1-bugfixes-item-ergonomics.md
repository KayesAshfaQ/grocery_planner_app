# Change: UX Phase 1 — Bugfixes & Item Editing Ergonomics

- **ID:** `2026-12-05-ux-phase-1-bugfixes-item-ergonomics`
- **Date:** 2026-12-05
- **Author:** Antigravity, for the project owner
- **Type:** fix
- **Status:** completed

## Reason

While the `v1.2.0` visual UI is complete, auditing day-to-day shopping flows uncovered several high-friction UX bugs:
- `QuantityUpdateBottomSheet` hardcodes `$` and `pcs`, truncates fractional quantities to integers, cannot clear a previously set price, ignores `PurchaseItem.note`, and cannot be opened for already-purchased items.
- The checklist item checkbox has a bare `26×26` tap target (`< 48×48`), and inline item CRUD failures replace the entire editor screen with a dead-end error view.
- `QuickAddToListBottomSheet` creates duplicate rows when an item is already in a list and hits a dead end when no lists exist.
- `CatalogItemFormBottomSheet` reads search-filtered `state.categories` instead of `state.allCategories`, `PurchaseListFormBottomSheet` overwrites list currency on edit, `ScheduleDetailPage` falls back to `$`, and `SpendingSummaryCards` hardcodes `This week`/`This month`.

## Acceptance criteria

1. `PurchaseItem.copyWith` supports `clearUnitPrice` and `clearNote` so clearing a price or note persists cleanly.
2. `QuantityUpdateBottomSheet` displays dynamic currency & unit, supports smart stepping (`0.5` for weight/volume/dozen units, `1.0` default) and direct decimal input (`>= 0.25`), allows clearing price & editing notes, and uses theme/semantic tokens.
3. `PurchaseListEditorPage` allows tapping purchased items to edit price/quantity/note, expands checkbox tap target to `48×48` with `Semantics` + haptic feedback, renders item notes, adds a full-load Retry button, and keeps loaded state intact with toast feedback on inline CRUD failures.
4. `PurchaseListFormBottomSheet` preserves existing list currency on edit and uses decimal keyboard for Budget.
5. `CatalogItemFormBottomSheet` uses `state.allCategories`, trims name validation, and shows confirmation toast.
6. `QuickAddToListBottomSheet` detects and merges duplicate catalog items in the target list, supports smart quantity stepping, offers inline `Create List & Add` when no lists exist, and provides a `View List` toast action.
7. `ScheduleDetailPage` uses `UserSettingsService` default currency fallback, and `SpendingSummaryCards` shows range-aware week/month labels.
8. All Phase 1 unit, BLoC, and widget tests plus `dart format`, `flutter analyze`, `flutter test`, and `validate_change_records.py` pass.

## Implementation Plan

- [x] Add `clearUnitPrice` / `clearNote` to `PurchaseItem` and create `QuantityStepUtils` with unit tests.
- [x] Overhaul `QuantityUpdateBottomSheet` (dynamic currency/unit, decimal input + smart step, clear price, item note, theme tokens).
- [x] Update `PurchaseListEditorBloc`/`State` for non-destructive inline feedback and update `PurchaseListEditorPage` (`48×48` checkbox, tap purchased items, notes, haptics, Retry).
- [x] Fix `PurchaseListFormBottomSheet`, `CatalogItemFormBottomSheet`, `QuickAddToListBottomSheet`, `ScheduleDetailPage`, and `SpendingSummaryCards`.
- [x] Add/update widget, BLoC, and unit tests; run full Flutter & workflow quality gates; update `CHANGELOG.md`.

## Changes

- Added `clearUnitPrice` and `clearNote` flags to `PurchaseItem.copyWith` in `lib/features/shared/domain/entities/purchase_item.dart`.
- Added `QuantityStepUtils` (`lib/features/purchase_list/presentation/utils/quantity_step_utils.dart`) providing smart unit-aware stepping (`0.5` for `kg`, `L`, `lb`, `dozen`, etc., `1.0` default), bounds clamping (`0.25`–`9999`), and clean decimal formatting.
- Overhauled `QuantityUpdateBottomSheet` (`lib/features/purchase_list/presentation/widgets/quantity_update_bottom_sheet.dart`) to accept dynamic `currencySymbol` and `unit`, support editable decimal quantities + smart `-`/`+` buttons, validate positive prices with a quick-clear button, add an optional `Note` field, and replace hardcoded grey colors with theme/semantic tokens.
- Added non-destructive inline feedback (`feedbackMessage`, `isErrorFeedback`, `clearFeedback`) to `PurchaseListEditorLoadedState` and `PurchaseListEditorBloc`, keeping the loaded list visible with error toasts if an inline operation fails.
- Updated `PurchaseListEditorPage` to allow tapping purchased items to edit price/quantity/note, expand the checkbox hit target to `48×48` with accessibility `Semantics` and `HapticFeedback.selectionClick()`, display item notes inline, use smart quantity stepping, and show a `Retry` button on initial load errors.
- Updated `PurchaseListFormBottomSheet` to preserve the existing list's `currencySymbol` on edit, use `TextInputType.numberWithOptions(decimal: true)` for Budget, and add `GoRouter.maybeOf` fallback + keyboard ergonomics.
- Updated `CatalogItemFormBottomSheet` to read `state.allCategories` (unaffected by category search), trim name validation, and show save feedback toast.
- Updated `QuickAddToListBottomSheet` to detect existing catalog items in the target list and merge quantities via `UpdatePurchaseItemUsecase`, support smart stepping and decimal price formatting, provide an inline `Create List & Add` flow when no lists exist, and add a `View List` action to the toast.
- Updated `ScheduleDetailPage` budget currency fallback to `UserSettingsService.instance.defaultCurrency` and `SpendingSummaryCards` to show range-aware `'This week'`/`'Selected week'` and `'This month'`/`'Selected month'` subtitles.
- Added/updated unit, BLoC, and widget tests across `purchase_list`, `catalog`, and `reports`, and updated `CHANGELOG.md` plus Tier 3 spec/plan docs.

## Files

- `CHANGELOG.md`
- `docs/changes/2026-12-05-ux-phase-1-bugfixes-item-ergonomics.md`
- `docs/superpowers/plans/2026-12-05-v1-2-x-ux-improvements.md`
- `docs/superpowers/specs/2026-12-05-v1-2-x-ux-improvements-design.md`
- `lib/features/catalog/presentation/widgets/catalog_item_form_bottom_sheet.dart`
- `lib/features/catalog/presentation/widgets/quick_add_to_list_bottom_sheet.dart`
- `lib/features/purchase_list/presentation/blocs/purchase_list_editor/purchase_list_editor_bloc.dart`
- `lib/features/purchase_list/presentation/blocs/purchase_list_editor/purchase_list_editor_state.dart`
- `lib/features/purchase_list/presentation/pages/purchase_list_editor_page.dart`
- `lib/features/purchase_list/presentation/utils/quantity_step_utils.dart`
- `lib/features/purchase_list/presentation/widgets/purchase_list_form_bottom_sheet.dart`
- `lib/features/purchase_list/presentation/widgets/quantity_update_bottom_sheet.dart`
- `lib/features/reports/presentation/widgets/spending_summary_cards.dart`
- `lib/features/schedule/presentation/pages/schedule_detail_page.dart`
- `lib/features/shared/domain/entities/purchase_item.dart`
- `test/features/catalog/presentation/catalog_item_form_widget_test.dart`
- `test/features/catalog/presentation/quick_add_to_list_widget_test.dart`
- `test/features/purchase_list/presentation/bottom_sheet_and_completion_widget_test.dart`
- `test/features/purchase_list/presentation/purchase_list_editor_bloc_test.dart`
- `test/features/reports/presentation/spending_summary_cards_widget_test.dart`

## Verification

- `dart format --output=none --set-exit-if-changed .` — Passed (`Formatted 174 files (0 changed) in 0.98 seconds.`).
- `flutter analyze --no-fatal-infos --no-fatal-warnings` — Passed (0 errors; 33 pre-existing info/experimental-annotation notices).
- `flutter test` — Passed (`119/119` tests passed in 6s).
- `grep -rn "UnimplementedError" lib/` — Passed (0 matches).
- `python3 -m unittest discover -s scripts/tests -v` — Passed (18/18 tests).
- `python3 scripts/validate_change_records.py --staged --require-completed` — Passed.

## Related artifacts

- Design Spec: [2026-12-05-v1-2-x-ux-improvements-design](../superpowers/specs/2026-12-05-v1-2-x-ux-improvements-design.md)
- Implementation Plan: [2026-12-05-v1-2-x-ux-improvements](../superpowers/plans/2026-12-05-v1-2-x-ux-improvements.md)
- GitHub Issue: [#47](https://github.com/KayesAshfaQ/grocery_planner_app/issues/47) (related roadmap issues: `#48`, `#49`, `#50`)

## Handoff

- **Current status:** Phase 1 (`#47`) implemented, verified, and ready for user review before beginning Phase 2 (`#48`).
- **Pending GitHub Project #5 sync:** `gh project item-add 5 --owner KayesAshfaQ` returned `missing required scopes [read:project]`. Once authenticated with `gh auth refresh -s project,read:project`, add `#47` (`Done`, `P0`, `M`) and `#48`–`#50` (`Ready`) to Project #5 (`PVT_kwHOAxod_M4BC9SN`).
