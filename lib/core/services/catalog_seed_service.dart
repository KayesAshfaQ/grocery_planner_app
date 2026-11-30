import 'package:grocery_planner_app/config/theme/app_icons.dart';
import 'package:grocery_planner_app/core/db/dao/catalog_item_dao.dart';
import 'package:grocery_planner_app/core/db/dao/category_dao.dart';
import 'package:grocery_planner_app/features/category/presentation/utils/category_icon_utils.dart';
import 'package:grocery_planner_app/features/shared/data/models/catalog_item_model.dart';
import 'package:grocery_planner_app/features/shared/data/models/category_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Seeds curated starter categories and grocery catalog items idempotently
/// on first launch without touching existing user data.
class CatalogSeedService {
  static const String seededPrefKey = 'catalog_seeded_v1';

  final CategoryDao _categoryDao;
  final CatalogItemDao _catalogItemDao;
  final SharedPreferences _prefs;

  CatalogSeedService({
    required CategoryDao categoryDao,
    required CatalogItemDao catalogItemDao,
    required SharedPreferences prefs,
  })  : _categoryDao = categoryDao,
        _catalogItemDao = catalogItemDao,
        _prefs = prefs;

  /// Seeds starter categories and catalog items once when the database is empty.
  Future<void> seedIfNeeded() async {
    if (_prefs.getBool(seededPrefKey) == true) {
      return;
    }

    final existingCategoryCount = await _categoryDao.getTotalCount() ?? 0;
    final existingCatalogCount = await _catalogItemDao.getTotalCount() ?? 0;
    if (existingCategoryCount > 0 || existingCatalogCount > 0) {
      await _prefs.setBool(seededPrefKey, true);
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
          ),
        )
        .toList();

    if (itemsToInsert.isNotEmpty) {
      await _catalogItemDao.insertItems(itemsToInsert);
    }

    await _prefs.setBool(seededPrefKey, true);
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
    _SeedItem('Miniket Rice', 'kg', 'Rice & Grains'),
    _SeedItem('Chinigura Rice', 'kg', 'Rice & Grains'),
    _SeedItem('Atta / Wheat Flour', 'kg', 'Rice & Grains'),
    _SeedItem('Oats', 'pack', 'Rice & Grains'),

    // Lentils & Oil (4)
    _SeedItem('Masoor Dal', 'kg', 'Lentils & Oil'),
    _SeedItem('Moong Dal', 'kg', 'Lentils & Oil'),
    _SeedItem('Soybean Oil', 'L', 'Lentils & Oil'),
    _SeedItem('Mustard Oil', 'L', 'Lentils & Oil'),

    // Vegetables (7)
    _SeedItem('Potatoes', 'kg', 'Vegetables'),
    _SeedItem('Red Onions', 'kg', 'Vegetables'),
    _SeedItem('Tomatoes', 'kg', 'Vegetables'),
    _SeedItem('Garlic', 'kg', 'Vegetables'),
    _SeedItem('Ginger', 'kg', 'Vegetables'),
    _SeedItem('Green Chili', 'g', 'Vegetables'),
    _SeedItem('Spinach / Shak', 'bunch', 'Vegetables'),

    // Fruits (4)
    _SeedItem('Bananas', 'dozen', 'Fruits'),
    _SeedItem('Apples', 'kg', 'Fruits'),
    _SeedItem('Oranges', 'kg', 'Fruits'),
    _SeedItem('Mangoes', 'kg', 'Fruits'),

    // Meat & Fish (4)
    _SeedItem('Broiler Chicken', 'kg', 'Meat & Fish'),
    _SeedItem('Beef', 'kg', 'Meat & Fish'),
    _SeedItem('Rui Fish', 'kg', 'Meat & Fish'),
    _SeedItem('Hilsha Fish', 'kg', 'Meat & Fish'),

    // Dairy & Eggs (4)
    _SeedItem('Farm Eggs', 'dozen', 'Dairy & Eggs'),
    _SeedItem('Liquid Milk', 'L', 'Dairy & Eggs'),
    _SeedItem('Yogurt / Doi', 'pack', 'Dairy & Eggs'),
    _SeedItem('Butter', 'pack', 'Dairy & Eggs'),

    // Spices & Condiments (5)
    _SeedItem('Salt', 'kg', 'Spices & Condiments'),
    _SeedItem('Sugar', 'kg', 'Spices & Condiments'),
    _SeedItem('Turmeric Powder', 'g', 'Spices & Condiments'),
    _SeedItem('Red Chili Powder', 'g', 'Spices & Condiments'),
    _SeedItem('Cumin Powder', 'g', 'Spices & Condiments'),

    // Bakery & Snacks (3)
    _SeedItem('Sliced Bread', 'loaf', 'Bakery & Snacks'),
    _SeedItem('Biscuits', 'pack', 'Bakery & Snacks'),
    _SeedItem('Instant Noodles', 'pack', 'Bakery & Snacks'),

    // Beverages (3)
    _SeedItem('Tea Leaves', 'pack', 'Beverages'),
    _SeedItem('Coffee', 'jar', 'Beverages'),
    _SeedItem('Drinking Water', 'L', 'Beverages'),

    // Household & Care (4)
    _SeedItem('Dishwashing Liquid', 'bottle', 'Household & Care'),
    _SeedItem('Laundry Detergent', 'pack', 'Household & Care'),
    _SeedItem('Bath Soap', 'pcs', 'Household & Care'),
    _SeedItem('Toothpaste', 'pcs', 'Household & Care'),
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

  const _SeedItem(this.name, this.unit, this.category);
}
