import 'package:grocery_planner_app/features/shared/domain/entities/catalog_item.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/category.dart';

/// Pure search-matching helpers for ranking category chips during catalog search.
class CatalogSearchUtils {
  CatalogSearchUtils._();

  /// Returns matching category IDs ordered with direct category-name matches first,
  /// followed by categories containing matching [catalogItems], deduplicated.
  static List<int> findMatchingCategoryIds({
    required String query,
    required List<Category> categories,
    required List<CatalogItem> catalogItems,
    bool includeUnitMatch = false,
  }) {
    final trimmed = query.trim().toLowerCase();
    if (trimmed.isEmpty) {
      return const [];
    }

    final result = <int>[];
    final seen = <int>{};

    // Pass 1: Direct category-name matches in category display order.
    for (final category in categories) {
      final id = category.id;
      if (id == null || seen.contains(id)) continue;
      final name = (category.name ?? '').toLowerCase();
      if (name.contains(trimmed)) {
        seen.add(id);
        result.add(id);
      }
    }

    // Pass 2: Categories containing matching catalog items.
    final itemMatchedCategoryIds = <int>{};
    for (final item in catalogItems) {
      final categoryId = item.category?.id;
      if (categoryId == null) continue;
      final nameMatch = item.name.toLowerCase().contains(trimmed);
      final unitMatch =
          includeUnitMatch &&
          (item.defaultUnit ?? '').toLowerCase().contains(trimmed);
      if (nameMatch || unitMatch) {
        itemMatchedCategoryIds.add(categoryId);
      }
    }

    for (final category in categories) {
      final id = category.id;
      if (id == null || seen.contains(id)) continue;
      if (itemMatchedCategoryIds.contains(id)) {
        seen.add(id);
        result.add(id);
      }
    }

    return result;
  }
}
