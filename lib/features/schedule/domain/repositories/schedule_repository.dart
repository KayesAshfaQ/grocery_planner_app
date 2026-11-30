import 'package:dartz/dartz.dart';
import 'package:grocery_planner_app/core/error/exceptions.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/purchase_schedule.dart';

/// Repository contract for managing shopping schedules.
abstract class ScheduleRepository {
  /// Retrieves all shopping schedules ordered with incomplete upcoming trips first.
  Future<Either<AppException, List<PurchaseSchedule>>> getSchedules();

  /// Retrieves a single shopping schedule by its [id].
  Future<Either<AppException, PurchaseSchedule>> getScheduleById(int id);

  /// Retrieves incomplete shopping schedules from now onwards.
  Future<Either<AppException, List<PurchaseSchedule>>> getUpcomingSchedules();

  /// Creates a new shopping schedule and coordinates its reminder notification.
  Future<Either<AppException, PurchaseSchedule>> addSchedule(
    PurchaseSchedule schedule,
  );

  /// Updates an existing shopping schedule and syncs its reminder notification.
  Future<Either<AppException, PurchaseSchedule>> updateSchedule(
    PurchaseSchedule schedule,
  );

  /// Marks [schedule] completed and, if recurring, clones the linked list and
  /// schedules the next occurrence.
  Future<
          Either<AppException,
              ({PurchaseSchedule updated, PurchaseSchedule? nextOccurrence})>>
      completeAndRecurSchedule(PurchaseSchedule schedule);

  /// Deletes a shopping schedule by [id] and cancels any associated reminder.
  Future<Either<AppException, void>> deleteSchedule(int id);
}
