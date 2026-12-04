# Grocery Planner App (`v1.2.x`) — Phased UX Improvements Design Specification

- **Date:** 2026-12-05
- **Owner:** KayesAshfaQ (authored with Antigravity)
- **Status:** Approved (2026-12-05)
- **Plan:** [2026-12-05-v1-2-x-ux-improvements](../plans/2026-12-05-v1-2-x-ux-improvements.md)
- **GitHub Issues / Project #5:** `#47` (Phase 1), `#48` (Phase 2), `#49` (Phase 3), `#50` (Phase 4) — [Project #5](https://github.com/users/KayesAshfaQ/projects/5)
- **Change Records:**
  - Phase 1: [2026-12-05-ux-phase-1-bugfixes-item-ergonomics](../../changes/2026-12-05-ux-phase-1-bugfixes-item-ergonomics.md)

## Purpose & Decisions

While the visual design of `v1.2.0` (Fresh Emerald Material 3 palette, `Poppins`, Light/Dark parity, shared UI kit) is already well-aligned with the product direction, an end-to-end UX audit across `Lists`, `Catalog`, `Schedule`, `Reports`, and `Settings` identified actionable usability gaps: hardcoded currencies/units, missing fractional quantity support, small one-handed tap targets, duplicate quick-add rows, cross-tab friction, missing list reuse/bulk actions, and optimistic toast feedback.

This initiative delivers a **4-phase sequential UX polish** (`v1.2.x`) while preserving the current visual UI and requiring **zero Floor SQLite database migrations**.

### Approved Design Decisions (`/grill-me`, 2026-12-05)

1. **Sequential Pacing:** Execute Phases 1–4 sequentially, reviewing and verifying each phase before proceeding to the next.
2. **Post-Create Navigation (Phase 2):** Immediately open newly created shopping lists in `PurchaseListEditorPage`.
3. **Duplicate List "Shop Again" (Phase 2):** Preserve quantities, notes, and previous unit prices as estimates, reset all items to unchecked (`isPurchased = false`, `purchasedAt = null`), and open a pre-filled name/budget sheet so the user can rename or adjust before saving.
4. **Last-Paid Price Assist (Phase 2):** Show a 1-tap `"Last paid: <currency><amount>"` suggestion chip inside `QuantityUpdateBottomSheet` and `QuickAddToListBottomSheet` backed by `price_history`.
5. **Fractional Quantities (Phase 1):** Use a smart unit step (`0.5` for weight/volume/dozen units such as `kg`, `L`, `litre`, `lb`, `dozen`; `1.0` for count units such as `pcs`, `pack`) on `-`/`+` buttons, plus an editable decimal quantity field (`>= 0.25`) in `QuantityUpdateBottomSheet`.
6. **Inline Custom / New Catalog Item (Phase 2):** Offer both inline options in `AddItemBottomSheet`: primary `"+ Save '<query>' to Catalog & Add"` (pre-tagged with the active category chip) and secondary `"Add once to this list only"`.
7. **CatalogItemCard Tap vs Cart Button (Phase 3):** Tapping the card body opens `CatalogItemFormBottomSheet.showEdit`; tapping the dedicated cart icon button opens `QuickAddToListBottomSheet`.
8. **Schedule Calendar ↔ Tab Sync (Phase 3):** Display counts on both tabs (`Upcoming (N)` / `Completed (M)`) and automatically switch to the tab that has trips on the tapped calendar date when the current tab has none.
9. **Reports Period Navigation & Delta (Phase 4):** Disable the `Next` period chevron when already viewing the current week/month, and show a `+/-X% vs previous period` badge on the `Total Spent` KPI card.
10. **Governance & Tracking:** Track each phase as its own GitHub Issue (`#47`–`#50`) on Project #5, with 1 change record and 1 clean commit per phase.

## Scope & Non-Goals

### In Scope
- **Phase 1 (`#47`):** UX bugfixes & item editing ergonomics (`PurchaseItem.copyWith` clear flags, `QuantityUpdateBottomSheet` overhaul, `48×48` checkbox hit area, edit purchased items, inline note display, non-destructive inline editor errors + full-load Retry, list edit currency preservation, `CatalogItemFormBottomSheet` `allCategories` fix, `QuickAddToListBottomSheet` duplicate merge & inline Create List & Add, `ScheduleDetailPage` currency fallback, `SpendingSummaryCards` range-aware subtitle).
- **Phase 2 (`#48`):** Core shopping flow boosters (inline custom/catalog creation in `AddItemBottomSheet`, `+1` on already-in-list rows, 1-tap last-paid price chip, Duplicate List "Shop Again", in-editor list edit/schedule/bulk actions/filter chips, post-create immediate navigation, Lists search/sort, universal Undo toast).
- **Phase 3 (`#49`):** Catalog, Categories & Schedule ergonomics (card tap edit vs cart quick-add, tap category card to filter Items, pre-selected category on Add Item, quick unit chips, category delete item-count warning, empty search Clear & Retry buttons, calendar selected-day pre-fill, `Upcoming (N)`/`Completed (M)` auto-switch, visible `ScheduleCard` menu, remove duplicate detail buttons, notifications-paused warning banner).
- **Phase 4 (`#50`):** Reports analytics polish & cross-app consistency (previous-period spending delta, disabled `Next` chevron on current period, searchable `PriceTrendChartCard` item picker, single-point helper caption, `RefreshIndicator` parity, BLoC-driven feedback toasts after persistence, `CategoryFormBottomSheet` & `SettingsActionButton` polish).

### Non-Goals
- No visual redesign of colors, typography, card radii, or bottom navigation shell.
- No Floor schema changes or `Migration(3, 4)` (Recipes/Meal Planning remains Sprint 4).
- No localization (`EN`/`BN`), barcode scanner, PDF export, or cloud sync (Sprints 5–6).

## Architecture & Data / Schema Impact

- **Database Impact:** **None.** `AppDatabase` remains at version 3. `PurchaseItem.note`, `PurchaseItem.quantity` (`double`), `price_history`, `purchase_schedules`, and `UserSettings` already exist in v3.
- **Clean Architecture Boundaries:**
  - `domain/`: Pure `PurchaseItem.copyWith` clear flags (`Phase 1`), consolidated repository/usecase methods (`duplicate` on `AddPurchaseListUsecase`, `getLatestPriceForCatalogItem` on `GetPriceTrendUsecase` in `Phase 2`), and `previousPeriodSpent` on `SpendingReport` (`Phase 4`).
  - `presentation/`: State/BLoC inline error feedback (`feedbackMessage`/`isErrorFeedback`) avoiding destructive `LoadingState`/`ErrorState` replacements on inline CRUD; `AppEventBus` subscriptions remain cancelled in `close()`.
  - `material_ui`: All UI files strictly import `package:material_ui/material_ui.dart`.

## UI / Research References

- Existing shared kit: `AppBottomSheet`, `AppSearchBar`, `AppFilterChipBar`, `AppKpiCard`, `AppSectionHeader`, `AppEmptyState`, `AppToast`.
- Reference pattern for non-destructive inline feedback: `ScheduleBloc` / `ScheduleLoadedState` (`feedbackMessage`, `isErrorFeedback`).

## Decision History

| Date | Decision | Rationale |
|---|---|---|
| 2026-12-05 | 4-phase sequential execution with per-phase check-in | Keeps diffs focused, independently testable, and easy to review. |
| 2026-12-05 | Smart quantity step (`0.5` for weight/volume/dozen, `1.0` otherwise) + decimal input (`>= 0.25`) | Eliminates tedious `0.5 kg` / `1.5 L` input while keeping count items integer-friendly. |
| 2026-12-05 | Separate `CatalogItemCard` tap (Edit) from cart icon (Quick Add) in Phase 3 | Removes redundant dual-trigger confusion and makes item editing discoverable. |
| 2026-12-05 | Auto-switch Schedule tab when calendar date has trips only in the other tab | Prevents confusing empty-list states when tapping marked calendar dates. |

## Acceptance Criteria

1. All 4 phases pass `dart format --output=none --set-exit-if-changed .`, `flutter analyze --no-fatal-infos --no-fatal-warnings`, `flutter test`, and `grep -rn "UnimplementedError" lib/` (zero matches).
2. Zero Floor database migrations or `app_database.g.dart` modifications are introduced.
3. Every phase is documented in its own `docs/changes/2026-12-05-*.md` record passing `python3 scripts/validate_change_records.py --staged --require-completed`, linked to its GitHub Issue (`#47`–`#50`), with living docs (`CHANGELOG.md`, `docs/FEATURES.md`) kept in sync.
