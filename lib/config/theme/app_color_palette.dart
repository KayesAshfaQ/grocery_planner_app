import 'package:material_ui/material_ui.dart';

/// Centralized, brightness-aware categorical color palette shared across
/// categories, catalog badges, purchase list section headers, and reports charts.
class AppColorPalette {
  AppColorPalette._();

  /// Accessible 10-hue palette tuned for light card surfaces (`#FFFFFF`).
  static const List<Color> lightCategoryColors = [
    Color(0xFF047857), // Emerald
    Color(0xFF0369A1), // Ocean Blue
    Color(0xFFB45309), // Amber
    Color(0xFF6D28D9), // Violet
    Color(0xFFBE185D), // Rose
    Color(0xFF0F766E), // Teal
    Color(0xFFC2410C), // Burnt Orange
    Color(0xFF4338CA), // Indigo
    Color(0xFF0E7490), // Cyan
    Color(0xFF4D7C0F), // Olive
  ];

  /// Accessible 10-hue palette tuned for dark card surfaces (`#1E293B`).
  static const List<Color> darkCategoryColors = [
    Color(0xFF34D399), // Emerald
    Color(0xFF38BDF8), // Sky
    Color(0xFFFBBF24), // Amber
    Color(0xFFA78BFA), // Violet
    Color(0xFFF472B6), // Rose
    Color(0xFF2DD4BF), // Teal
    Color(0xFFFB923C), // Orange
    Color(0xFF818CF8), // Indigo
    Color(0xFF22D3EE), // Cyan
    Color(0xFFA3E635), // Lime
  ];

  /// Neutral accent for uncategorized items and chart slices.
  static Color uncategorized(Brightness brightness) {
    return brightness == Brightness.dark
        ? const Color(0xFF94A3B8)
        : const Color(0xFF475569);
  }

  /// Returns the categorical palette for the given [brightness].
  static List<Color> categoryColors(Brightness brightness) {
    return brightness == Brightness.dark
        ? darkCategoryColors
        : lightCategoryColors;
  }

  /// Deterministically resolves an accent color for a category across all UI
  /// surfaces (`CategoriesTabView`, `CatalogItemCard`, `PurchaseListEditorPage`,
  /// and `CategoryBreakdownChart`).
  static Color forCategory(
    Brightness brightness, {
    int? categoryId,
    String? categoryName,
  }) {
    final normalizedName = categoryName?.trim().toLowerCase() ?? '';
    if (categoryId == null &&
        (normalizedName.isEmpty || normalizedName == 'uncategorized')) {
      return uncategorized(brightness);
    }

    final palette = categoryColors(brightness);
    final seed = categoryId ?? _stableStringHash(normalizedName);
    return palette[seed.abs() % palette.length];
  }

  /// Stable 32-bit FNV-1a hash so category colors remain consistent across runs.
  static int _stableStringHash(String input) {
    var hash = 0x811c9dc5;
    for (final codeUnit in input.codeUnits) {
      hash ^= codeUnit;
      hash = (hash * 0x01000193) & 0x7fffffff;
    }
    return hash;
  }
}
