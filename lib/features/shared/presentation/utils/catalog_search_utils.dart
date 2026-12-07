import 'package:grocery_planner_app/features/shared/domain/entities/catalog_item.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/category.dart';

/// Aggregated cross-tab result from [CatalogSearchUtils.resolveSmartSearch].
class SmartSearchResult {
  /// Matching category IDs ordered with direct category matches first,
  /// followed by categories with the most matching catalog items.
  final List<int> matchingCategoryIds;

  /// Non-null when [matchingCategoryIds] narrows unambiguously to 1 category.
  final int? autoSelectedCategoryId;

  /// Number of matching catalog items inside each category ID.
  final Map<int, int> matchedItemCountsByCategoryId;

  /// Total number of deduplicated catalog items matching the query across all categories.
  final int totalMatchingItems;

  /// Categories matching by name/description OR containing matching items.
  final List<Category> matchingCategories;

  const SmartSearchResult({
    required this.matchingCategoryIds,
    required this.autoSelectedCategoryId,
    required this.matchedItemCountsByCategoryId,
    required this.totalMatchingItems,
    required this.matchingCategories,
  });
}

/// Pure search-matching helpers for deduplicated catalog filtering,
/// ranking suggested category chips, and cross-filtering categories.
class CatalogSearchUtils {
  CatalogSearchUtils._();

  static final RegExp _tokenSplitter = RegExp(r'[\s/\-&,().]+');

  static List<String> _tokens(String text) {
    return text
        .toLowerCase()
        .split(_tokenSplitter)
        .where((token) => token.isNotEmpty)
        .toList();
  }

  static bool _matchesWordPrefix(String text, String trimmedLower) {
    final queryTokens = _tokens(trimmedLower);
    if (queryTokens.isEmpty) return false;
    final targetTokens = _tokens(text);
    if (targetTokens.isEmpty) return false;
    return queryTokens.every((q) => targetTokens.any((t) => t.startsWith(q)));
  }

  /// Deduplicates [items] by `id` (or normalized `(name, categoryId)` when
  /// `id` is null), preserving first occurrence order.
  static List<CatalogItem> deduplicateItems(List<CatalogItem> items) {
    if (items.length <= 1) return items;
    final seenIds = <int>{};
    final seenKeys = <String>{};
    final result = <CatalogItem>[];
    for (final item in items) {
      final id = item.id;
      if (id != null) {
        if (seenIds.add(id)) {
          result.add(item);
        }
      } else {
        final key =
            '${item.name.trim().toLowerCase()}|${item.category?.id ?? -1}';
        if (seenKeys.add(key)) {
          result.add(item);
        }
      }
    }
    return result;
  }

  /// Filters and deduplicates [allCatalogs] by [selectedCategoryId] and [query].
  ///
  /// Uses a 3-tier strategy when [query] is non-empty:
  /// 1. Word-prefix matches on item name or default unit (name matches ranked first).
  /// 2. Category-name word-prefix fallback when no direct item/unit match exists.
  /// 3. Substring fallback only when Tiers 1 & 2 yield no matches.
  static List<CatalogItem> filterCatalogItems({
    required List<CatalogItem> allCatalogs,
    required String query,
    int? selectedCategoryId,
    bool includeUnitMatch = true,
  }) {
    final deduplicated = deduplicateItems(allCatalogs);
    final categoryFiltered = selectedCategoryId == null
        ? deduplicated
        : deduplicated
              .where((item) => item.category?.id == selectedCategoryId)
              .toList();

    final trimmed = query.trim().toLowerCase();
    if (trimmed.isEmpty) {
      return categoryFiltered;
    }

    // Tier 1: Direct item name or unit word-prefix matches.
    final namePrefixMatches = <CatalogItem>[];
    final unitPrefixMatches = <CatalogItem>[];
    for (final item in categoryFiltered) {
      if (_matchesWordPrefix(item.name, trimmed)) {
        namePrefixMatches.add(item);
      } else if (includeUnitMatch &&
          _matchesWordPrefix(item.defaultUnit ?? '', trimmed)) {
        unitPrefixMatches.add(item);
      }
    }
    if (namePrefixMatches.isNotEmpty || unitPrefixMatches.isNotEmpty) {
      return [...namePrefixMatches, ...unitPrefixMatches];
    }

    // Tier 2: Category-name word-prefix fallback.
    final categoryPrefixMatches = categoryFiltered
        .where((item) => _matchesWordPrefix(item.category?.name ?? '', trimmed))
        .toList();
    if (categoryPrefixMatches.isNotEmpty) {
      return categoryPrefixMatches;
    }

    // Tier 3: Mid-word substring fallback.
    return categoryFiltered.where((item) {
      final nameMatch = item.name.toLowerCase().contains(trimmed);
      final categoryMatch = (item.category?.name ?? '').toLowerCase().contains(
        trimmed,
      );
      final unitMatch =
          includeUnitMatch &&
          (item.defaultUnit ?? '').toLowerCase().contains(trimmed);
      return nameMatch || categoryMatch || unitMatch;
    }).toList();
  }

  static bool _categoryDirectlyMatches(
    Category category,
    String trimmedLower, {
    bool allowSubstringFallback = false,
  }) {
    final name = category.name ?? '';
    final desc = category.description ?? '';
    if (_matchesWordPrefix(name, trimmedLower) ||
        _matchesWordPrefix(desc, trimmedLower)) {
      return true;
    }
    if (!allowSubstringFallback) return false;
    return name.toLowerCase().contains(trimmedLower) ||
        desc.toLowerCase().contains(trimmedLower);
  }

  /// Resolves cross-tab search results across [categories] and [catalogItems].
  static SmartSearchResult resolveSmartSearch({
    required String query,
    required List<Category> categories,
    required List<CatalogItem> catalogItems,
    bool includeUnitMatch = true,
  }) {
    final deduplicatedItems = deduplicateItems(catalogItems);
    final trimmed = query.trim().toLowerCase();
    if (trimmed.isEmpty) {
      return SmartSearchResult(
        matchingCategoryIds: const [],
        autoSelectedCategoryId: null,
        matchedItemCountsByCategoryId: const {},
        totalMatchingItems: deduplicatedItems.length,
        matchingCategories: categories,
      );
    }

    final matchedItems = filterCatalogItems(
      allCatalogs: deduplicatedItems,
      query: query,
      includeUnitMatch: includeUnitMatch,
    );

    final itemCountsByCat = <int, int>{};
    for (final item in matchedItems) {
      final catId = item.category?.id;
      if (catId != null) {
        itemCountsByCat[catId] = (itemCountsByCat[catId] ?? 0) + 1;
      }
    }

    final matchedIds = <int>[];
    final seenIds = <int>{};
    final matchedCategories = <Category>[];
    final seenCategoryObjects = <Category>{};

    // Pass 1: Direct category-name/description word-prefix matches.
    for (final category in categories) {
      if (_categoryDirectlyMatches(category, trimmed)) {
        final id = category.id;
        if (id != null && seenIds.add(id)) {
          matchedIds.add(id);
        }
        if (seenCategoryObjects.add(category)) {
          matchedCategories.add(category);
        }
      }
    }

    // Pass 2: Categories containing matching catalog items, ranked by highest match count.
    final itemMatchedCategories = categories
        .where((cat) => cat.id != null && (itemCountsByCat[cat.id!] ?? 0) > 0)
        .toList();
    itemMatchedCategories.sort(
      (a, b) =>
          (itemCountsByCat[b.id!] ?? 0).compareTo(itemCountsByCat[a.id!] ?? 0),
    );

    for (final category in itemMatchedCategories) {
      final id = category.id!;
      if (seenIds.add(id)) {
        matchedIds.add(id);
      }
      if (seenCategoryObjects.add(category)) {
        matchedCategories.add(category);
      }
    }

    // Pass 3: Substring fallback for category names if nothing matched so far.
    if (matchedCategories.isEmpty) {
      for (final category in categories) {
        if (_categoryDirectlyMatches(
          category,
          trimmed,
          allowSubstringFallback: true,
        )) {
          final id = category.id;
          if (id != null && seenIds.add(id)) {
            matchedIds.add(id);
          }
          if (seenCategoryObjects.add(category)) {
            matchedCategories.add(category);
          }
        }
      }
    }

    return SmartSearchResult(
      matchingCategoryIds: matchedIds,
      autoSelectedCategoryId: matchedIds.length == 1 ? matchedIds.first : null,
      matchedItemCountsByCategoryId: itemCountsByCat,
      totalMatchingItems: matchedItems.length,
      matchingCategories: matchedCategories,
    );
  }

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

    // Pass 1: Direct category-name word-prefix matches in display order.
    for (final category in categories) {
      final id = category.id;
      if (id == null || seen.contains(id)) continue;
      if (_matchesWordPrefix(category.name ?? '', trimmed)) {
        seen.add(id);
        result.add(id);
      }
    }

    // Pass 2: Categories containing word-prefix matching catalog items.
    final itemMatchedCategoryIds = <int>{};
    for (final item in deduplicateItems(catalogItems)) {
      final categoryId = item.category?.id;
      if (categoryId == null) continue;
      final nameMatch = _matchesWordPrefix(item.name, trimmed);
      final unitMatch =
          includeUnitMatch &&
          _matchesWordPrefix(item.defaultUnit ?? '', trimmed);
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

    // Pass 3: Substring fallback only when word-prefix found nothing.
    if (result.isEmpty) {
      for (final category in categories) {
        final id = category.id;
        if (id == null || seen.contains(id)) continue;
        if ((category.name ?? '').toLowerCase().contains(trimmed)) {
          seen.add(id);
          result.add(id);
        }
      }
      for (final item in deduplicateItems(catalogItems)) {
        final id = item.category?.id;
        if (id == null || seen.contains(id)) continue;
        final nameMatch = item.name.toLowerCase().contains(trimmed);
        final unitMatch =
            includeUnitMatch &&
            (item.defaultUnit ?? '').toLowerCase().contains(trimmed);
        if (nameMatch || unitMatch) {
          seen.add(id);
          result.add(id);
        }
      }
    }

    return result;
  }

  /// Returns true when [query] directly matches at least one item's name or
  /// default unit inside [categoryId] (excluding category-name-only matches).
  static bool hasDirectItemMatchInCategory({
    required List<CatalogItem> catalogItems,
    required int categoryId,
    required String query,
    bool includeUnitMatch = true,
  }) {
    final trimmed = query.trim().toLowerCase();
    if (trimmed.isEmpty) return false;
    final inCategory = deduplicateItems(catalogItems)
        .where((item) => item.category?.id == categoryId);
    for (final item in inCategory) {
      if (_matchesWordPrefix(item.name, trimmed) ||
          item.name.toLowerCase().contains(trimmed)) {
        return true;
      }
      if (includeUnitMatch) {
        final unit = item.defaultUnit ?? '';
        if (_matchesWordPrefix(unit, trimmed) ||
            unit.toLowerCase().contains(trimmed)) {
          return true;
        }
      }
    }
    return false;
  }
}
