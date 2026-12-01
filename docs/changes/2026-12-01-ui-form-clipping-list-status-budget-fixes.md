# Change: UI Fixes for Form Clipping, List Detail Status Actions, and Budget Calculation

- **ID:** `2026-12-01-ui-form-clipping-list-status-budget-fixes`
- **Date:** 2026-12-01
- **Author:** Antigravity, for the project owner
- **Type:** fix
- **Status:** completed

## Reason

Three UI/UX defects were reported in the Shopping List and Bottom Sheet form flows:
1. Floating labels on the first `OutlineInputBorder` `TextFormField` inside `AppBottomSheet.form` (such as `List Name` in `PurchaseListFormBottomSheet`) were clipped at the top by the `ClipRect` + `SingleChildScrollView` viewport.
2. `PurchaseListEditorPage` lacked a live list status pill (`To Buy` / `In Progress` / `Purchased`) and a `Mark Purchased` / `Move to To Buy` action in the detail view.
3. `PurchaseListEditorPage` and `PurchaseListCard` counted unpurchased items' `unitPrice` toward `Spent` and budget utilization, causing budget progress to advance before items were actually purchased.

## Acceptance criteria

- `AppBottomSheet.form` provides sufficient top padding inside `ClipRect` so floating labels on the first form field are never clipped.
- `PurchaseListEditorPage` displays a live 3-state status pill (`To Buy` / `In Progress` / `Purchased`) and an AppBar `PopupMenuButton` with `Mark Purchased` / `Move to To Buy` synced to `PurchaseListBloc` via `AppEventBus`.
- `PurchaseListEditorPage` and `PurchaseListCard` calculate `Spent`, budget progress bar, `% used`, and `left`/`over` strictly from purchased items (`isPurchased == true`), and display `Est.` separately when unpurchased items have a `unitPrice`.
- Widget tests, `dart format`, `flutter analyze`, `flutter test`, and `scripts/validate_change_records.py` pass.

## Implementation Plan

1. **TDD — Failing widget tests:** Add widget tests in `test/features/purchase_list/presentation/bottom_sheet_and_completion_widget_test.dart` covering:
   - `AppBottomSheet.form` top padding clearance inside `ClipRect`.
   - `PurchaseListEditorPage` status pill & `Mark Purchased` / `Move to To Buy` menu toggle.
   - Purchased-only budget calculation and separate `Est.` display in both `PurchaseListEditorPage` and `PurchaseListCard`.
2. **Fix `AppBottomSheet` form clipping:** Add `padding: const EdgeInsets.only(top: 10.0)` to the form `SingleChildScrollView` and adjust title-to-content gap to `8` in form mode.
3. **Add status pill & completion toggle to `PurchaseListEditorPage`:** Add `PopupMenuButton<String>` in `AppBar.actions` dispatching `SetPurchaseListCompletionEvent` with `AppToast` feedback, and render the 3-state status pill in `_SummaryHeaderCard`.
4. **Fix budget & spent calculations:** Update `_SummaryHeaderCard` in `PurchaseListEditorPage` and `PurchaseListCard` to use `purchasedSpent` for budget progress/remaining/over-budget and render `Est.` separately for priced unpurchased items.
5. **Verify & sync:** Run `dart format`, `flutter analyze`, `flutter test`, update `CHANGELOG.md`, and sync GitHub Issue `#46` / Project #5 Kanban card to `Done`.

## Changes

- Updated `lib/features/shared/presentation/widgets/bottom_sheets/app_bottom_sheet.dart`: added `padding: const EdgeInsets.only(top: 10.0)` to the form-mode `SingleChildScrollView` inside `ClipRect` and reduced the title-to-content spacing from `16` to `8` in form mode so floating `OutlineInputBorder` labels are never clipped.
- Updated `lib/features/purchase_list/presentation/pages/purchase_list_editor_page.dart`:
  - Added `PopupMenuButton<String>` in `AppBar.actions` with `Mark Purchased` / `Move to To Buy`, dispatching `SetPurchaseListCompletionEvent` and showing `AppToast` feedback (including empty-list Undo).
  - Added the 3-state status pill (`To Buy` / `In Progress` / `Purchased`) to `_SummaryHeaderCard` alongside the bought count badge.
  - Restricted `Spent`, budget progress bar, `% used`, and `left`/`over` calculations to `isPurchased == true` items, and added a secondary `Est. total:` line when unpurchased items have a `unitPrice`.
- Updated `lib/features/purchase_list/presentation/widgets/purchase_list_card.dart`: restricted `budgetRatio` and over-budget calculations to `purchasedSpent` (`isPurchased == true`), and rendered `Est. <amount>` in subtle text when `purchasedSpent == 0` and unpurchased items have prices.
- Added 4 widget tests in `test/features/purchase_list/presentation/bottom_sheet_and_completion_widget_test.dart` covering all three fixes.
- Updated `CHANGELOG.md` under `## [Unreleased]` (`### Fixed`).

## Files

- `docs/changes/2026-12-01-ui-form-clipping-list-status-budget-fixes.md`
- `lib/features/shared/presentation/widgets/bottom_sheets/app_bottom_sheet.dart`
- `lib/features/purchase_list/presentation/pages/purchase_list_editor_page.dart`
- `lib/features/purchase_list/presentation/widgets/purchase_list_card.dart`
- `test/features/purchase_list/presentation/bottom_sheet_and_completion_widget_test.dart`
- `CHANGELOG.md`

## Verification

- `dart format --output=none --set-exit-if-changed .` — Passed (after formatting `purchase_list_editor_page.dart` and `bottom_sheet_and_completion_widget_test.dart`).
- `flutter analyze --no-fatal-infos --no-fatal-warnings` — Passed (exit 0; 33 pre-existing info/warning notices, 0 errors).
- `flutter test` — Passed (108/108 tests passed).
- `python3 scripts/validate_change_records.py --all --require-completed` — Passed (verified below).

## Related artifacts

- GitHub Issue: [#46](https://github.com/KayesAshfaQ/grocery_planner_app/issues/46)
- GitHub Project #5 Kanban Card: `PVTI_lAHOAxod_M4BC9SNzhNXo7c` (Status: `Done`)

## Handoff

- All fixes are implemented, formatted, analyzed, and verified with 108/108 passing tests. Changes remain uncommitted in the working tree for user review.
