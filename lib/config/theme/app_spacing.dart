import 'package:material_ui/material_ui.dart';

/// Centralized spacing tokens (4px baseline grid) for consistent gaps,
/// padding, and margins across the app.
abstract final class AppSpacing {
  /// Hairline / micro spacing (`2dp`).
  static const double xxs = 2.0;

  /// Extra-small spacing (`4dp`).
  static const double xs = 4.0;

  /// Small spacing (`8dp`).
  static const double sm = 8.0;

  /// Medium spacing (`12dp`).
  static const double md = 12.0;

  /// Large spacing (`16dp`).
  static const double lg = 16.0;

  /// Extra-large spacing (`24dp`).
  static const double xl = 24.0;

  /// 2x extra-large spacing (`32dp`).
  static const double xxl = 32.0;

  // Semantic layout tokens
  static const double pageHorizontal = lg;
  static const double sectionGap = lg;
  static const double cardPadding = md;
  static const double cardPaddingLarge = lg;
  static const double listItemGap = sm;
  static const double listCardGap = md;
  static const double formFieldGap = md;
  static const double labelGap = sm;
  static const double sheetTopClearance = md;
  static const double fabBottomClearance = 96.0;
}

/// Reusable `const` [SizedBox] gap widgets built on [AppSpacing].
abstract final class AppGap {
  static const SizedBox hXxs = SizedBox(height: AppSpacing.xxs);
  static const SizedBox hXs = SizedBox(height: AppSpacing.xs);
  static const SizedBox hSm = SizedBox(height: AppSpacing.sm);
  static const SizedBox hMd = SizedBox(height: AppSpacing.md);
  static const SizedBox hLg = SizedBox(height: AppSpacing.lg);
  static const SizedBox hXl = SizedBox(height: AppSpacing.xl);
  static const SizedBox hXxl = SizedBox(height: AppSpacing.xxl);

  static const SizedBox wXxs = SizedBox(width: AppSpacing.xxs);
  static const SizedBox wXs = SizedBox(width: AppSpacing.xs);
  static const SizedBox wSm = SizedBox(width: AppSpacing.sm);
  static const SizedBox wMd = SizedBox(width: AppSpacing.md);
  static const SizedBox wLg = SizedBox(width: AppSpacing.lg);
  static const SizedBox wXl = SizedBox(width: AppSpacing.xl);
}

/// Reusable `const` [EdgeInsets] presets built on [AppSpacing].
abstract final class AppEdgeInsets {
  static const EdgeInsets allXs = EdgeInsets.all(AppSpacing.xs);
  static const EdgeInsets allSm = EdgeInsets.all(AppSpacing.sm);
  static const EdgeInsets allMd = EdgeInsets.all(AppSpacing.md);
  static const EdgeInsets allLg = EdgeInsets.all(AppSpacing.lg);
  static const EdgeInsets allXl = EdgeInsets.all(AppSpacing.xl);
  static const EdgeInsets allXxl = EdgeInsets.all(AppSpacing.xxl);

  static const EdgeInsets horizontalXs = EdgeInsets.symmetric(
    horizontal: AppSpacing.xs,
  );
  static const EdgeInsets horizontalSm = EdgeInsets.symmetric(
    horizontal: AppSpacing.sm,
  );
  static const EdgeInsets horizontalMd = EdgeInsets.symmetric(
    horizontal: AppSpacing.md,
  );
  static const EdgeInsets horizontalLg = EdgeInsets.symmetric(
    horizontal: AppSpacing.lg,
  );

  static const EdgeInsets verticalXs = EdgeInsets.symmetric(
    vertical: AppSpacing.xs,
  );
  static const EdgeInsets verticalSm = EdgeInsets.symmetric(
    vertical: AppSpacing.sm,
  );
  static const EdgeInsets verticalMd = EdgeInsets.symmetric(
    vertical: AppSpacing.md,
  );
  static const EdgeInsets verticalLg = EdgeInsets.symmetric(
    vertical: AppSpacing.lg,
  );
  static const EdgeInsets verticalXl = EdgeInsets.symmetric(
    vertical: AppSpacing.xl,
  );

  static const EdgeInsets card = EdgeInsets.symmetric(
    horizontal: AppSpacing.lg,
    vertical: AppSpacing.md,
  );
  static const EdgeInsets cardCompact = EdgeInsets.symmetric(
    horizontal: AppSpacing.md,
    vertical: AppSpacing.sm,
  );
  static const EdgeInsets chip = EdgeInsets.symmetric(
    horizontal: AppSpacing.sm,
    vertical: AppSpacing.xs,
  );
  static const EdgeInsets button = EdgeInsets.symmetric(
    vertical: AppSpacing.md,
    horizontal: AppSpacing.lg,
  );
  static const EdgeInsets input = EdgeInsets.symmetric(
    horizontal: AppSpacing.lg,
    vertical: AppSpacing.md,
  );
  static const EdgeInsets page = EdgeInsets.symmetric(
    horizontal: AppSpacing.pageHorizontal,
    vertical: AppSpacing.md,
  );
  static const EdgeInsets listWithFab = EdgeInsets.fromLTRB(
    AppSpacing.pageHorizontal,
    AppSpacing.xs,
    AppSpacing.pageHorizontal,
    AppSpacing.fabBottomClearance,
  );
  static const EdgeInsets sheetScrollTop = EdgeInsets.only(
    top: AppSpacing.sheetTopClearance,
  );
}
