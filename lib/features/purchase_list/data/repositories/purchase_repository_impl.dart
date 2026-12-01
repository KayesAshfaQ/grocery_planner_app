import 'package:dartz/dartz.dart';
import 'package:grocery_planner_app/core/error/exceptions.dart';
import 'package:grocery_planner_app/core/services/notification_service.dart';
import 'package:grocery_planner_app/features/purchase_list/data/datasources/purchase_data_source.dart';
import 'package:grocery_planner_app/features/purchase_list/domain/repositories/purchase_repository.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/purchase_item.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/purchase_list.dart';

class PurchaseRepositoryImpl implements PurchaseRepository {
  final PurchaseDataSource dataSource;
  final NotificationService? notificationService;

  PurchaseRepositoryImpl({required this.dataSource, this.notificationService});

  @override
  Future<Either<AppException, PurchaseList>> addPurchaseList(
    PurchaseList item,
  ) async {
    try {
      final created = await dataSource.addPurchaseList(item);
      return Right(created);
    } catch (error) {
      return Left(AppException(message: error.toString()));
    }
  }

  @override
  Future<Either<AppException, PurchaseItem>> addPurchaseItem(
    PurchaseItem item,
  ) async {
    try {
      final insertedItem = await dataSource.addPurchaseItem(item);
      return Right(insertedItem);
    } catch (error) {
      return Left(AppException(message: error.toString()));
    }
  }

  @override
  Future<Either<AppException, List<PurchaseItem>>> addMultiplePurchaseItems(
    List<PurchaseItem> items,
  ) async {
    try {
      final insertedItems = await dataSource.addMultiplePurchaseItems(items);
      return Right(insertedItems);
    } catch (error) {
      return Left(AppException(message: error.toString()));
    }
  }

  @override
  Future<Either<AppException, PurchaseItem>> updatePurchaseItem(
    PurchaseItem item,
  ) async {
    try {
      await dataSource.updatePurchaseItem(item);
      return Right(item);
    } catch (error) {
      return Left(AppException(message: error.toString()));
    }
  }

  @override
  Future<Either<AppException, void>> removePurchaseItem(int id) async {
    try {
      await dataSource.removePurchaseItem(id);
      return const Right(null);
    } catch (error) {
      return Left(AppException(message: error.toString()));
    }
  }

  @override
  Future<Either<AppException, int>> getLinkedScheduleCount(int listId) async {
    try {
      final scheduleIds = await dataSource.getLinkedScheduleIds(listId);
      return Right(scheduleIds.length);
    } catch (error) {
      return Left(AppException(message: error.toString()));
    }
  }

  @override
  Future<Either<AppException, void>> deletePurchaseList(int id) async {
    try {
      final linkedScheduleIds = await dataSource.getLinkedScheduleIds(id);
      await dataSource.deletePurchaseList(id);
      if (notificationService != null) {
        for (final scheduleId in linkedScheduleIds) {
          await notificationService!.cancelReminder(scheduleId);
        }
      }
      return const Right(null);
    } catch (error) {
      return Left(AppException(message: error.toString()));
    }
  }

  @override
  Future<Either<AppException, List<PurchaseItem>>> getPurchaseItemsByCategory(
    String category,
  ) async {
    try {
      final items = await dataSource.getPurchaseItemsByCategory(category);
      return Right(items);
    } catch (error) {
      return Left(AppException(message: error.toString()));
    }
  }

  @override
  Future<Either<AppException, PurchaseList>> getPurchaseListById(int id) async {
    try {
      final purchaseList = await dataSource.getPurchaseListById(id);
      return Right(purchaseList);
    } catch (error) {
      return Left(AppException(message: error.toString()));
    }
  }

  @override
  Future<Either<AppException, List<PurchaseList>>> getPurchaseLists() async {
    try {
      final groceryItems = await dataSource.getPurchaseLists();
      return Right(groceryItems);
    } catch (error) {
      return Left(AppException(message: error.toString()));
    }
  }

  @override
  Future<Either<AppException, List<PurchaseList>>> getPurchaseListsByStatus(
    bool isPurchased,
  ) async {
    try {
      final lists = await dataSource.getPurchaseListsByStatus(isPurchased);
      return Right(lists);
    } catch (error) {
      return Left(AppException(message: error.toString()));
    }
  }

  @override
  Future<Either<AppException, PurchaseItem>> markItemAsPurchased(
    String id, {
    double? actualPrice,
  }) async {
    try {
      final updated = await dataSource.markItemAsPurchased(
        id,
        actualPrice: actualPrice,
      );
      return Right(updated);
    } catch (error) {
      return Left(AppException(message: error.toString()));
    }
  }

  @override
  Future<Either<AppException, PurchaseList>> updatePurchaseList(
    PurchaseList item,
  ) async {
    try {
      final updated = await dataSource.updatePurchaseList(item);
      return Right(updated);
    } catch (error) {
      return Left(AppException(message: error.toString()));
    }
  }
}
