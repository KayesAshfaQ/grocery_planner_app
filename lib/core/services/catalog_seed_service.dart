import 'package:grocery_planner_app/config/theme/app_icons.dart';
import 'package:grocery_planner_app/core/db/dao/catalog_item_dao.dart';
import 'package:grocery_planner_app/core/db/dao/category_dao.dart';
import 'package:grocery_planner_app/features/category/presentation/utils/category_icon_utils.dart';
import 'package:grocery_planner_app/features/shared/data/models/catalog_item_model.dart';
import 'package:grocery_planner_app/features/shared/data/models/category_model.dart';
import 'package:grocery_planner_app/features/shared/presentation/utils/product_visual_utils.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Seeds curated starter categories and grocery catalog items idempotently
/// on first launch without touching existing user data.
class CatalogSeedService {
  static const String seededPrefKey = 'catalog_seeded_v1';
  static const String visualsBackfilledPrefKey =
      'catalog_item_visuals_backfilled_v1';

  final CategoryDao _categoryDao;
  final CatalogItemDao _catalogItemDao;
  final SharedPreferences _prefs;

  CatalogSeedService({
    required CategoryDao categoryDao,
    required CatalogItemDao catalogItemDao,
    required SharedPreferences prefs,
  }) : _categoryDao = categoryDao,
       _catalogItemDao = catalogItemDao,
       _prefs = prefs;

  /// Seeds starter categories and catalog items once when the database is empty,
  /// and runs a one-time non-destructive backfill for starter item visuals.
  Future<void> seedIfNeeded() async {
    if (_prefs.getBool(seededPrefKey) == true) {
      await backfillStarterItemVisualsIfNeeded();
      return;
    }

    final existingCategoryCount = await _categoryDao.getTotalCount() ?? 0;
    final existingCatalogCount = await _catalogItemDao.getTotalCount() ?? 0;
    if (existingCategoryCount > 0 || existingCatalogCount > 0) {
      await _prefs.setBool(seededPrefKey, true);
      if (existingCatalogCount > 0) {
        await backfillStarterItemVisualsIfNeeded();
      } else {
        await _prefs.setBool(visualsBackfilledPrefKey, true);
      }
      return;
    }

    final categoryIds = <String, int>{};
    for (final spec in _starterCategories) {
      final iconData = AppIcons.lineIcons[spec.iconKey]?.data;
      final insertedId = await _categoryDao.insertItem(
        CategoryModel(
          name: spec.name,
          description: spec.description,
          imageUri: CategoryIconUtils.iconToUri(iconData),
        ),
      );
      if (insertedId != null) {
        categoryIds[spec.name] = insertedId;
      }
    }

    final itemsToInsert = _starterItems
        .map(
          (item) => CatalogItemModel(
            name: item.name,
            defaultUnit: item.unit,
            categoryId: categoryIds[item.category],
            imageUri: item.visualUri,
          ),
        )
        .toList();

    if (itemsToInsert.isNotEmpty) {
      await _catalogItemDao.insertItems(itemsToInsert);
    }

    await _prefs.setBool(seededPrefKey, true);
    await _prefs.setBool(visualsBackfilledPrefKey, true);
  }

  /// One-time non-destructive backfill assigning curated visuals to existing
  /// catalog items whose `imageUri` is null or blank.
  Future<void> backfillStarterItemVisualsIfNeeded() async {
    if (_prefs.getBool(visualsBackfilledPrefKey) == true) {
      return;
    }

    final starterVisualByName = <String, String>{
      for (final item in _starterItems)
        item.name.trim().toLowerCase(): item.visualUri,
    };

    final existingItems = await _catalogItemDao.getAllItems();
    for (final item in existingItems) {
      if ((item.imageUri ?? '').trim().isNotEmpty) continue;
      final normalized = item.name.trim().toLowerCase();
      final visualUri =
          starterVisualByName[normalized] ??
          ProductVisualUtils.suggestVisualUri(item.name);
      if (visualUri != null && visualUri.isNotEmpty) {
        await _catalogItemDao.updateItem(
          CatalogItemModel(
            id: item.id,
            name: item.name,
            defaultUnit: item.defaultUnit,
            barcode: item.barcode,
            categoryId: item.categoryId,
            imageUri: visualUri,
          ),
        );
      }
    }

    await _prefs.setBool(visualsBackfilledPrefKey, true);
  }

  static const List<_SeedCategory> _starterCategories = [
    _SeedCategory(
      name: 'Rice & Grains',
      description: 'Staple rice, flour, and cereal grains',
      iconKey: 'seedling',
    ),
    _SeedCategory(
      name: 'Lentils & Oil',
      description: 'Dal, pulses, and cooking oils',
      iconKey: 'utensils',
    ),
    _SeedCategory(
      name: 'Vegetables',
      description: 'Fresh vegetables and leafy greens',
      iconKey: 'carrot',
    ),
    _SeedCategory(
      name: 'Fruits',
      description: 'Seasonal and everyday fresh fruits',
      iconKey: 'fruit_apple',
    ),
    _SeedCategory(
      name: 'Meat & Fish',
      description: 'Poultry, beef, and fresh fish',
      iconKey: 'fish',
    ),
    _SeedCategory(
      name: 'Dairy & Eggs',
      description: 'Milk, eggs, yogurt, and butter',
      iconKey: 'cheese',
    ),
    _SeedCategory(
      name: 'Spices & Condiments',
      description: 'Everyday spices, salt, and sugar',
      iconKey: 'hot_pepper',
    ),
    _SeedCategory(
      name: 'Bakery & Snacks',
      description: 'Bread, biscuits, and quick snacks',
      iconKey: 'bread_slice',
    ),
    _SeedCategory(
      name: 'Beverages',
      description: 'Tea, coffee, and drinking water',
      iconKey: 'mug_hot',
    ),
    _SeedCategory(
      name: 'Household & Care',
      description: 'Cleaning supplies and personal care',
      iconKey: 'spray_can',
    ),
  ];

  static const List<_SeedItem> _starterItems = [
    // Rice & Grains (4)
    _SeedItem('Miniket Rice', 'kg', 'Rice & Grains', 'emoji:🍚'),
    _SeedItem('Chinigura Rice', 'kg', 'Rice & Grains', 'emoji:🍚'),
    _SeedItem('Atta / Wheat Flour', 'kg', 'Rice & Grains', 'emoji:🌾'),
    _SeedItem('Oats', 'pack', 'Rice & Grains', 'emoji:🥣'),

    // Lentils & Oil (4)
    _SeedItem('Masoor Dal', 'kg', 'Lentils & Oil', 'emoji:🫘'),
    _SeedItem('Moong Dal', 'kg', 'Lentils & Oil', 'emoji:🫘'),
    _SeedItem('Soybean Oil', 'L', 'Lentils & Oil', 'emoji:🫗'),
    _SeedItem('Mustard Oil', 'L', 'Lentils & Oil', 'emoji:🫗'),

    // Vegetables (7)
    _SeedItem('Potatoes', 'kg', 'Vegetables', 'emoji:🥔'),
    _SeedItem('Red Onions', 'kg', 'Vegetables', 'emoji:🧅'),
    _SeedItem('Tomatoes', 'kg', 'Vegetables', 'emoji:🍅'),
    _SeedItem('Garlic', 'kg', 'Vegetables', 'emoji:🧄'),
    _SeedItem('Ginger', 'kg', 'Vegetables', 'emoji:🫚'),
    _SeedItem('Green Chili', 'g', 'Vegetables', 'emoji:🌶️'),
    _SeedItem('Spinach / Shak', 'bunch', 'Vegetables', 'emoji:🥬'),

    // Fruits (4)
    _SeedItem('Bananas', 'dozen', 'Fruits', 'emoji:🍌'),
    _SeedItem('Apples', 'kg', 'Fruits', 'emoji:🍎'),
    _SeedItem('Oranges', 'kg', 'Fruits', 'emoji:🍊'),
    _SeedItem('Mangoes', 'kg', 'Fruits', 'emoji:🥭'),

    // Meat & Fish (4)
    _SeedItem('Broiler Chicken', 'kg', 'Meat & Fish', 'emoji:🍗'),
    _SeedItem('Beef', 'kg', 'Meat & Fish', 'emoji:🥩'),
    _SeedItem('Rui Fish', 'kg', 'Meat & Fish', 'emoji:🐟'),
    _SeedItem('Hilsha Fish', 'kg', 'Meat & Fish', 'emoji:🐟'),

    // Dairy & Eggs (4)
    _SeedItem('Farm Eggs', 'dozen', 'Dairy & Eggs', 'emoji:🥚'),
    _SeedItem('Liquid Milk', 'L', 'Dairy & Eggs', 'emoji:🥛'),
    _SeedItem('Yogurt / Doi', 'pack', 'Dairy & Eggs', 'emoji:🍨'),
    _SeedItem('Butter', 'pack', 'Dairy & Eggs', 'emoji:🧈'),

    // Spices & Condiments (5)
    _SeedItem('Salt', 'kg', 'Spices & Condiments', 'emoji:🧂'),
    _SeedItem('Sugar', 'kg', 'Spices & Condiments', 'emoji:🍬'),
    _SeedItem('Turmeric Powder', 'g', 'Spices & Condiments', 'emoji:🫙'),
    _SeedItem('Red Chili Powder', 'g', 'Spices & Condiments', 'emoji:🌶️'),
    _SeedItem('Cumin Powder', 'g', 'Spices & Condiments', 'emoji:🫙'),

    // Bakery & Snacks (3)
    _SeedItem('Sliced Bread', 'loaf', 'Bakery & Snacks', 'emoji:🍞'),
    _SeedItem('Biscuits', 'pack', 'Bakery & Snacks', 'emoji:🍪'),
    _SeedItem('Instant Noodles', 'pack', 'Bakery & Snacks', 'emoji:🍜'),

    // Beverages (3)
    _SeedItem('Tea Leaves', 'pack', 'Beverages', 'emoji:🍵'),
    _SeedItem('Coffee', 'jar', 'Beverages', 'emoji:☕'),
    _SeedItem('Drinking Water', 'L', 'Beverages', 'emoji:💧'),

    // Household & Care (4)
    _SeedItem('Dishwashing Liquid', 'bottle', 'Household & Care', 'emoji:🫧'),
    _SeedItem('Laundry Detergent', 'pack', 'Household & Care', 'emoji:🧺'),
    _SeedItem('Bath Soap', 'pcs', 'Household & Care', 'emoji:🧼'),
    _SeedItem('Toothpaste', 'pcs', 'Household & Care', 'emoji:🪥'),
  ];
}

class _SeedCategory {
  final String name;
  final String description;
  final String iconKey;

  const _SeedCategory({
    required this.name,
    required this.description,
    required this.iconKey,
  });
}

class _SeedItem {
  final String name;
  final String unit;
  final String category;
  final String visualUri;

  const _SeedItem(this.name, this.unit, this.category, this.visualUri);
}
