import 'package:dartz/dartz.dart';
import 'package:grocery_planner_app/core/error/exceptions.dart';
import 'package:grocery_planner_app/features/reports/data/datasources/reports_data_source.dart';
import 'package:grocery_planner_app/features/reports/domain/entities/spending_report.dart';
import 'package:grocery_planner_app/features/reports/domain/repositories/reports_repository.dart';

/// Concrete implementation of [ReportsRepository] wrapping [ReportsDataSource].
class ReportsRepositoryImpl implements ReportsRepository {
  final ReportsDataSource dataSource;

  const ReportsRepositoryImpl({required this.dataSource});

  @override
  Future<Either<AppException, SpendingReport>> getSpendingReport({
    required ReportPeriod period,
    DateTime? referenceDate,
  }) async {
    try {
      final report = await dataSource.getSpendingReport(
        period: period,
        referenceDate: referenceDate,
      );
      return Right(report);
    } catch (error) {
      return Left(AppException(message: error.toString()));
    }
  }
}
