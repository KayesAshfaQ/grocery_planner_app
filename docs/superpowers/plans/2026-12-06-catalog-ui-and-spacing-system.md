# Catalog UX Overhaul, Rich Product Visuals & App-Wide Spacing System — Implementation Plan

- **Date:** 2026-12-06
- **Spec:** [2026-12-06-catalog-ui-and-spacing-system-design](../specs/2026-12-06-catalog-ui-and-spacing-system-design.md)
- **Change Record:** [2026-12-06-catalog-ui-and-spacing-system](../../changes/2026-12-06-catalog-ui-and-spacing-system.md)
- **GitHub Issue / Project #5:** Pending creation & board sync (`gh` CLI unavailable in sandbox; see change record `## Handoff`)

## Phased TDD Implementation Steps

### Phase 1: Reusable Spacing Design System (`AppSpacing`)
1. Create `lib/config/theme/app_spacing.dart` (`AppSpacing`, `AppGap`, `AppEdgeInsets`).
2. Update `lib/config/theme/app_theme.dart` to use `AppSpacing` constants.
3. Add `AppSpacing` monotonic 4px-grid and semantic token tests in `test/config/theme/app_theme_test.dart`.

### Phase 2: Quick Add Clipping Fix & Bottom Sheet Consistency
1. Migrate `lib/features/shared/presentation/widgets/bottom_sheets/app_bottom_sheet.dart` to `AppSpacing` / `AppGap` / `AppEdgeInsets`.
2. Add `padding: AppEdgeInsets.sheetScrollTop` to `SingleChildScrollView` in `lib/features/catalog/presentation/widgets/quick_add_to_list_bottom_sheet.dart` and `lib/features/purchase_list/presentation/widgets/quantity_update_bottom_sheet.dart`, and migrate all spacing.
3. Add regression test in `test/features/catalog/presentation/quick_add_to_list_widget_test.dart` verifying top scroll padding prevents label clipping.

### Phase 3: Rich Grocery Visuals, Animated Avatar, Custom Picker & Seed Backfill
1. Update `lib/features/category/presentation/utils/category_icon_utils.dart` to index `AppIcons` Material icon maps alongside `AppIcons.lineIcons`.
2. Create `lib/features/shared/presentation/utils/product_visual_utils.dart` (`ProductVisual` sealed hierarchy, emoji catalog, curated vector icons, `suggestVisualUri`).
3. Create `lib/features/shared/presentation/widgets/app_visual_avatar.dart` (animated `AnimatedSwitcher` avatar supporting emoji/icon/network/file + fallback).
4. Create `lib/features/shared/presentation/widgets/product_visual_picker_bottom_sheet.dart` (custom searchable modal with `Products | Icons | Image URL` tabs and 1-tap suggestion pill).
5. Update `lib/core/services/catalog_seed_service.dart` with distinct `visualUri` on all 42 starter items and idempotent `backfillStarterItemVisualsIfNeeded()`.
6. Update `CatalogItemCard`, `AppFilterChipBar` (`avatarWidget` + auto-scroll `ScrollController`), `PurchaseListEditorPage`, and `AddItemBottomSheet` to render `AppVisualAvatar`.
7. Add/update unit & widget tests in `product_visual_utils_test.dart`, `product_visual_picker_widget_test.dart`, and `catalog_seed_service_test.dart`.

### Phase 4: Modern Category Picker UI & Compact Edit/Add Forms
1. Create `lib/features/shared/presentation/widgets/category_picker_bottom_sheet.dart` (`CategoryPickerField` + `CategoryPickerBottomSheet`).
2. Update `lib/features/catalog/presentation/widgets/catalog_item_form_bottom_sheet.dart` (visual selector + auto-suggest + `CategoryPickerField` + `AppSpacing`).
3. Update `lib/features/category/presentation/widgets/category_form_bottom_sheet.dart` (use `ProductVisualPickerBottomSheet` with `allowImageUrl: false` + `AppVisualAvatar` + `AppSpacing`).
4. Update `catalog_item_form_widget_test.dart` and `category_form_widget_test.dart`.

### Phase 5: Interactive Catalog `PageView` & Shared Top Smart Search
1. Update `lib/features/shared/presentation/utils/catalog_search_utils.dart` (`SmartSearchResult`, `resolveSmartSearch`).
2. Update `lib/features/category/presentation/widgets/categories_tab_view.dart` (`showSearchBar`, `AutomaticKeepAliveClientMixin`, match pills, `AppVisualAvatar`, `AppSpacing`).
3. Update `lib/features/catalog/presentation/pages/catalog_page.dart` (shared top `AppSearchBar`, `SegmentedButton` with match counts, synced `PageView`, smart single-category auto-selection & restore).
4. Add `test/features/catalog/presentation/catalog_page_smart_search_test.dart`.

### Phase 6: Remaining App-Wide Spacing Rollout, Living Docs & Quality Gates
1. Migrate all remaining files in `lib/features/{shared,purchase_list,schedule,reports,settings}/` to `AppSpacing` / `AppGap` / `AppEdgeInsets`.
2. Sync `docs/ARCHITECTURE.md`, `AGENTS.md`, `CHANGELOG.md`, and `docs/FEATURES.md`.
3. Finalize `docs/changes/2026-12-06-catalog-ui-and-spacing-system.md` and run `dart format`, `flutter analyze`, `flutter test`, and `python3 scripts/validate_change_records.py --require-completed`.
