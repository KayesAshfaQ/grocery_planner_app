import 'package:grocery_planner_app/core/db/dao/catalog_item_dao.dart';
import 'package:grocery_planner_app/core/db/dao/category_dao.dart';
import 'package:grocery_planner_app/core/db/dao/price_history_dao.dart';
import 'package:grocery_planner_app/core/db/dao/purchase_dao.dart';
import 'package:grocery_planner_app/core/db/dao/schedule_dao.dart';
import 'package:grocery_planner_app/core/extensions/datetime_extension.dart';
import 'package:grocery_planner_app/features/shared/data/models/price_history.dart';
import 'package:grocery_planner_app/features/shared/data/models/purchase_item_model.dart';
import 'package:grocery_planner_app/features/shared/data/models/purchase_list_model.dart';
import 'package:grocery_planner_app/features/shared/data/models/purchase_price_history_model.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/purchase_item.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/purchase_list.dart';
import 'package:grocery_planner_app/features/shared/domain/utils/unit_conversion_utils.dart';

/// Interface for local purchase data operations
abstract class PurchaseDataSource {
  /// Fetches all purchase lists from local storage
  Future<List<PurchaseList>> getPurchaseLists();

  /// Fetches a purchase list by its ID
  Future<PurchaseList> getPurchaseListById(int id);

  /// Fetches purchase lists by their completion status
  Future<List<PurchaseList>> getPurchaseListsByStatus(bool isPurchased);

  /// Adds a new purchase list to local storage and returns it with generated ID
  Future<PurchaseList> addPurchaseList(PurchaseList item);

  /// Update an existing purchase list in local storage
  Future<PurchaseList> updatePurchaseList(PurchaseList item);

  /// Returns IDs of schedules linked to [listId].
  Future<List<int>> getLinkedScheduleIds(int listId);

  /// Cascade-deletes a purchase list, its items, item price history, and linked schedules.
  Future<void> deletePurchaseList(int id);

  /// Adds a new purchase item to the database and returns the item with generated ID
  Future<PurchaseItem> addPurchaseItem(PurchaseItem item);

  /// Adds multiple purchase items to local storage in a single transaction
  Future<List<PurchaseItem>> addMultiplePurchaseItems(List<PurchaseItem> items);

  /// Updates an existing purchase item in local storage
  Future<void> updatePurchaseItem(PurchaseItem item);

  /// Marks a purchase item as purchased, optionally with an actual price
  Future<PurchaseItem> markItemAsPurchased(String id, {double? actualPrice});

  /// Removes a purchase item from local storage
  Future<void> removePurchaseItem(int id);

  /// Fetches purchase items by their category (name or numeric ID string)
  Future<List<PurchaseItem>> getPurchaseItemsByCategory(String category);

  /// Fetches purchase lists created within a date range
  Future<List<PurchaseList>> getPurchaseListsByDateRange(
    DateTime start,
    DateTime end,
  );

  /// Fetches purchase lists created today
  Future<List<PurchaseList>> getPurchaseListsCreatedToday();

  /// Fetches purchase lists created this week
  Future<List<PurchaseList>> getPurchaseListsCreatedThisWeek();

  /// Fetches purchase lists created this month
  Future<List<PurchaseList>> getPurchaseListsCreatedThisMonth();
}

class PurchaseLocalDataSourceImpl extends PurchaseDataSource {
  final PurchaseDao purchaseDao;
  final ScheduleDao? scheduleDao;
  final CatalogItemDao? catalogItemDao;
  final CategoryDao? categoryDao;
  final PriceHistoryDao? priceHistoryDao;

  PurchaseLocalDataSourceImpl({
    required this.purchaseDao,
    this.scheduleDao,
    this.catalogItemDao,
    this.categoryDao,
    this.priceHistoryDao,
  });

  Future<List<PurchaseList>> _hydrateLists(
    List<PurchaseListModel> listModels,
  ) async {
    if (listModels.isEmpty) return [];
    final results = <PurchaseList>[];
    for (final listModel in listModels) {
      final listId = listModel.id;
      final itemModels = listId != null
          ? await purchaseDao.getAllItemsByListId(listId)
          : <PurchaseItemModel>[];
      final purchaseItems = itemModels.map((item) => item.toEntity()).toList();
      results.add(listModel.toEntity(purchaseItems: purchaseItems));
    }
    return results;
  }

  /// Reopens a completed list when new unpurchased items are added to it.
  Future<void> _reopenListIfCompleted(int listId) async {
    final listModel = await purchaseDao.getListById(listId);
    if (listModel != null && listModel.isCompleted == true) {
      await purchaseDao.updateList(
        PurchaseListModel(
          id: listModel.id,
          name: listModel.name,
          isCompleted: false,
          budget: listModel.budget,
          currencySymbol: listModel.currencySymbol,
          note: listModel.note,
          createdAt: listModel.createdAt,
        ),
      );
    }
  }

  /// Records catalog & item price snapshots when a positive [unitPrice] is set,
  /// deduplicating identical catalog prices recorded on the same calendar day.
  Future<void> _recordPriceSnapshotIfEligible(PurchaseItem item) async {
    final dao = priceHistoryDao;
    final unitPrice = item.unitPrice;
    if (dao == null || unitPrice == null || unitPrice <= 0) {
      return;
    }

    final now = DateTime.now();
    final nowIso = now.toIso8601String();

    if (item.id != null) {
      final latestItemRecord = await dao.getLatestPurchaseHistoryForItem(
        item.id!,
      );
      if (latestItemRecord == null || latestItemRecord.price != unitPrice) {
        await dao.insertPurchasePriceHistory(
          PurchasePriceHistoryModel(
            itemId: item.id,
            price: unitPrice,
            recordedAt: nowIso,
          ),
        );
      }
    }

    if (item.catalogId != null) {
      var catalogUnitPrice = unitPrice;
      final itemUnit = item.unit?.trim();
      if (itemUnit != null && itemUnit.isNotEmpty && catalogItemDao != null) {
        final catalogModel = await catalogItemDao!.getItemById(item.catalogId!);
        if (catalogModel != null &&
            UnitConversionUtils.canConvert(
              itemUnit,
              catalogModel.defaultUnit,
            )) {
          final converted = UnitConversionUtils.convertUnitPrice(
            unitPrice,
            fromUnit: itemUnit,
            toUnit: catalogModel.defaultUnit,
          );
          if (converted != null && converted > 0) {
            final scale = converted >= 1.0 ? 10000.0 : 1000000.0;
            catalogUnitPrice = (converted * scale).roundToDouble() / scale;
          }
        }
      }

      final latestCatalogRecord = await dao.getLatestForCatalogItem(
        item.catalogId!,
      );
      final latestDate = latestCatalogRecord != null
          ? DateTime.tryParse(latestCatalogRecord.recordedAt)
          : null;
      final isSameDaySamePrice =
          latestCatalogRecord != null &&
          latestCatalogRecord.price == catalogUnitPrice &&
          latestDate != null &&
          latestDate.year == now.year &&
          latestDate.month == now.month &&
          latestDate.day == now.day;

      if (!isSameDaySamePrice) {
        await dao.insertPriceHistory(
          PriceHistory(
            catalogId: item.catalogId!,
            price: catalogUnitPrice,
            recordedAt: nowIso,
          ),
        );
      }
    }
  }

  @override
  Future<List<PurchaseList>> getPurchaseLists() async {
    try {
      final purchaseListModels = await purchaseDao.getAllLists();
      return await _hydrateLists(purchaseListModels);
    } catch (e) {
      throw Exception('Failed to fetch purchase lists: $e');
    }
  }

  @override
  Future<PurchaseList> getPurchaseListById(int id) async {
    try {
      final purchaseListModel = await purchaseDao.getListById(id);
      if (purchaseListModel == null) {
        throw Exception('Purchase list not found with ID: $id');
      }

      final purchaseItemModels = await purchaseDao.getAllItemsByListId(id);
      final purchaseItems = purchaseItemModels
          .map((item) => item.toEntity())
          .toList();

      return purchaseListModel.toEntity(purchaseItems: purchaseItems);
    } catch (e) {
      throw Exception('Failed to fetch purchase list by ID: $e');
    }
  }

  @override
  Future<List<PurchaseList>> getPurchaseListsByStatus(bool isPurchased) async {
    try {
      final models = await purchaseDao.getListsByStatus(isPurchased);
      return await _hydrateLists(models);
    } catch (e) {
      throw Exception('Failed to fetch purchase lists by status: $e');
    }
  }

  @override
  Future<PurchaseList> addPurchaseList(PurchaseList item) async {
    try {
      final insertedId = await purchaseDao.insertList(
        PurchaseListModel.fromEntity(item),
      );
      return item.copyWith(id: insertedId);
    } catch (e) {
      throw Exception('Failed to add purchase list: $e');
    }
  }

  @override
  Future<PurchaseList> updatePurchaseList(PurchaseList item) async {
    try {
      await purchaseDao.updateList(PurchaseListModel.fromEntity(item));
      return await getPurchaseListById(item.id!);
    } catch (e) {
      throw Exception('Failed to update purchase list: $e');
    }
  }

  @override
  Future<List<int>> getLinkedScheduleIds(int listId) async {
    try {
      if (scheduleDao == null) return const [];
      final schedules = await scheduleDao!.getSchedulesByListId(listId);
      return schedules.map((s) => s.id).whereType<int>().toList();
    } catch (e) {
      throw Exception('Failed to fetch linked schedules: $e');
    }
  }

  @override
  Future<void> deletePurchaseList(int id) async {
    try {
      await priceHistoryDao?.deletePurchaseHistoryByListId(id);
      await purchaseDao.deleteItemsByListId(id);
      await scheduleDao?.deleteSchedulesByListId(id);
      await purchaseDao.deleteListById(id);
    } catch (e) {
      throw Exception('Failed to delete purchase list: $e');
    }
  }

  @override
  Future<PurchaseItem> addPurchaseItem(PurchaseItem item) async {
    try {
      final insertedId = await purchaseDao.insertItem(
        PurchaseItemModel.fromEntity(item),
      );
      final savedItem = item.copyWith(id: insertedId);
      if (!savedItem.isPurchased) {
        await _reopenListIfCompleted(savedItem.listId);
      }
      await _recordPriceSnapshotIfEligible(savedItem);
      return savedItem;
    } catch (e) {
      throw Exception('Failed to add purchase item: $e');
    }
  }

  @override
  Future<List<PurchaseItem>> addMultiplePurchaseItems(
    List<PurchaseItem> items,
  ) async {
    try {
      final models = items
          .map((item) => PurchaseItemModel.fromEntity(item))
          .toList();
      final insertedIds = await purchaseDao.insertItems(models);

      final savedItems = items.asMap().entries.map((entry) {
        return entry.value.copyWith(id: insertedIds[entry.key]);
      }).toList();

      final listIdsToReopen = savedItems
          .where((item) => !item.isPurchased)
          .map((item) => item.listId)
          .toSet();
      for (final listId in listIdsToReopen) {
        await _reopenListIfCompleted(listId);
      }

      for (final saved in savedItems) {
        await _recordPriceSnapshotIfEligible(saved);
      }
      return savedItems;
    } catch (e) {
      throw Exception('Failed to add multiple purchase items: $e');
    }
  }

  @override
  Future<void> updatePurchaseItem(PurchaseItem item) async {
    try {
      await purchaseDao.updateItem(PurchaseItemModel.fromEntity(item));
      await _recordPriceSnapshotIfEligible(item);
    } catch (e) {
      throw Exception('Failed to update purchase item: $e');
    }
  }

  @override
  Future<PurchaseItem> markItemAsPurchased(
    String id, {
    double? actualPrice,
  }) async {
    try {
      final parsedId = int.tryParse(id);
      if (parsedId == null) {
        throw Exception('Invalid purchase item ID: $id');
      }
      final existingModel = await purchaseDao.getItemById(parsedId);
      if (existingModel == null) {
        throw Exception('Purchase item not found with ID: $parsedId');
      }
      final existing = existingModel.toEntity();
      final updated = existing.copyWith(
        isPurchased: true,
        unitPrice: actualPrice ?? existing.unitPrice,
        purchasedAt: DateTime.now().toIso8601String(),
      );
      await purchaseDao.updateItem(PurchaseItemModel.fromEntity(updated));
      await _recordPriceSnapshotIfEligible(updated);
      return updated;
    } catch (e) {
      throw Exception('Failed to mark item as purchased: $e');
    }
  }

  @override
  Future<void> removePurchaseItem(int id) async {
    try {
      await purchaseDao.deleteItemById(id);
    } catch (e) {
      throw Exception('Failed to remove purchase item: $e');
    }
  }

  @override
  Future<List<PurchaseItem>> getPurchaseItemsByCategory(String category) async {
    try {
      final trimmed = category.trim();
      if (trimmed.isEmpty) return const [];

      int? categoryId = int.tryParse(trimmed);
      if (categoryId == null && categoryDao != null) {
        final matched = await categoryDao!.getCategoryByName(trimmed);
        categoryId = matched?.id;
      }
      if (categoryId == null || catalogItemDao == null) {
        return const [];
      }

      final catalogItems = await catalogItemDao!.getItemsByCategoryId(
        categoryId,
      );
      final catalogIds = catalogItems.map((c) => c.id).whereType<int>().toSet();
      if (catalogIds.isEmpty) return const [];

      final allPurchaseItems = await purchaseDao.getAllItems();
      return allPurchaseItems
          .where(
            (item) =>
                item.catalogId != null && catalogIds.contains(item.catalogId),
          )
          .map((model) => model.toEntity())
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch purchase items by category: $e');
    }
  }

  @override
  Future<List<PurchaseList>> getPurchaseListsByDateRange(
    DateTime start,
    DateTime end,
  ) async {
    try {
      final range = DateTimeUtils.createRange(start, end);
      final purchaseListModels = await purchaseDao.getListsByDateRange(
        range.start,
        range.end,
      );
      return purchaseListModels.map((item) => item.toEntity()).toList();
    } catch (e) {
      throw Exception('Failed to fetch purchase lists by date range: $e');
    }
  }

  @override
  Future<List<PurchaseList>> getPurchaseListsCreatedToday() async {
    try {
      final purchaseListModels = await purchaseDao.getListsCreatedToday(
        DateTimeUtils.todayStartMillis,
      );
      return purchaseListModels.map((item) => item.toEntity()).toList();
    } catch (e) {
      throw Exception('Failed to fetch today\'s purchase lists: $e');
    }
  }

  @override
  Future<List<PurchaseList>> getPurchaseListsCreatedThisWeek() async {
    try {
      final purchaseListModels = await purchaseDao.getListsCreatedThisWeek(
        DateTimeUtils.weekStartMillis,
      );
      return purchaseListModels.map((item) => item.toEntity()).toList();
    } catch (e) {
      throw Exception('Failed to fetch this week\'s purchase lists: $e');
    }
  }

  @override
  Future<List<PurchaseList>> getPurchaseListsCreatedThisMonth() async {
    try {
      final purchaseListModels = await purchaseDao.getListsCreatedThisMonth(
        DateTimeUtils.monthStartMillis,
      );
      return purchaseListModels.map((item) => item.toEntity()).toList();
    } catch (e) {
      throw Exception('Failed to fetch this month\'s purchase lists: $e');
    }
  }
}
