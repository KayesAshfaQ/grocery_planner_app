import 'package:floor_community/floor.dart';
import 'package:grocery_planner_app/features/shared/data/models/purchase_item_model.dart';
import 'package:grocery_planner_app/features/shared/data/models/purchase_list_model.dart';

/// Data Access Object for Purchase List and Item operations
@dao
abstract class PurchaseDao {
  /// Get all purchase lists
  @Query('SELECT * FROM purchase_lists ORDER BY created_at DESC')
  Future<List<PurchaseListModel>> getAllLists();

  /// Get a specific purchase list by ID
  @Query('SELECT * FROM purchase_lists WHERE id = :id')
  Future<PurchaseListModel?> getListById(int id);

  /// Insert a new purchase list and return its generated row ID
  @insert
  Future<int> insertList(PurchaseListModel item);

  /// Get purchase lists by completion status
  @Query(
    'SELECT * FROM purchase_lists WHERE is_completed = :isCompleted ORDER BY created_at DESC',
  )
  Future<List<PurchaseListModel>> getListsByStatus(bool isCompleted);

  /// Delete all purchase items belonging to a purchase list
  @Query('DELETE FROM purchase_list_items WHERE list_id = :listId')
  Future<void> deleteItemsByListId(int listId);

  /// Update an existing purchase list
  @update
  Future<void> updateList(PurchaseListModel item);

  /// Delete a purchase list
  @delete
  Future<void> deleteList(PurchaseListModel item);

  /// Delete a purchase list by ID
  @Query('DELETE FROM purchase_lists WHERE id = :id')
  Future<void> deleteListById(int id);

  /// Get purchase lists created within a date range
  @Query(
    'SELECT * FROM purchase_lists WHERE created_at BETWEEN :startTime AND :endTime ORDER BY created_at DESC',
  )
  Future<List<PurchaseListModel>> getListsByDateRange(
    int startTime,
    int endTime,
  );

  /// Get purchase lists created today
  @Query(
    'SELECT * FROM purchase_lists WHERE created_at >= :todayStart ORDER BY created_at DESC',
  )
  Future<List<PurchaseListModel>> getListsCreatedToday(int todayStart);

  /// Get purchase lists created this week
  @Query(
    'SELECT * FROM purchase_lists WHERE created_at >= :weekStart ORDER BY created_at DESC',
  )
  Future<List<PurchaseListModel>> getListsCreatedThisWeek(int weekStart);

  /// Get purchase lists created this month
  @Query(
    'SELECT * FROM purchase_lists WHERE created_at >= :monthStart ORDER BY created_at DESC',
  )
  Future<List<PurchaseListModel>> getListsCreatedThisMonth(int monthStart);

  /// Get all purchase items across all lists (used for analytics aggregation)
  @Query('SELECT * FROM purchase_list_items ORDER BY id DESC')
  Future<List<PurchaseItemModel>> getAllItems();

  /// Get all purchase items by list ID
  @Query(
    'SELECT * FROM purchase_list_items WHERE list_id = :listId ORDER BY id DESC',
  )
  Future<List<PurchaseItemModel>> getAllItemsByListId(int listId);

  /// Get a specific purchase item by ID
  @Query('SELECT * FROM purchase_list_items WHERE id = :id')
  Future<PurchaseItemModel?> getItemById(int id);

  /// Insert a new purchase item
  @insert
  Future<int> insertItem(PurchaseItemModel item);

  /// Insert multiple purchase items in a single transaction
  @insert
  Future<List<int>> insertItems(List<PurchaseItemModel> items);

  /// Update an existing purchase item
  @update
  Future<void> updateItem(PurchaseItemModel item);

  /// Delete a purchase item
  @delete
  Future<void> deleteItem(PurchaseItemModel item);

  /// Delete a purchase item by ID
  @Query('DELETE FROM purchase_list_items WHERE id = :id')
  Future<void> deleteItemById(int id);
}
