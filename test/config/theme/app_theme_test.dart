import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_planner_app/config/theme/app_color_palette.dart';
import 'package:grocery_planner_app/config/theme/app_semantic_colors.dart';
import 'package:grocery_planner_app/config/theme/app_spacing.dart';
import 'package:grocery_planner_app/config/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

double _relativeLuminance(Color color) {
  double linearize(double channel) {
    return channel <= 0.03928
        ? channel / 12.92
        : math.pow((channel + 0.055) / 1.055, 2.4).toDouble();
  }

  return 0.2126 * linearize(color.r) +
      0.7152 * linearize(color.g) +
      0.0722 * linearize(color.b);
}

double _contrastRatio(Color foreground, Color background) {
  final l1 = _relativeLuminance(foreground);
  final l2 = _relativeLuminance(background);
  final lighter = math.max(l1, l2);
  final darker = math.min(l1, l2);
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  group('AppTheme WCAG 2.1 AA contrast compliance', () {
    void verifyThemeContrast(
      String label,
      ThemeData theme,
      AppSemanticColors semantic,
    ) {
      final cs = theme.colorScheme;
      final pairs = <String, (Color, Color)>{
        '$label primary/onPrimary': (cs.onPrimary, cs.primary),
        '$label primaryContainer/onPrimaryContainer': (
          cs.onPrimaryContainer,
          cs.primaryContainer,
        ),
        '$label secondary/onSecondary': (cs.onSecondary, cs.secondary),
        '$label secondaryContainer/onSecondaryContainer': (
          cs.onSecondaryContainer,
          cs.secondaryContainer,
        ),
        '$label tertiary/onTertiary': (cs.onTertiary, cs.tertiary),
        '$label tertiaryContainer/onTertiaryContainer': (
          cs.onTertiaryContainer,
          cs.tertiaryContainer,
        ),
        '$label error/onError': (cs.onError, cs.error),
        '$label errorContainer/onErrorContainer': (
          cs.onErrorContainer,
          cs.errorContainer,
        ),
        '$label surface/onSurface': (cs.onSurface, cs.surface),
        '$label card/onSurface': (cs.onSurface, cs.surfaceContainerLowest),
        '$label card/onSurfaceVariant': (
          cs.onSurfaceVariant,
          cs.surfaceContainerLowest,
        ),
        '$label surface/subtleText': (semantic.subtleText, cs.surface),
        '$label mutedSurface/subtleText': (
          semantic.subtleText,
          semantic.mutedSurface,
        ),
        '$label inverseSurface/onInverseSurface': (
          cs.onInverseSurface,
          cs.inverseSurface,
        ),
        '$label inverseSurface/inversePrimary': (
          cs.inversePrimary,
          cs.inverseSurface,
        ),
        '$label success/onSuccess': (semantic.onSuccess, semantic.success),
        '$label successContainer/onSuccessContainer': (
          semantic.onSuccessContainer,
          semantic.successContainer,
        ),
        '$label warning/onWarning': (semantic.onWarning, semantic.warning),
        '$label warningContainer/onWarningContainer': (
          semantic.onWarningContainer,
          semantic.warningContainer,
        ),
        '$label overBudget/onOverBudget': (
          semantic.onOverBudget,
          semantic.overBudget,
        ),
        '$label overBudgetContainer/onOverBudgetContainer': (
          semantic.onOverBudgetContainer,
          semantic.overBudgetContainer,
        ),
        '$label info/onInfo': (semantic.onInfo, semantic.info),
        '$label infoContainer/onInfoContainer': (
          semantic.onInfoContainer,
          semantic.infoContainer,
        ),
        '$label snackBarSuccessAccent on inverseSurface': (
          semantic.snackBarSuccessAccent,
          cs.inverseSurface,
        ),
        '$label snackBarWarningAccent on inverseSurface': (
          semantic.snackBarWarningAccent,
          cs.inverseSurface,
        ),
        '$label snackBarInfoAccent on inverseSurface': (
          semantic.snackBarInfoAccent,
          cs.inverseSurface,
        ),
        '$label snackBarErrorAccent on inverseSurface': (
          semantic.snackBarErrorAccent,
          cs.inverseSurface,
        ),
      };

      for (final entry in pairs.entries) {
        final ratio = _contrastRatio(entry.value.$1, entry.value.$2);
        expect(
          ratio,
          greaterThanOrEqualTo(4.5),
          reason:
              '${entry.key} contrast ratio was ${ratio.toStringAsFixed(2)}:1 (expected >= 4.5:1)',
        );
      }
    }

    test('lightTheme satisfies WCAG AA contrast across all token pairs', () {
      verifyThemeContrast(
        'Light',
        AppTheme.lightTheme,
        AppSemanticColors.light,
      );
    });

    test('darkTheme satisfies WCAG AA contrast across all token pairs', () {
      verifyThemeContrast('Dark', AppTheme.darkTheme, AppSemanticColors.dark);
    });
  });

  group('AppColorPalette', () {
    test('returns deterministic colors for category IDs and names', () {
      final byIdFirst = AppColorPalette.forCategory(
        Brightness.light,
        categoryId: 42,
        categoryName: 'Lentils & Oil',
      );
      final byIdSecond = AppColorPalette.forCategory(
        Brightness.light,
        categoryId: 42,
        categoryName: 'Lentils & Oil',
      );
      expect(byIdFirst, equals(byIdSecond));

      final byNameFirst = AppColorPalette.forCategory(
        Brightness.dark,
        categoryName: ' Produce ',
      );
      final byNameSecond = AppColorPalette.forCategory(
        Brightness.dark,
        categoryName: 'produce',
      );
      expect(byNameFirst, equals(byNameSecond));
    });

    test('resolves neutral color for uncategorized entries', () {
      expect(
        AppColorPalette.forCategory(
          Brightness.light,
          categoryName: 'Uncategorized',
        ),
        AppColorPalette.uncategorized(Brightness.light),
      );
      expect(
        AppColorPalette.forCategory(Brightness.dark),
        AppColorPalette.uncategorized(Brightness.dark),
      );
    });

    test('provides brightness-specific categorical palettes', () {
      expect(
        AppColorPalette.categoryColors(Brightness.light),
        isNot(equals(AppColorPalette.categoryColors(Brightness.dark))),
      );
    });
  });

  group('AppSpacing design tokens', () {
    test('defines strictly monotonic 4px baseline spacing scale', () {
      const scale = [
        AppSpacing.xxs,
        AppSpacing.xs,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.xl,
        AppSpacing.xxl,
      ];
      for (var i = 1; i < scale.length; i++) {
        expect(scale[i], greaterThan(scale[i - 1]));
      }
      expect(AppSpacing.xs, 4.0);
      expect(AppSpacing.sm, 8.0);
      expect(AppSpacing.md, 12.0);
      expect(AppSpacing.lg, 16.0);
      expect(AppSpacing.xl, 24.0);
      expect(AppSpacing.xxl, 32.0);
    });

    test('semantic tokens and AppGap/AppEdgeInsets align with AppSpacing', () {
      expect(AppSpacing.pageHorizontal, AppSpacing.lg);
      expect(AppSpacing.formFieldGap, AppSpacing.md);
      expect(AppSpacing.labelGap, AppSpacing.sm);
      expect(AppSpacing.sheetTopClearance, AppSpacing.md);
      expect(AppGap.hSm.height, AppSpacing.sm);
      expect(AppGap.wMd.width, AppSpacing.md);
      expect(AppEdgeInsets.sheetScrollTop.top, AppSpacing.sheetTopClearance);
      expect(AppEdgeInsets.listWithFab.bottom, AppSpacing.fabBottomClearance);
    });
  });
}
