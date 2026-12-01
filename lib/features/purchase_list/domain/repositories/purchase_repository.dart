import 'package:dartz/dartz.dart';
import 'package:grocery_planner_app/core/error/exceptions.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/purchase_item.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/purchase_list.dart';

/// Repository interface for grocery item operations
abstract class PurchaseRepository {
  /// Get all purchase lists
  Future<Either<AppException, List<PurchaseList>>> getPurchaseLists();

  /// Get purchase lists by their completion status
  Future<Either<AppException, List<PurchaseList>>> getPurchaseListsByStatus(
    bool isPurchased,
  );

  /// Get a specific purchase list by ID
  Future<Either<AppException, PurchaseList>> getPurchaseListById(int id);

  /// Add a new purchase list
  Future<Either<AppException, PurchaseList>> addPurchaseList(PurchaseList item);

  /// Add a new purchase item
  Future<Either<AppException, PurchaseItem>> addPurchaseItem(PurchaseItem item);

  /// Add multiple purchase items in a single transaction
  Future<Either<AppException, List<PurchaseItem>>> addMultiplePurchaseItems(
    List<PurchaseItem> items,
  );

  /// Update an existing purchase item
  Future<Either<AppException, PurchaseItem>> updatePurchaseItem(
    PurchaseItem item,
  );

  /// remove purchase item
  Future<Either<AppException, void>> removePurchaseItem(int id);

  /// Update an existing purchase list
  Future<Either<AppException, PurchaseList>> updatePurchaseList(
    PurchaseList item,
  );

  /// Delete a purchase list and cascade linked items & schedules
  Future<Either<AppException, void>> deletePurchaseList(int id);

  /// Count schedules linked to [listId] for user warnings before deletion
  Future<Either<AppException, int>> getLinkedScheduleCount(int listId);

  /// Mark a purchase list as purchased with optional actual price
  Future<Either<AppException, PurchaseItem>> markItemAsPurchased(
    String id, {
    double? actualPrice,
  });

  /// Get purchase lists by their category
  Future<Either<AppException, List<PurchaseItem>>> getPurchaseItemsByCategory(
    String category,
  );
}
