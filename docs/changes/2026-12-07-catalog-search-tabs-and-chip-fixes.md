# Change: Catalog Search Precision, Chip Scroll Retention & Default TabBar

- **ID:** `2026-12-07-catalog-search-tabs-and-chip-fixes`
- **Date:** 2026-12-07
- **Author:** Antigravity, for the project owner
- **Type:** fix
- **Status:** completed

## Reason

After testing the Catalog overhaul on device, four UX regressions/rough edges surfaced:
1. Searching `"oil"` matched mid-word substrings (`"Broiler Chicken"`) and pulled unrelated items from the `"Lentils & Oil"` category (`"Masoor Dal"`, `"Moong Dal"`), and `CatalogLoaded.catalogs` / `CatalogItemCard` lacked defensive deduplication and stable item keys.
2. Searching automatically changed the selected category chip, whereas users expect their current selection to stay intact with the top suggested category highlighted immediately beside it.
3. Without search active, selecting a category chip near the right end of `AppFilterChipBar` reset the horizontal scroll offset to `0.0`, pushing the tapped chip out of the viewport.
4. `CatalogPage` used `SegmentedButton` + `PageView` instead of the default Material 3 `TabBar` + `TabBarView` pattern used on `SchedulePage`.

## Acceptance criteria

- `CatalogSearchUtils.filterCatalogItems` deduplicates items and prioritizes word-prefix item/unit matches before category-name and substring fallbacks (e.g., `"oil"` returns `Mustard Oil` / `Soybean Oil` only, excluding `Broiler Chicken`, `Masoor Dal`, and `Moong Dal`).
- `CatalogPage` uses Material 3 `TabBar` + `TabBarView` with `TabController`, keeps the shared top `AppSearchBar` and live tab counts, and never auto-selects a category chip during search (only highlights & promotes top suggested category chips beside the selected chip).
- `AppFilterChipBar` preserves its horizontal scroll position when selecting chips without active search highlights so chips at the far right remain visible in the viewport.
- `dart format --output=none --set-exit-if-changed .`, `flutter analyze --no-fatal-infos --no-fatal-warnings`, `flutter test`, and `python3 scripts/validate_change_records.py` pass cleanly.

## Implementation Plan

1. **Step 1 (Change Record):** Initialize `docs/changes/2026-12-07-catalog-search-tabs-and-chip-fixes.md`.
2. **Step 2 (TDD Search & State):** Add tiered word-prefix + deduplicated `CatalogSearchUtils.filterCatalogItems`, align `resolveSmartSearch` & `findMatchingCategoryIds`, and delegate `CatalogLoaded.catalogs` to `CatalogSearchUtils.filterCatalogItems`.
3. **Step 3 (Chip Scroll Fix):** Update `AppFilterChipBar.didUpdateWidget` so scroll-to-zero only runs when `highlightedValues.isNotEmpty`, and key each `FilterChip` with `ValueKey<T>(item.value)`.
4. **Step 4 (Default `TabBar` & Highlight-Only Search):** Switch `CatalogPage` from `SegmentedButton` + `PageView` to `TabBar` + `TabBarView`, remove category auto-selection, key `CatalogItemCard`s, and show helpful empty-state guidance when filtering a non-matching category.
5. **Step 5 (Tests, Docs & Gates):** Update `catalog_page_smart_search_test.dart` and `app_progress_bar_and_filter_chip_test.dart`, sync `CHANGELOG.md` and `docs/FEATURES.md`, finalize this record, and run all quality gates.

## Changes

- **Deduplicated Word-Prefix Search (`CatalogSearchUtils` & `CatalogLoaded`):** Added `CatalogSearchUtils.deduplicateItems` and `CatalogSearchUtils.filterCatalogItems` with 3-tier matching (Tier 1: item name/unit word-prefix; Tier 2: category-name word-prefix fallback; Tier 3: substring fallback), aligned `resolveSmartSearch` (ranking suggested categories by match count) and `findMatchingCategoryIds`, and delegated `CatalogLoaded.catalogs` to `CatalogSearchUtils.filterCatalogItems`.
- **Chip Scroll Retention (`AppFilterChipBar`):** Updated `didUpdateWidget` to only scroll back to `0.0` when `positionHighlightedAfterSelected` is active with non-empty `highlightedValues`, and added `ValueKey<T>(item.value)` to each `FilterChip`.
- **Default `TabBar` + `TabBarView` & Highlight-Only Search (`CatalogPage`):** Replaced `SegmentedButton` + `PageView` with `TabBar` (`dividerColor: semantic.cardBorder`) + `TabBarView` backed by `TabController`, removed category auto-selection in `_onSharedSearchChanged`, added `ValueKey` on `CatalogItemCard`, added `AppSpacing.sm` vertical padding around the chip bar, and surfaced cross-category empty-state guidance when another category has matches.
- **Tests & Living Docs:** Updated `test/features/catalog/presentation/catalog_page_smart_search_test.dart` (TabBar/TabBarView sync, highlight-only `"apple"`, `"oil"` precision & deduplication, `"fruits"` fallback), added far-right scroll retention test in `test/features/shared/presentation/app_progress_bar_and_filter_chip_test.dart`, and synced `CHANGELOG.md` and `docs/FEATURES.md`.

## Files

- `CHANGELOG.md`
- `docs/FEATURES.md`
- `docs/changes/2026-12-07-catalog-search-tabs-and-chip-fixes.md`
- `lib/features/catalog/presentation/blocs/catalog_bloc.dart`
- `lib/features/catalog/presentation/blocs/catalog_state.dart`
- `lib/features/catalog/presentation/pages/catalog_page.dart`
- `lib/features/shared/presentation/utils/catalog_search_utils.dart`
- `lib/features/shared/presentation/widgets/app_filter_chip_bar.dart`
- `test/features/catalog/presentation/catalog_page_smart_search_test.dart`
- `test/features/shared/presentation/app_progress_bar_and_filter_chip_test.dart`

## Verification

- `dart format --output=none --set-exit-if-changed .` -> **Passed** (`Formatted 198 files (0 changed)`, exit code 0).
- `flutter analyze --no-fatal-infos --no-fatal-warnings` -> **Passed** (0 errors; pre-existing/info lints only, exit code 0).
- `flutter test` -> **Passed** (`182 / 182` tests passed, exit code 0, including updated `catalog_page_smart_search_test.dart` and `app_progress_bar_and_filter_chip_test.dart`).
- `python3 scripts/validate_change_records.py --files docs/changes/2026-12-07-catalog-search-tabs-and-chip-fixes.md --require-completed` -> **Passed**.

## Related artifacts

- Prior change: `docs/changes/2026-12-06-catalog-ui-and-spacing-system.md`
- GitHub Issue / Project #5: Pending creation & board sync (`https://github.com/users/KayesAshfaQ/projects/5`)

## Handoff

- **Uncommitted workspace note:** All implementation, test, and documentation changes are verified in the working tree alongside prior uncommitted changes tracked by `docs/changes/2026-12-06-catalog-ui-and-spacing-system.md`. Commit with `Change-Record: docs/changes/2026-12-07-catalog-search-tabs-and-chip-fixes.md` (and `2026-12-06-catalog-ui-and-spacing-system.md` if committing together).
- **Pending GitHub Issue & Project #5 sync:** `gh` CLI is unavailable in the sandbox environment. Create/link the tracking issue on `KayesAshfaQ/grocery_planner_app`, move the Project #5 card to `Done`, and cite `#<num>` under `## Related artifacts`.
