# PurchaseList Detail UI Alignment & Hero Navigation

- **ID:** `2026-12-05-purchaselist-detail-hero-ui`
- **Date:** 2026-12-05
- **Author:** Antigravity
- **Type:** feature
- **Status:** completed

## Reason

The shopping list detail page (`PurchaseListEditorPage`) used a bespoke `_SummaryHeaderCard` layout that looked visually different from `PurchaseListCard` on `PurchaseListPage`, lacked a Hero transition when opening a list, flashed a loading spinner before showing the list summary, and lacked `Edit List` and `Delete List` actions in its AppBar menu.

## Acceptance criteria

- `PurchaseListCard` supports whole-card `Hero` transitions (`purchase_list_card_<id>`) and optional `showOverflowMenu` so it can serve as both the list card and the detail summary header.
- `PurchaseListPage` passes the tapped `PurchaseList` via `GoRouter` `extra`, and `PurchaseListEditorPage` renders the Hero summary card on frame 1 without a loading-spinner flash.
- `PurchaseListEditorPage` AppBar menu includes `Edit List`, `Mark Purchased` / `Move to To Buy`, and `Delete List` actions with full `PurchaseListEditorBloc` and `AppEventBus` synchronization.
- Unit/BLoC tests, widget tests, `dart format`, `flutter analyze`, and `flutter test` pass.

## Implementation Plan

1. Add `enableHero`, `heroTag`, and `showOverflowMenu` options to `PurchaseListCard` with a `Material(type: MaterialType.transparency)`-wrapped `Hero`.
2. Update `PurchaseListFormBottomSheet.showEdit` to accept an optional `ValueChanged<PurchaseList>? onSubmit` callback so it works from `PurchaseListEditorPage` without requiring `PurchaseListBloc` in context.
3. Add `UpdatePurchaseListMetadataEvent` and `DeletePurchaseListFromEditorEvent` to `PurchaseListEditorBloc` (with `RemovePurchaseListUsecase` wired in `service_locator.dart`).
4. Pass `extra: listItem` from `PurchaseListPage` -> `AppRouter` -> `PurchaseListEditorPage`, replace `_SummaryHeaderCard` with `PurchaseListCard`, render frame-1 summary while loading, and add `Edit List` / `Delete List` AppBar actions.
5. Add BLoC and widget tests for metadata edit, list delete, Hero tag parity, and frame-1 rendering; run quality gates and sync living docs.

## Changes

- Added `enableHero` (default `true`), `heroTag` (default `'purchase_list_card_${purchaseList.id}'`), and `showOverflowMenu` (default `true`) to `PurchaseListCard`, wrapping the card in `Hero` + `Material(type: MaterialType.transparency)`.
- Updated `PurchaseListFormBottomSheet.showEdit` to accept an optional `ValueChanged<PurchaseList>? onSubmit` callback so it can be used from `PurchaseListEditorPage` without requiring `PurchaseListBloc` in context.
- Added `UpdatePurchaseListMetadataEvent`, `DeletePurchaseListFromEditorEvent`, and `PurchaseListDeletedState` to `PurchaseListEditorBloc` (with `RemovePurchaseListUsecase` wired in `service_locator.dart` and `PurchaseListBloc` listening for both events on `AppEventBus`).
- Passed `extra: listItem` from `PurchaseListPage` through `AppRouter` to `PurchaseListEditorPage` (`initialList`), replaced `_SummaryHeaderCard` with `PurchaseListCard(showOverflowMenu: false, enableHero: true)`, rendered the Hero summary card on frame 1 while loading, and added `Edit List` and `Delete List` actions to the AppBar menu.
- Added BLoC tests (`purchase_list_editor_bloc_test.dart`), Hero navigation widget tests (`purchase_list_hero_navigation_test.dart`), and updated `bottom_sheet_and_completion_widget_test.dart` assertions to match `PurchaseListCard`.
- Synced `CHANGELOG.md` and `docs/FEATURES.md`.

## Files

- `docs/changes/2026-12-05-purchaselist-detail-hero-ui.md`
- `lib/features/purchase_list/presentation/widgets/purchase_list_card.dart`
- `lib/features/purchase_list/presentation/widgets/purchase_list_form_bottom_sheet.dart`
- `lib/features/purchase_list/presentation/blocs/purchase_list/purchase_list_bloc.dart`
- `lib/features/purchase_list/presentation/blocs/purchase_list_editor/purchase_list_editor_event.dart`
- `lib/features/purchase_list/presentation/blocs/purchase_list_editor/purchase_list_editor_state.dart`
- `lib/features/purchase_list/presentation/blocs/purchase_list_editor/purchase_list_editor_bloc.dart`
- `lib/core/di/service_locator.dart`
- `lib/features/purchase_list/presentation/pages/purchase_list_page.dart`
- `lib/config/routes/app_router.dart`
- `lib/features/purchase_list/presentation/pages/purchase_list_editor_page.dart`
- `test/features/purchase_list/presentation/purchase_list_editor_bloc_test.dart`
- `test/features/purchase_list/presentation/purchase_list_hero_navigation_test.dart`
- `test/features/purchase_list/presentation/bottom_sheet_and_completion_widget_test.dart`
- `CHANGELOG.md`
- `docs/FEATURES.md`

## Verification

- `dart format --output=none --set-exit-if-changed .` — passed (187 files checked, 0 changed).
- `flutter analyze --no-fatal-infos --no-fatal-warnings` — passed (exit code 0; 0 errors).
- `flutter test` — passed (`+158: All tests passed!`).
- `python3 scripts/validate_change_records.py --files docs/changes/2026-12-05-purchaselist-detail-hero-ui.md --require-completed` — passed.

## Related artifacts

- Approved implementation plan: `implementation_plan.md` (conversation artifact)
- GitHub Project #5 Kanban: pending sync (sandboxed/offline session; document in Handoff if not synced)

## Handoff

- All code, tests, change record, and living docs are complete and verified locally.
- Pending GitHub Project #5 Kanban sync (create/link issue and move card to `Done`) when connected to GitHub.
- Stage and commit with `Change-Record: docs/changes/2026-12-05-purchaselist-detail-hero-ui.md` when ready.
