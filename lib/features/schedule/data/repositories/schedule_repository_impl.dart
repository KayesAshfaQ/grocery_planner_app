import 'package:dartz/dartz.dart';
import 'package:grocery_planner_app/core/error/exceptions.dart';
import 'package:grocery_planner_app/core/extensions/datetime_extension.dart';
import 'package:grocery_planner_app/core/services/notification_service.dart';
import 'package:grocery_planner_app/features/schedule/data/datasources/schedule_data_source.dart';
import 'package:grocery_planner_app/features/schedule/domain/repositories/schedule_repository.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/purchase_schedule.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/schedule_recurrence.dart';

/// Repository implementation for shopping schedules that also coordinates
/// local reminder notifications via [NotificationService].
class ScheduleRepositoryImpl implements ScheduleRepository {
  final ScheduleDataSource dataSource;
  final NotificationService notificationService;

  ScheduleRepositoryImpl({
    required this.dataSource,
    required this.notificationService,
  });

  /// Schedules or cancels the local reminder notification for [schedule].
  Future<void> _syncNotification(PurchaseSchedule schedule) async {
    final scheduleId = schedule.id;
    if (scheduleId == null) return;

    if (!schedule.isCompleted && schedule.notifyAt != null) {
      final listName = schedule.purchaseList?.name?.trim();
      final title = (listName != null && listName.isNotEmpty)
          ? 'Shopping Reminder: $listName'
          : 'Grocery Shopping Reminder';

      final address = schedule.storeAddress?.trim();
      final locationSuffix = (address != null && address.isNotEmpty)
          ? ' at $address'
          : '';
      final body =
          'Scheduled for ${schedule.marketDate.displayDateTime}$locationSuffix';

      await notificationService.scheduleShoppingReminder(
        id: scheduleId,
        title: title,
        body: body,
        scheduledAt: schedule.notifyAt!,
        payload: '/schedule-list/$scheduleId',
      );
    } else {
      await notificationService.cancelReminder(scheduleId);
    }
  }

  @override
  Future<Either<AppException, List<PurchaseSchedule>>> getSchedules() async {
    try {
      final schedules = await dataSource.getSchedules();
      return Right(schedules);
    } catch (error) {
      return Left(AppException(message: error.toString()));
    }
  }

  @override
  Future<Either<AppException, PurchaseSchedule>> getScheduleById(int id) async {
    try {
      final schedule = await dataSource.getScheduleById(id);
      return Right(schedule);
    } catch (error) {
      return Left(AppException(message: error.toString()));
    }
  }

  @override
  Future<Either<AppException, List<PurchaseSchedule>>>
  getUpcomingSchedules() async {
    try {
      final schedules = await dataSource.getUpcomingSchedules();
      return Right(schedules);
    } catch (error) {
      return Left(AppException(message: error.toString()));
    }
  }

  @override
  Future<Either<AppException, PurchaseSchedule>> addSchedule(
    PurchaseSchedule schedule,
  ) async {
    try {
      final created = await dataSource.addSchedule(schedule);
      await _syncNotification(created);
      return Right(created);
    } catch (error) {
      return Left(AppException(message: error.toString()));
    }
  }

  @override
  Future<Either<AppException, PurchaseSchedule>> updateSchedule(
    PurchaseSchedule schedule,
  ) async {
    try {
      final updated = await dataSource.updateSchedule(schedule);
      await _syncNotification(updated);
      return Right(updated);
    } catch (error) {
      return Left(AppException(message: error.toString()));
    }
  }

  @override
  Future<
    Either<
      AppException,
      ({PurchaseSchedule updated, PurchaseSchedule? nextOccurrence})
    >
  >
  completeAndRecurSchedule(PurchaseSchedule schedule) async {
    try {
      final completed = await dataSource.updateSchedule(
        schedule.copyWith(isCompleted: true),
      );
      await _syncNotification(completed);

      if (schedule.recurrence == ScheduleRecurrence.none) {
        return Right((updated: completed, nextOccurrence: null));
      }

      final nextMarketDate = schedule.recurrence.nextOccurrence(
        schedule.marketDate,
      );
      final nextNotifyAt = schedule.notifyAt != null
          ? nextMarketDate.subtract(
              schedule.marketDate.difference(schedule.notifyAt!),
            )
          : null;

      final clonedListId = await dataSource.clonePurchaseListForNextTrip(
        schedule.listId,
      );
      final nextOccurrence = await dataSource.addSchedule(
        PurchaseSchedule(
          listId: clonedListId,
          marketDate: nextMarketDate,
          notifyAt: nextNotifyAt,
          storeAddress: schedule.storeAddress,
          note: schedule.note,
          isCompleted: false,
          recurrence: schedule.recurrence,
        ),
      );
      await _syncNotification(nextOccurrence);

      return Right((updated: completed, nextOccurrence: nextOccurrence));
    } catch (error) {
      return Left(AppException(message: error.toString()));
    }
  }

  @override
  Future<Either<AppException, void>> deleteSchedule(int id) async {
    try {
      await dataSource.deleteSchedule(id);
      await notificationService.cancelReminder(id);
      return const Right(null);
    } catch (error) {
      return Left(AppException(message: error.toString()));
    }
  }
}
