# Change: Catalog UX Overhaul, Rich Product Visuals & App-Wide Spacing System

- **ID:** `2026-12-06-catalog-ui-and-spacing-system`
- **Date:** 2026-12-06
- **Author:** Antigravity, for the project owner
- **Type:** feature
- **Status:** completed

## Reason

Six UI/UX pain points were identified across the Catalog, Category, Quick Add, and shared presentation layers:
1. `CatalogPage` swapped `Items` and `Categories` without swipe navigation (`PageView`) and duplicated search bars per tab.
2. Searching on one tab did not surface results on the other tab or auto-select an unambiguously matched category (e.g. searching `"apple"` should auto-select `Fruits` on `Items` and show `Fruits` on `Categories`).
3. Catalog items lacked individual colorful product visuals, and the icon picker relied on a monochrome `flutter_iconpicker` modal without curated grocery/shopping visuals.
4. `CatalogItemFormBottomSheet` accumulated `32px` of stacked margin above its plain `DropdownButtonFormField<Category>`.
5. `QuickAddToListBottomSheet`'s `"Target Shopping List"` floating label clipped against `AppBottomSheet`'s `ClipRect`.
6. UI components across `lib/` hardcoded ~333 inconsistent spacing literals (`4..96`) instead of reusable spacing tokens.

## Acceptance criteria

- Reusable `AppSpacing` (`xxs`..`xxl` on a 4px grid), `AppGap`, and `AppEdgeInsets` tokens exist in `lib/config/theme/app_spacing.dart` and replace hardcoded spacing across `lib/config/theme/` and `lib/features/`.
- `QuickAddToListBottomSheet` renders the `"Target Shopping List"` floating label without top clipping.
- `CatalogItemFormBottomSheet` uses compact `8px` label spacing and a modern searchable `CategoryPickerBottomSheet` with tinted icon/emoji badges and checkmarks.
- `ProductVisualUtils`, `AppVisualAvatar`, and `ProductVisualPickerBottomSheet` provide colorful grocery emojis, curated + Line Awesome vector icons, optional image URLs, subtle micro-animations, name-based auto-suggestions, and one-time non-destructive backfill for seeded items.
- `CatalogPage` uses a shared top `AppSearchBar` above `SegmentedButton (Items | Categories)` (with live match counts while searching) and a synced swipeable `PageView`, auto-selecting single-category matches and preserving `All` with highlighted chips for multi-category queries.
- `dart format --output=none --set-exit-if-changed .`, `flutter analyze --no-fatal-infos --no-fatal-warnings`, `flutter test`, and `python3 scripts/validate_change_records.py` pass.

## Changes

- **Phase 0 (Tier 3 Governance):** Created `docs/superpowers/specs/2026-12-06-catalog-ui-and-spacing-system-design.md`, `docs/superpowers/plans/2026-12-06-catalog-ui-and-spacing-system.md`, and this change record.
- **Phase 1 (`AppSpacing` Design Tokens):** Added `lib/config/theme/app_spacing.dart` (`AppSpacing`, `AppGap`, `AppEdgeInsets`) on a 4px baseline grid (`xxs=2`, `xs=4`, `sm=8`, `md=12`, `lg=16`, `xl=24`, `xxl=32`, plus semantic layout constants and presets) and migrated `AppTheme` and `test/config/theme/app_theme_test.dart`.
- **Phase 2 (Quick Add Clipping Fix):** Added `AppEdgeInsets.sheetScrollTop` (`12dp` top clearance) inside `QuickAddToListBottomSheet` and `QuantityUpdateBottomSheet`, migrated `AppBottomSheet` to `AppSpacing`, and added a layout clipping regression test in `test/features/catalog/presentation/quick_add_to_list_widget_test.dart`.
- **Phase 3 (Rich Product Visuals, Animated Avatar, Picker & Seed Backfill):**
  - Extended `CategoryIconUtils` to index curated Material `IconData` maps in `AppIcons` alongside `AppIcons.lineIcons` (preserving tree-shaking).
  - Created `ProductVisualUtils` (`emoji:<glyph>`, CSV icon, HTTP/HTTPS, file paths, ~110 curated grocery/household emojis across 9 groups, curated grocery vector icons, and `suggestVisualUri`), animated `AppVisualAvatar`, and custom searchable `ProductVisualPickerBottomSheet` (`Products | Icons | URL`).
  - Added distinct product visuals to all 42 `_starterItems` in `CatalogSeedService` plus one-time non-destructive `backfillStarterItemVisualsIfNeeded()` (`catalog_item_visuals_backfilled_v1`).
  - Adopted `AppVisualAvatar` across `CatalogItemCard`, `AppFilterChipBar` (with `avatarWidget` and auto-scroll on selection/highlight updates), `AppSectionHeader` (`leadingWidget`), `AddItemBottomSheet`, and `PurchaseListEditorPage`.
- **Phase 4 (Modern Category Picker & Compact Item Form):** Created `CategoryPickerField` and `CategoryPickerBottomSheet` (`lib/features/shared/presentation/widgets/category_picker_bottom_sheet.dart`) and updated `CatalogItemFormBottomSheet` and `CategoryFormBottomSheet` with compact `8px` label spacing, live animated visual previews, name-based auto-suggestions, and `ProductVisualPickerBottomSheet` integration.
- **Phase 5 (Interactive Catalog `PageView` & Shared Top Smart Search):**
  - Added `SmartSearchResult` and `CatalogSearchUtils.resolveSmartSearch(...)` for cross-tab item & category matching.
  - Updated `CategoriesTabView` (`showSearchBar`, `AutomaticKeepAliveClientMixin`, `overrideFilteredCategories`, `matchedItemCountsByCategoryId` badges, `AppVisualAvatar`, `AppSpacing`).
  - Updated `CatalogPage` with shared top `AppSearchBar`, `SegmentedButton` match counts while searching, bidirectionally synced `PageView`, and single-category auto-selection (`"apple"` -> `Fruits`) with multi-category chip highlighting and clear-to-restore behavior.
- **Phase 6 (App-Wide Spacing Rollout & Living Docs):** Migrated all remaining UI files across `shared/`, `purchase_list/`, `schedule/`, `reports/`, and `settings/` to `AppSpacing` / `AppGap` / `AppEdgeInsets`, and updated `AGENTS.md`, `CHANGELOG.md`, `docs/ARCHITECTURE.md`, and `docs/FEATURES.md`.

## Files

- `AGENTS.md`
- `CHANGELOG.md`
- `docs/ARCHITECTURE.md`
- `docs/FEATURES.md`
- `docs/changes/2026-12-06-catalog-ui-and-spacing-system.md`
- `docs/superpowers/plans/2026-12-06-catalog-ui-and-spacing-system.md`
- `docs/superpowers/specs/2026-12-06-catalog-ui-and-spacing-system-design.md`
- `lib/config/theme/app_spacing.dart`
- `lib/config/theme/app_theme.dart`
- `lib/core/services/catalog_seed_service.dart`
- `lib/features/catalog/presentation/pages/catalog_page.dart`
- `lib/features/catalog/presentation/widgets/catalog_item_card.dart`
- `lib/features/catalog/presentation/widgets/catalog_item_form_bottom_sheet.dart`
- `lib/features/catalog/presentation/widgets/quick_add_to_list_bottom_sheet.dart`
- `lib/features/category/presentation/utils/category_icon_utils.dart`
- `lib/features/category/presentation/widgets/categories_tab_view.dart`
- `lib/features/category/presentation/widgets/category_form_bottom_sheet.dart`
- `lib/features/purchase_list/presentation/pages/purchase_list_editor_page.dart`
- `lib/features/purchase_list/presentation/pages/purchase_list_page.dart`
- `lib/features/purchase_list/presentation/widgets/add_item_bottom_sheet.dart`
- `lib/features/purchase_list/presentation/widgets/purchase_list_card.dart`
- `lib/features/purchase_list/presentation/widgets/quantity_update_bottom_sheet.dart`
- `lib/features/reports/presentation/pages/reports_page.dart`
- `lib/features/reports/presentation/widgets/category_breakdown_chart.dart`
- `lib/features/reports/presentation/widgets/price_trend_chart_card.dart`
- `lib/features/reports/presentation/widgets/spending_bar_chart.dart`
- `lib/features/reports/presentation/widgets/spending_summary_cards.dart`
- `lib/features/schedule/presentation/pages/schedule_detail_page.dart`
- `lib/features/schedule/presentation/pages/schedule_page.dart`
- `lib/features/schedule/presentation/widgets/schedule_card.dart`
- `lib/features/schedule/presentation/widgets/schedule_form_bottom_sheet.dart`
- `lib/features/settings/presentation/pages/settings_page.dart`
- `lib/features/settings/presentation/pages/settings_tab.dart`
- `lib/features/settings/presentation/widgets/settings_bottom_sheet.dart`
- `lib/features/shared/presentation/utils/catalog_search_utils.dart`
- `lib/features/shared/presentation/utils/product_visual_utils.dart`
- `lib/features/shared/presentation/widgets/app_empty_state.dart`
- `lib/features/shared/presentation/widgets/app_filter_chip_bar.dart`
- `lib/features/shared/presentation/widgets/app_kpi_card.dart`
- `lib/features/shared/presentation/widgets/app_search_bar.dart`
- `lib/features/shared/presentation/widgets/app_section_header.dart`
- `lib/features/shared/presentation/widgets/app_visual_avatar.dart`
- `lib/features/shared/presentation/widgets/bottom_sheets/app_bottom_sheet.dart`
- `lib/features/shared/presentation/widgets/category_picker_bottom_sheet.dart`
- `lib/features/shared/presentation/widgets/context_menu.dart`
- `lib/features/shared/presentation/widgets/price_calculator_section.dart`
- `lib/features/shared/presentation/widgets/product_visual_picker_bottom_sheet.dart`
- `lib/features/shared/presentation/widgets/toast/app_toast.dart`
- `lib/features/shared/presentation/widgets/unit_selector_chips.dart`
- `test/config/theme/app_theme_test.dart`
- `test/features/catalog/data/catalog_seed_service_test.dart`
- `test/features/catalog/presentation/catalog_item_form_widget_test.dart`
- `test/features/catalog/presentation/catalog_page_smart_search_test.dart`
- `test/features/catalog/presentation/quick_add_to_list_widget_test.dart`
- `test/features/category/presentation/category_form_widget_test.dart`
- `test/features/shared/presentation/product_visual_picker_widget_test.dart`
- `test/features/shared/presentation/product_visual_utils_test.dart`

## Verification

- `dart format --output=none --set-exit-if-changed .` -> **Passed** (`Formatted 198 files (0 changed)`, exit code 0).
- `flutter analyze --no-fatal-infos --no-fatal-warnings` -> **Passed** (0 errors; 35 pre-existing/info lints, exit code 0).
- `flutter test` -> **Passed** (`180 / 180` tests passed, exit code 0, covering all existing suites plus new tests for `AppSpacing`, `ProductVisualUtils`, `ProductVisualPickerBottomSheet`, `CatalogSeedService` backfill, `QuickAddToListBottomSheet` label clearance, `CatalogItemFormBottomSheet` + `CategoryPickerBottomSheet`, `CategoryFormBottomSheet`, and `CatalogPage` `PageView`/smart search).
- `grep -rn "UnimplementedError" lib/` -> **Passed** (0 matches).
- `grep -rnE "package:flutter/(material|cupertino)\.dart" lib/ | grep -v "legacy_material_surface.dart"` -> **Passed** (0 code imports; only a comment reference in `lib/main.dart`).
- `grep -rnE "SizedBox\((height|width): [0-9]|EdgeInsets\.(all|symmetric|fromLTRB|only)\([0-9]" lib/config lib/features | grep -v "app_spacing.dart"` -> **Passed** (0 matches).
- `python3 scripts/validate_change_records.py --files docs/changes/2026-12-06-catalog-ui-and-spacing-system.md --require-completed` -> **Passed** (run after finalizing this record).

## Related artifacts

- Spec: `docs/superpowers/specs/2026-12-06-catalog-ui-and-spacing-system-design.md`
- Plan: `docs/superpowers/plans/2026-12-06-catalog-ui-and-spacing-system.md`
- GitHub Issue / Project #5: Pending creation & board sync (`https://github.com/users/KayesAshfaQ/projects/5`)

## Handoff

- **Uncommitted workspace note:** All implementation, test, and documentation changes listed under `## Files` are verified and ready to stage and commit with `Change-Record: docs/changes/2026-12-06-catalog-ui-and-spacing-system.md`.
- **Pending GitHub Issue & Project #5 sync:** `gh` CLI was unavailable in the sandbox environment. Create a GitHub Issue for this work on `KayesAshfaQ/grocery_planner_app`, add it to Project #5 (`PVT_kwHOAxod_M4BC9SN`), set `Status` to `Done` (`98236657`), close the issue citing this change record, and add `#<num>` under `## Related artifacts`.
