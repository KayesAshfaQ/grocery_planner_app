import 'package:dartz/dartz.dart';
import 'package:grocery_planner_app/core/error/exceptions.dart';
import 'package:grocery_planner_app/features/purchase_list/domain/repositories/purchase_repository.dart';

/// Use case for removing a purchase list and inspecting linked schedules
class RemovePurchaseListUsecase {
  /// The purchase list repository
  final PurchaseRepository repository;

  /// Creates a new RemovePurchaseList use case
  RemovePurchaseListUsecase(this.repository);

  /// Removes a purchase list (with cascade cleanup)
  Future<Either<AppException, void>> call(int id) async {
    return repository.deletePurchaseList(id);
  }

  /// Returns count of schedules referencing [listId]
  Future<Either<AppException, int>> getLinkedScheduleCount(int listId) async {
    return repository.getLinkedScheduleCount(listId);
  }
}
