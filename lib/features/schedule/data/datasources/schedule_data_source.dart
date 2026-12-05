import 'package:grocery_planner_app/core/db/dao/purchase_dao.dart';
import 'package:grocery_planner_app/core/db/dao/schedule_dao.dart';
import 'package:grocery_planner_app/features/shared/data/models/purchase_item_model.dart';
import 'package:grocery_planner_app/features/shared/data/models/purchase_list_model.dart';
import 'package:grocery_planner_app/features/shared/data/models/purchase_schedule.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/purchase_list.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/purchase_schedule.dart';

/// Local data source interface for shopping schedules.
abstract class ScheduleDataSource {
  /// Fetches all schedules with their linked purchase lists hydrated.
  Future<List<PurchaseSchedule>> getSchedules();

  /// Fetches a single schedule by [id] with its linked purchase list hydrated.
  Future<PurchaseSchedule> getScheduleById(int id);

  /// Fetches upcoming incomplete schedules with linked purchase lists hydrated.
  Future<List<PurchaseSchedule>> getUpcomingSchedules();

  /// Persists a new schedule and returns the hydrated entity with generated ID.
  Future<PurchaseSchedule> addSchedule(PurchaseSchedule schedule);

  /// Updates an existing schedule and returns the hydrated entity.
  Future<PurchaseSchedule> updateSchedule(PurchaseSchedule schedule);

  /// Deletes a schedule by [id].
  Future<void> deleteSchedule(int id);

  /// Clones [sourceListId] and its items (all reset to unpurchased) for a recurring trip.
  Future<int> clonePurchaseListForNextTrip(int sourceListId);
}

/// Floor-backed local implementation of [ScheduleDataSource].
class ScheduleLocalDataSourceImpl implements ScheduleDataSource {
  final ScheduleDao scheduleDao;
  final PurchaseDao purchaseDao;

  ScheduleLocalDataSourceImpl({
    required this.scheduleDao,
    required this.purchaseDao,
  });

  /// Hydrates a [PurchaseList] (including its items) for [listId].
  Future<PurchaseList?> _loadHydratedPurchaseList(
    int listId, {
    Map<int, PurchaseList?>? cache,
  }) async {
    if (cache != null && cache.containsKey(listId)) {
      return cache[listId];
    }

    final listModel = await purchaseDao.getListById(listId);
    if (listModel == null) {
      cache?[listId] = null;
      return null;
    }

    final itemModels = await purchaseDao.getAllItemsByListId(listId);
    final items = itemModels.map((item) => item.toEntity()).toList();
    final hydrated = listModel.toEntity(purchaseItems: items);
    cache?[listId] = hydrated;
    return hydrated;
  }

  /// Hydrates a list of [PurchaseScheduleModel] records into domain entities.
  Future<List<PurchaseSchedule>> _hydrateModels(
    List<PurchaseScheduleModel> models,
  ) async {
    final listCache = <int, PurchaseList?>{};
    final results = <PurchaseSchedule>[];
    for (final model in models) {
      final purchaseList = await _loadHydratedPurchaseList(
        model.listId,
        cache: listCache,
      );
      results.add(model.toEntity(purchaseList: purchaseList));
    }
    return results;
  }

  @override
  Future<List<PurchaseSchedule>> getSchedules() async {
    try {
      final models = await scheduleDao.getAllSchedules();
      return await _hydrateModels(models);
    } catch (e) {
      throw Exception('Failed to fetch schedules: $e');
    }
  }

  @override
  Future<PurchaseSchedule> getScheduleById(int id) async {
    try {
      final model = await scheduleDao.getScheduleById(id);
      if (model == null) {
        throw Exception('Schedule not found with ID: $id');
      }
      final purchaseList = await _loadHydratedPurchaseList(model.listId);
      return model.toEntity(purchaseList: purchaseList);
    } catch (e) {
      throw Exception('Failed to fetch schedule by ID: $e');
    }
  }

  @override
  Future<List<PurchaseSchedule>> getUpcomingSchedules() async {
    try {
      final nowMillis = DateTime.now().millisecondsSinceEpoch;
      final models = await scheduleDao.getUpcomingSchedules(nowMillis);
      return await _hydrateModels(models);
    } catch (e) {
      throw Exception('Failed to fetch upcoming schedules: $e');
    }
  }

  @override
  Future<PurchaseSchedule> addSchedule(PurchaseSchedule schedule) async {
    try {
      final model = PurchaseScheduleModel.fromEntity(schedule);
      final insertedId = await scheduleDao.insertSchedule(model);
      final purchaseList = await _loadHydratedPurchaseList(schedule.listId);
      return PurchaseSchedule(
        id: insertedId,
        listId: schedule.listId,
        marketDate: schedule.marketDate,
        notifyAt: schedule.notifyAt,
        storeAddress: schedule.storeAddress,
        note: schedule.note,
        isCompleted: schedule.isCompleted,
        recurrence: schedule.recurrence,
        purchaseList: purchaseList,
      );
    } catch (e) {
      throw Exception('Failed to add schedule: $e');
    }
  }

  @override
  Future<PurchaseSchedule> updateSchedule(PurchaseSchedule schedule) async {
    try {
      if (schedule.id == null) {
        throw Exception('Cannot update a schedule without an ID');
      }
      final model = PurchaseScheduleModel.fromEntity(schedule);
      await scheduleDao.updateSchedule(model);
      final purchaseList = await _loadHydratedPurchaseList(schedule.listId);
      return PurchaseSchedule(
        id: schedule.id,
        listId: schedule.listId,
        marketDate: schedule.marketDate,
        notifyAt: schedule.notifyAt,
        storeAddress: schedule.storeAddress,
        note: schedule.note,
        isCompleted: schedule.isCompleted,
        recurrence: schedule.recurrence,
        purchaseList: purchaseList,
      );
    } catch (e) {
      throw Exception('Failed to update schedule: $e');
    }
  }

  @override
  Future<void> deleteSchedule(int id) async {
    try {
      await scheduleDao.deleteScheduleById(id);
    } catch (e) {
      throw Exception('Failed to delete schedule: $e');
    }
  }

  @override
  Future<int> clonePurchaseListForNextTrip(int sourceListId) async {
    try {
      final sourceList = await purchaseDao.getListById(sourceListId);
      if (sourceList == null) {
        throw Exception(
          'Source purchase list not found with ID: $sourceListId',
        );
      }

      final newListId = await purchaseDao.insertList(
        PurchaseListModel(
          name: sourceList.name,
          budget: sourceList.budget,
          currencySymbol: sourceList.currencySymbol,
          note: sourceList.note,
          isCompleted: false,
          createdAt: DateTime.now(),
        ),
      );

      final sourceItems = await purchaseDao.getAllItemsByListId(sourceListId);
      if (sourceItems.isNotEmpty) {
        final clonedItems = sourceItems
            .map(
              (item) => PurchaseItemModel(
                listId: newListId,
                catalogId: item.catalogId,
                customName: item.customName,
                quantity: item.quantity,
                unitPrice: item.unitPrice,
                unit: item.unit,
                note: item.note,
                isPurchased: false,
                purchasedAt: null,
              ),
            )
            .toList();
        await purchaseDao.insertItems(clonedItems);
      }

      return newListId;
    } catch (e) {
      throw Exception('Failed to clone purchase list for recurring trip: $e');
    }
  }
}
