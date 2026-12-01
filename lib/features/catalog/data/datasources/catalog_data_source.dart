import 'package:grocery_planner_app/core/db/dao/catalog_item_dao.dart';
import 'package:grocery_planner_app/core/db/dao/category_dao.dart';
import 'package:grocery_planner_app/features/shared/data/models/catalog_item_model.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/catalog_item.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/category.dart';

/// Interface for local grocery data operations
abstract class CatalogDataSource {
  /// Fetches all catalog items from db
  Future<List<CatalogItem>> getCatalogs();

  /// Fetches catalog items by their category (name or numeric ID string)
  Future<List<CatalogItem>> getCatalogsByCategory(String category);

  /// Searches for catalog items by their name
  Future<List<CatalogItem>> searchCatalogs(String query);

  /// Fetches a catalog item by its ID
  Future<CatalogItem> getCatalogById(int id);

  /// Adds a new catalog item to db
  Future<CatalogItem> addCatalog(CatalogItem item);

  /// Updates an existing catalog item in db
  Future<CatalogItem> updateCatalog(CatalogItem item);

  /// Deletes a catalog item from db
  Future<void> deleteCatalog(int id);
}

class CatalogLocalDataSourceImpl extends CatalogDataSource {
  final CatalogItemDao catalogItemDao;
  final CategoryDao categoryDao;

  CatalogLocalDataSourceImpl({
    required this.catalogItemDao,
    required this.categoryDao,
  });

  /// Hydrates a list of [CatalogItemModel]s with their matching [Category] entities.
  Future<List<CatalogItem>> _hydrateCatalogItems(
    List<CatalogItemModel> models,
  ) async {
    if (models.isEmpty) return [];

    final categoryIds = models
        .where((item) => item.categoryId != null)
        .map((item) => item.categoryId!)
        .toSet()
        .toList();

    final categoryMap = <int, Category>{};
    if (categoryIds.isNotEmpty) {
      final categories = await Future.wait(
        categoryIds.map((id) => categoryDao.getItemById(id)),
      );
      for (final category in categories) {
        if (category?.id != null) {
          categoryMap[category!.id!] = category.toEntity();
        }
      }
    }

    return models
        .map(
          (model) => CatalogItem(
            id: model.id,
            name: model.name,
            defaultUnit: model.defaultUnit,
            barcode: model.barcode,
            imageUri: model.imageUri,
            category: model.categoryId != null
                ? categoryMap[model.categoryId]
                : null,
          ),
        )
        .toList();
  }

  @override
  Future<List<CatalogItem>> getCatalogs() async {
    try {
      final models = await catalogItemDao.getAllItems();
      return await _hydrateCatalogItems(models);
    } catch (e) {
      throw Exception('Failed to fetch catalog items: $e');
    }
  }

  @override
  Future<CatalogItem> addCatalog(CatalogItem item) async {
    try {
      final catalogItemModel = CatalogItemModel.fromEntity(item);
      final insertedId = await catalogItemDao.insertItem(catalogItemModel);
      return item.copyWith(id: insertedId);
    } catch (e) {
      throw Exception('Failed to add catalog item: $e');
    }
  }

  @override
  Future<void> deleteCatalog(int id) async {
    try {
      await catalogItemDao.deleteItemById(id);
    } catch (e) {
      throw Exception('Failed to delete catalog item: $e');
    }
  }

  @override
  Future<CatalogItem> getCatalogById(int id) async {
    try {
      final model = await catalogItemDao.getItemById(id);
      if (model == null) {
        throw Exception('Catalog item not found with ID: $id');
      }
      final hydrated = await _hydrateCatalogItems([model]);
      return hydrated.first;
    } catch (e) {
      throw Exception('Failed to fetch catalog item by ID: $e');
    }
  }

  @override
  Future<List<CatalogItem>> getCatalogsByCategory(String category) async {
    try {
      final trimmed = category.trim();
      if (trimmed.isEmpty) {
        return await getCatalogs();
      }

      int? categoryId = int.tryParse(trimmed);
      if (categoryId == null) {
        final matchedCategory = await categoryDao.getCategoryByName(trimmed);
        categoryId = matchedCategory?.id;
      }

      if (categoryId == null) {
        return [];
      }

      final models = await catalogItemDao.getItemsByCategoryId(categoryId);
      return await _hydrateCatalogItems(models);
    } catch (e) {
      throw Exception('Failed to fetch catalog items by category: $e');
    }
  }

  @override
  Future<List<CatalogItem>> searchCatalogs(String query) async {
    try {
      final trimmed = query.trim();
      if (trimmed.isEmpty) {
        return await getCatalogs();
      }
      final models = await catalogItemDao.searchItemsByName('%$trimmed%');
      return await _hydrateCatalogItems(models);
    } catch (e) {
      throw Exception('Failed to search catalog items: $e');
    }
  }

  @override
  Future<CatalogItem> updateCatalog(CatalogItem item) async {
    try {
      final catalogItemModel = CatalogItemModel.fromEntity(item);
      await catalogItemDao.updateItem(catalogItemModel);
      return item;
    } catch (e) {
      throw Exception('Failed to update catalog item: $e');
    }
  }
}
