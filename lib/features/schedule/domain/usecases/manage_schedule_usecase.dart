import 'package:dartz/dartz.dart';
import 'package:grocery_planner_app/core/error/exceptions.dart';
import 'package:grocery_planner_app/features/schedule/domain/repositories/schedule_repository.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/purchase_schedule.dart';

/// Consolidated use case for creating, updating, deleting, and toggling schedules.
class ManageScheduleUsecase {
  final ScheduleRepository repository;

  ManageScheduleUsecase(this.repository);

  /// Adds a new shopping schedule.
  Future<Either<AppException, PurchaseSchedule>> add(
    PurchaseSchedule schedule,
  ) {
    return repository.addSchedule(schedule);
  }

  /// Updates an existing shopping schedule.
  Future<Either<AppException, PurchaseSchedule>> update(
    PurchaseSchedule schedule,
  ) {
    return repository.updateSchedule(schedule);
  }

  /// Deletes a shopping schedule by [id].
  Future<Either<AppException, void>> delete(int id) {
    return repository.deleteSchedule(id);
  }

  /// Toggles the completion status of [schedule].
  Future<Either<AppException, PurchaseSchedule>> toggleCompleted(
    PurchaseSchedule schedule,
  ) {
    return repository.updateSchedule(
      schedule.copyWith(isCompleted: !schedule.isCompleted),
    );
  }

  /// Marks [schedule] completed and, when recurring, spawns the next occurrence.
  Future<
          Either<AppException,
              ({PurchaseSchedule updated, PurchaseSchedule? nextOccurrence})>>
      completeAndRecur(PurchaseSchedule schedule) {
    return repository.completeAndRecurSchedule(schedule);
  }
}
