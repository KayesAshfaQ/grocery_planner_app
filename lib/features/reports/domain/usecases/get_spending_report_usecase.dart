import 'package:dartz/dartz.dart';
import 'package:grocery_planner_app/core/error/exceptions.dart';
import 'package:grocery_planner_app/features/reports/domain/entities/spending_report.dart';
import 'package:grocery_planner_app/features/reports/domain/repositories/reports_repository.dart';

/// Use case for retrieving a weekly or monthly spending analytics report.
class GetSpendingReportUsecase {
  final ReportsRepository repository;

  const GetSpendingReportUsecase(this.repository);

  Future<Either<AppException, SpendingReport>> call({
    required ReportPeriod period,
    DateTime? referenceDate,
  }) {
    return repository.getSpendingReport(
      period: period,
      referenceDate: referenceDate,
    );
  }
}
