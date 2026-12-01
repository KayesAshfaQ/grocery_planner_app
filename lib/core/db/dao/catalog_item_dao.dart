import 'package:floor_community/floor.dart';
import 'package:grocery_planner_app/features/shared/data/models/catalog_item_model.dart';

/// Data Access Object for CatalogItem operations
@dao
abstract class CatalogItemDao {
  /// Get all catalog items
  @Query('SELECT * FROM catalog_items ORDER BY name ASC')
  Future<List<CatalogItemModel>> getAllItems();

  /// Get a specific catalog item by ID
  @Query('SELECT * FROM catalog_items WHERE id = :id')
  Future<CatalogItemModel?> getItemById(int id);

  /// Insert a new catalog item
  @insert
  Future<int?> insertItem(CatalogItemModel item);

  /// Update an existing catalog item
  @update
  Future<void> updateItem(CatalogItemModel item);

  /// Delete a catalog item
  @delete
  Future<void> deleteItem(CatalogItemModel item);

  /// Delete a catalog item by ID
  @Query('DELETE FROM catalog_items WHERE id = :id')
  Future<void> deleteItemById(int id);

  /// Search catalog items by name
  @Query('SELECT * FROM catalog_items WHERE name LIKE :query ORDER BY name ASC')
  Future<List<CatalogItemModel>> searchItemsByName(String query);

  /// Check if an item with the same name exists
  @Query('SELECT COUNT(*) FROM catalog_items WHERE name = :name')
  Future<int?> checkItemExists(String name);

  /// Get all catalog items belonging to a category
  @Query(
    'SELECT * FROM catalog_items WHERE category_id = :categoryId ORDER BY name ASC',
  )
  Future<List<CatalogItemModel>> getItemsByCategoryId(int categoryId);

  /// Get total count of catalog items
  @Query('SELECT COUNT(*) FROM catalog_items')
  Future<int?> getTotalCount();

  /// Insert multiple catalog items
  @insert
  Future<List<int>> insertItems(List<CatalogItemModel> items);
}
