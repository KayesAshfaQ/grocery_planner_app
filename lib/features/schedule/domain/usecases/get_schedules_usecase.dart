import 'package:dartz/dartz.dart';
import 'package:grocery_planner_app/core/error/exceptions.dart';
import 'package:grocery_planner_app/features/schedule/domain/repositories/schedule_repository.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/purchase_schedule.dart';

/// Consolidated use case for retrieving shopping schedules.
class GetSchedulesUsecase {
  final ScheduleRepository repository;

  GetSchedulesUsecase(this.repository);

  /// Retrieves all shopping schedules.
  Future<Either<AppException, List<PurchaseSchedule>>> call() {
    return repository.getSchedules();
  }

  /// Retrieves a specific shopping schedule by [id].
  Future<Either<AppException, PurchaseSchedule>> byId(int id) {
    return repository.getScheduleById(id);
  }

  /// Retrieves upcoming incomplete shopping schedules.
  Future<Either<AppException, List<PurchaseSchedule>>> upcoming() {
    return repository.getUpcomingSchedules();
  }
}
