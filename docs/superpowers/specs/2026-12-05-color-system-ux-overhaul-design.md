# App-Wide Material 3 Color System & UX Overhaul — Design Specification

- **Date:** 2026-12-05
- **Owner:** KayesAshfaQ (authored with Antigravity)
- **Status:** Approved (2026-12-05)
- **Plan:** [2026-12-05-color-system-ux-overhaul](../plans/2026-12-05-color-system-ux-overhaul.md)
- **Change Record:** [2026-12-05-color-system-ux-overhaul](../../changes/2026-12-05-color-system-ux-overhaul.md)
- **GitHub Issue / Project #5:** [#54](https://github.com/KayesAshfaQ/grocery_planner_app/issues/54) (Project #5 board add pending `read:project` token scope; see change record `## Handoff`)

## Purpose & Approved Decisions

An end-to-end color and Material 3 UX audit of Grocery Planner App identified chromatic overload (green overuse), WCAG AA contrast failures (`#FFFFFF` on `#00C97B` at ~2.2:1), misleading swipe feedback (`semantic.success` green on **"Mark Unpurchased"**), clashing full-green snackbars next to the primary FAB, and scattered hardcoded `Colors.*` / hex values / duplicated category palettes.

### Approved Decisions (`/grill-me`, 2026-12-05)

1. **Brand Palette:** Refined Emerald Primary (`#047857` light / `#34D399` dark) + Slate-Ocean Blue Secondary (`#0369A1` light / `#38BDF8` dark) + Warm Amber Tertiary (`#B45309` light / `#FBBF24` dark).
2. **Neutral-First Financial Hierarchy:** Spent amounts, item prices, and item counts render in crisp neutral `onSurface` (turning amber only at >=80% budget and crimson at >100%).
3. **Distinct Progress Bars & Status Badges:**
   - **Budget Used bar:** `semantic.info` slate-blue (<80%) -> `semantic.warning` amber (80-100%) -> `semantic.overBudget` crimson (>100%).
   - **Items Bought bar:** `colorScheme.primary` emerald while shopping -> `semantic.success` green when 100% bought.
   - **PurchaseList Status Badges:** `To Buy` = `infoContainer` / `onInfoContainer`, `In Progress` = `warningContainer` / `onWarningContainer`, `Purchased` = `successContainer` / `onSuccessContainer`.
4. **Swipe & Toast Feedback:**
   - Swipe **"Mark Unpurchased"** uses `semantic.warning` / `semantic.onWarning` (warm amber-orange); **"Mark Purchased"** uses `semantic.success` / `semantic.onSuccess`; **"Delete"** uses `colorScheme.error` / `colorScheme.onError`.
   - **`AppToast` & `SnackBar`:** Material 3 `inverseSurface` floating bars with semantic accent leading icons and action text so toasts never clash with the primary FAB.
5. **Unified Category & Chart Palette:** One Light/Dark-aware `AppColorPalette` in `lib/config/theme/` shared across `CategoriesTabView`, `CatalogItemCard`, `PurchaseListEditorPage` category headers, and `CategoryBreakdownChart`.
6. **Full M3 Polish & WCAG AA Verification:** Complete `ColorScheme`, expanded `AppSemanticColors` (with `info`, `on*Container`, and inverse-surface snackbar accents), missing M3 component themes, Light/Dark parity, WCAG AA contrast unit tests (>=4.5:1), and `flutter_a11y_agent` audit.

## Verified Material 3 Color Token Matrix (WCAG AA)

### Light Theme Tokens

| Role | Token | Hex | Paired On-Color | Contrast | Primary Usage |
|---|---|---|---|---|---|
| Primary | `colorScheme.primary` | `#047857` | `#FFFFFF` (`onPrimary`) | 5.48:1 | Main CTAs, FAB, active focus ring, in-progress item bar |
| Primary Container | `colorScheme.primaryContainer` | `#D1FAE5` | `#064E3B` (`onPrimaryContainer`) | 8.57:1 | Active nav pill, selected filter chips |
| Secondary | `colorScheme.secondary` | `#0369A1` | `#FFFFFF` (`onSecondary`) | 5.93:1 | Secondary actions, spending charts, info accents |
| Secondary Container | `colorScheme.secondaryContainer` | `#E0F2FE` | `#0C4A6E` (`onSecondaryContainer`) | 8.24:1 | Upcoming schedule badges, recurring chips, empty-state icon badges |
| Tertiary | `colorScheme.tertiary` | `#B45309` | `#FFFFFF` (`onTertiary`) | 5.02:1 | Warm highlight accents, secondary KPI accents |
| Tertiary Container | `colorScheme.tertiaryContainer` | `#FEF3C7` | `#78350F` (`onTertiaryContainer`) | 8.15:1 | Reminder chips, subtle warm callouts |
| Error / Over Budget | `colorScheme.error` / `semantic.overBudget` | `#DC2626` | `#FFFFFF` (`onError`) | 4.83:1 | Delete swipe, destructive actions, >100% budget |
| Error Container | `colorScheme.errorContainer` / `semantic.overBudgetContainer` | `#FEE2E2` | `#991B1B` (`onOverBudgetContainer`) | 6.80:1 | Overdue badge, over-budget pills |
| Success | `semantic.success` | `#047857` | `#FFFFFF` (`onSuccess`) | 5.48:1 | "Mark Purchased" swipe, purchased checkbox, 100% complete bar |
| Success Container | `semantic.successContainer` | `#D1FAE5` | `#065F46` (`onSuccessContainer`) | 6.78:1 | "Purchased" / "Completed" status pill & leading badge |
| Warning / Undo | `semantic.warning` | `#C2410C` | `#FFFFFF` (`onWarning`) | 5.18:1 | "Mark Unpurchased" swipe, >=80% budget bar, caution badges |
| Warning Container | `semantic.warningContainer` | `#FEF3C7` | `#92400E` (`onWarningContainer`) | 6.37:1 | "In Progress" & "Today" status pills, warning callouts |
| Info | `semantic.info` | `#0369A1` | `#FFFFFF` (`onInfo`) | 5.93:1 | Healthy budget bar (<80%), currency/info accents |
| Info Container | `semantic.infoContainer` | `#E0F2FE` | `#0C4A6E` (`onInfoContainer`) | 8.24:1 | "To Buy" status pill & leading badge, upcoming countdowns |
| Surfaces & Text | `surface` / `card` / `onSurface` / `subtleText` | `#F8FAFC` / `#FFFFFF` / `#0F172A` / `#475569` | — | 17.85:1 / 7.24:1 | Page canvas, cards, crisp prices/titles, secondary metadata |
| Inverse Snackbar | `inverseSurface` / `onInverseSurface` | `#0F172A` / `#F8FAFC` | Accents: `#34D399` / `#FBBF24` / `#38BDF8` / `#F87171` | 17.06:1 | Floating `AppToast` & `SnackBar` |

### Dark Theme Tokens

| Role | Token | Hex | Paired On-Color | Contrast |
|---|---|---|---|---|
| Primary / Success | `primary` / `semantic.success` | `#34D399` | `#022C22` | 7.88:1 |
| Primary / Success Container | `primaryContainer` / `successContainer` | `#064E3B` | `#A7F3D0` | 7.58:1 |
| Secondary / Info | `secondary` / `semantic.info` | `#38BDF8` | `#082F49` | 6.48:1 |
| Secondary / Info Container | `secondaryContainer` / `infoContainer` | `#0C4A6E` | `#BAE6FD` | 7.13:1 |
| Tertiary | `tertiary` | `#FBBF24` | `#451A03` | 8.97:1 |
| Warning / Undo | `semantic.warning` | `#F59E0B` | `#1C1917` | 8.14:1 |
| Warning / Tertiary Container | `warningContainer` / `tertiaryContainer` | `#451A03` | `#FDE68A` | 12.03:1 |
| Error / Over Budget | `error` / `semantic.overBudget` | `#F87171` | `#450A0A` | 5.84:1 |
| Error Container | `errorContainer` / `overBudgetContainer` | `#450A0A` | `#FECACA` | 11.16:1 |
| Surfaces & Text | `surface` / `card` / `onSurface` / `subtleText` | `#0F172A` / `#1E293B` / `#F1F5F9` / `#94A3B8` | — | 13.35:1 / 5.71:1 |
| Inverse Snackbar | `inverseSurface` / `onInverseSurface` | `#F1F5F9` / `#0F172A` | Accents: `#047857` / `#B45309` / `#0369A1` / `#B91C1C` | 16.30:1 |

## Architecture & Scope

- **Database Impact:** None (`AppDatabase` stays at version 3; zero Floor migrations).
- **Theme Layer (`lib/config/theme/`):** `app_theme.dart`, `app_semantic_colors.dart`, new `app_color_palette.dart`.
- **Presentation & Core (`lib/features/`, `lib/core/util/`):** Replace all hardcoded `Colors.*` and hex literals (outside `lib/config/theme/`) with centralized theme tokens. Keep strict `package:material_ui/material_ui.dart` imports.

## Acceptance Criteria

1. Zero stray hardcoded `Colors.(green|red|blue|orange|grey|amber|yellow)` or `Color(0x...)` literals in `lib/features/` and `lib/core/`.
2. All Light and Dark `ColorScheme` and `AppSemanticColors` foreground/background pairs achieve >=4.5:1 WCAG 2.1 AA contrast in `test/config/theme/app_theme_test.dart`.
3. Swipe right on purchased items displays warm amber-orange (`semantic.warning` / `semantic.onWarning`) `"Mark Unpurchased"`, and swipe right on unpurchased items displays emerald (`semantic.success` / `semantic.onSuccess`) `"Mark Purchased"`.
4. `PurchaseListCard` renders distinct Budget (`info` -> `warning` -> `overBudget`) and Items Bought (`primary` -> `success`) bars, `To Buy` / `In Progress` / `Purchased` status pills, and neutral `onSurface` healthy spent text.
5. `AppToast` renders on Material 3 `inverseSurface` with semantic accent icons/actions.
6. `dart format --output=none --set-exit-if-changed .`, `flutter analyze --no-fatal-infos --no-fatal-warnings`, `flutter test`, and `python3 scripts/validate_change_records.py` pass cleanly.
