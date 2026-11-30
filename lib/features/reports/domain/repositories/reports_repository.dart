import 'package:dartz/dartz.dart';
import 'package:grocery_planner_app/core/error/exceptions.dart';
import 'package:grocery_planner_app/features/reports/domain/entities/price_trend_report.dart';
import 'package:grocery_planner_app/features/reports/domain/entities/spending_report.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/catalog_item.dart';

/// Repository contract for spending reports and price-trend analytics.
abstract class ReportsRepository {
  /// Generates an aggregated [SpendingReport] for the specified [period].
  ///
  /// When [referenceDate] is omitted, defaults to `DateTime.now()`.
  Future<Either<AppException, SpendingReport>> getSpendingReport({
    required ReportPeriod period,
    DateTime? referenceDate,
  });

  /// Returns catalog items that have recorded price history.
  Future<Either<AppException, List<CatalogItem>>> getTrackedPriceCatalogItems();

  /// Computes historical price fluctuation metrics for [catalogId].
  Future<Either<AppException, PriceTrendReport>> getPriceTrendForItem(
    int catalogId,
  );
}
