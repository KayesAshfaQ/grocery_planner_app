import 'package:floor_community/floor.dart';
import 'package:grocery_planner_app/features/shared/data/models/price_history.dart';
import 'package:grocery_planner_app/features/shared/data/models/purchase_price_history_model.dart';

/// Data Access Object for catalog and purchase item price history records.
@dao
abstract class PriceHistoryDao {
  /// Returns chronological price snapshots for a catalog item.
  @Query(
    'SELECT * FROM price_history WHERE catalog_id = :catalogId ORDER BY recorded_at ASC',
  )
  Future<List<PriceHistory>> getHistoryForCatalogItem(int catalogId);

  /// Returns the most recent price snapshot for a catalog item.
  @Query(
    'SELECT * FROM price_history WHERE catalog_id = :catalogId ORDER BY recorded_at DESC LIMIT 1',
  )
  Future<PriceHistory?> getLatestForCatalogItem(int catalogId);

  /// Returns distinct catalog IDs that have recorded price history.
  @Query('SELECT DISTINCT catalog_id FROM price_history')
  Future<List<int>> getTrackedCatalogIds();

  /// Inserts a catalog price snapshot.
  @insert
  Future<int> insertPriceHistory(PriceHistory record);

  /// Inserts a purchase-item price audit record.
  @insert
  Future<int> insertPurchasePriceHistory(PurchasePriceHistoryModel record);

  /// Returns the most recent purchase-item price audit record for [itemId].
  @Query(
    'SELECT * FROM purchase_price_history WHERE item_id = :itemId ORDER BY recorded_at DESC LIMIT 1',
  )
  Future<PurchasePriceHistoryModel?> getLatestPurchaseHistoryForItem(
    int itemId,
  );

  /// Returns chronological purchase-item price audit records for [itemId].
  @Query(
    'SELECT * FROM purchase_price_history WHERE item_id = :itemId ORDER BY recorded_at ASC',
  )
  Future<List<PurchasePriceHistoryModel>> getPurchaseHistoryForItem(int itemId);

  /// Deletes purchase-item price audit records belonging to items in [listId].
  @Query(
    'DELETE FROM purchase_price_history WHERE item_id IN (SELECT id FROM purchase_list_items WHERE list_id = :listId)',
  )
  Future<void> deletePurchaseHistoryByListId(int listId);
}
