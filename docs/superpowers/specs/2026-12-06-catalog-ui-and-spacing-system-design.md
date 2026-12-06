# Catalog UX Overhaul, Rich Product Visuals & App-Wide Spacing Design System — Design Specification

- **Date:** 2026-12-06
- **Owner:** KayesAshfaQ (authored with Antigravity)
- **Status:** Approved (2026-12-06)
- **Plan:** [2026-12-06-catalog-ui-and-spacing-system](../plans/2026-12-06-catalog-ui-and-spacing-system.md)
- **Change Record:** [2026-12-06-catalog-ui-and-spacing-system](../../changes/2026-12-06-catalog-ui-and-spacing-system.md)
- **GitHub Issue / Project #5:** Pending creation & board sync (`gh` CLI unavailable in sandbox; see change record `## Handoff`)

## Purpose & Approved Decisions

Six UI/UX improvements were identified across the Catalog, Category, Quick Add, and app-wide layout layers:
1. `CatalogPage` swaps `Items` and `Categories` abruptly with separate search bars instead of an interactive `PageView`.
2. Searching on one tab does not filter/inform the other tab, and searching a catalog item like `"apple"` highlights the category chip rather than auto-selecting `Fruits` when narrowed to a single category.
3. Seeded and user-created catalog items lack distinct product visuals (showing a generic fallback category icon), and the category icon picker opens a monochrome `flutter_iconpicker` dialog without a curated grocery/shopping collection.
4. `CatalogItemFormBottomSheet` stacks `12 + 8 + 12 = 32px` of vertical spacing above its `Category` dropdown, and `DropdownButtonFormField<Category>` renders a plain text-only menu.
5. `QuickAddToListBottomSheet`'s first field (`Target Shopping List`) has its floating label clipped at the top inside `AppBottomSheet`'s `ClipRect`.
6. UI widgets across `lib/` use ~333 inconsistent spacing literals (`4, 6, 8, 10, 12, 14, 16, 20, 24, 28, 96`) instead of reusable spacing tokens.

### Approved Decisions (`/grill-me`, 2026-12-06)

1. **Zero Database Migration:** Rich visuals reuse the existing `imageUri` column on `CatalogItem` and `Category` (`emoji:<glyph>`, existing CSV `<codePoint>,<family>,<package>,<matchTextDirection>`, or `http(s)://` / local file path). `flutter_iconpicker` stays in `pubspec.yaml` so existing `LineAwesomeIcons` category URIs continue resolving cleanly.
2. **Rich Visuals, Custom Searchable Picker & Seed Backfill:**
   - Custom native `material_ui` `ProductVisualPickerBottomSheet` with live animated `AppVisualAvatar` preview, `AppSearchBar`, `Products` (categorized colorful grocery/shopping/household emojis), `Icons` (curated grocery/shopping icons + full Line Awesome search), optional `Image URL` tab (`allowImageUrl: true` for items, `false` for categories), and 1-tap name-based suggestion pill.
   - Non-destructive one-time backfill (`catalog_item_visuals_backfilled_v1`) assigns distinct visuals to existing seeded catalog items whose `imageUri` is null/empty without overwriting user-customized values.
3. **Interactive Catalog `PageView` + Top Shared Smart Search:**
   - Top hierarchy: **Shared `AppSearchBar`** -> **`SegmentedButton` (`Items` | `Categories` with live match counts when searching)** -> **swipeable `PageView`** bidirectionally synced via `PageController`.
   - Smart auto-selection: when a search query narrows to 1 matching category (e.g. `"apple"` -> `Fruits`), auto-select that category chip on `Items` and show `Fruits` with a match badge on `Categories`; when multiple categories match, keep `All` selected while highlighting and promoting matching chips; manual chip tap overrides auto-selection; clearing search restores the pre-search filter.
4. **Modern Category Picker & Compact Item Form:**
   - Replace `DropdownButtonFormField<Category>` in `CatalogItemFormBottomSheet` with `CategoryPickerField` (label + `AppGap.hSm` + styled tappable selector with `AppVisualAvatar`) opening `CategoryPickerBottomSheet` (searchable rounded category rows with tinted visual badges and checkmarks).
5. **Quick Add Clipping Fix:**
   - Add `AppEdgeInsets.sheetScrollTop` (`EdgeInsets.only(top: AppSpacing.sm)`) to scrollable forms inside `AppBottomSheet` (`QuickAddToListBottomSheet`, `QuantityUpdateBottomSheet`) so floating `InputDecoration` labels never clip.
6. **App-Wide Spacing Design System (`AppSpacing`):**
   - Introduce `lib/config/theme/app_spacing.dart` on a 4px grid (`xxs=2`, `xs=4`, `sm=8`, `md=12`, `lg=16`, `xl=24`, `xxl=32`, plus semantic constants, `AppGap`, and `AppEdgeInsets`) and roll out across all 35 UI files in `lib/config/theme/` and `lib/features/`.

## Architecture & Guardrails

- **Database Impact:** None (`AppDatabase` stays at v4; zero Floor migrations).
- **Theme Layer:** `lib/config/theme/app_spacing.dart` alongside `app_theme.dart`, `app_semantic_colors.dart`, and `app_color_palette.dart`.
- **Material Imports:** Strictly `package:material_ui/material_ui.dart` (never `package:flutter/material.dart` or `package:flutter/cupertino.dart`).
- **Const IconData:** Never instantiate `IconData(...)` dynamically at runtime; resolve icons exclusively from const maps in `AppIcons`.
- **Standalone Compatibility:** `CategoryPage` embeds `const CategoriesTabView()`, which keeps `bool showSearchBar = true` by default while `CatalogPage` passes `showSearchBar: false`.

## Acceptance Criteria

1. `AppSpacing`, `AppGap`, and `AppEdgeInsets` are defined in `lib/config/theme/app_spacing.dart` and adopted across all UI files in `lib/config/theme/` and `lib/features/`.
2. `QuickAddToListBottomSheet` displays the `"Target Shopping List"` floating label without top clipping.
3. `CatalogItemFormBottomSheet` renders compact `8px` spacing between the `"Category"` label and `CategoryPickerField`, and opens the searchable `CategoryPickerBottomSheet` with tinted icon/emoji badges and checkmarks.
4. `ProductVisualUtils`, `AppVisualAvatar`, and `ProductVisualPickerBottomSheet` support colorful grocery emojis, curated + Line Awesome vector icons, optional image URLs, subtle micro-animations, name-based auto-suggestions, and one-time non-destructive backfill for seeded items.
5. `CatalogPage` places a single shared `AppSearchBar` above `SegmentedButton (Items | Categories)` (with live match counts while searching) and a swipeable `PageView`, auto-selecting single-category matches (e.g. `"apple"` -> `Fruits`), keeping `All` with highlighted chips for multi-category matches, and showing item-matched categories in `CategoriesTabView`.
6. `dart format --output=none --set-exit-if-changed .`, `flutter analyze --no-fatal-infos --no-fatal-warnings`, `flutter test`, and `python3 scripts/validate_change_records.py` pass cleanly.
