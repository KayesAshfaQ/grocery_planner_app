import 'package:dartz/dartz.dart';
import 'package:grocery_planner_app/core/error/exceptions.dart';
import 'package:grocery_planner_app/features/reports/domain/entities/price_trend_report.dart';
import 'package:grocery_planner_app/features/reports/domain/repositories/reports_repository.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/catalog_item.dart';

/// Use case for querying tracked catalog items and their price history trends.
class GetPriceTrendUsecase {
  final ReportsRepository repository;

  const GetPriceTrendUsecase(this.repository);

  Future<Either<AppException, List<CatalogItem>>> getTrackedItems() {
    return repository.getTrackedPriceCatalogItems();
  }

  Future<Either<AppException, PriceTrendReport>> call(int catalogId) {
    return repository.getPriceTrendForItem(catalogId);
  }
}
