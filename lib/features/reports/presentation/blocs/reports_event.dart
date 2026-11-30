part of 'reports_bloc.dart';

/// Base event class for [ReportsBloc].
abstract class ReportsEvent extends Equatable {
  const ReportsEvent();

  @override
  List<Object?> get props => [];
}

/// Loads (or refreshes) the spending report for [period] and [referenceDate].
class LoadSpendingReportEvent extends ReportsEvent {
  final ReportPeriod period;
  final DateTime? referenceDate;
  final bool isRefresh;

  const LoadSpendingReportEvent({
    this.period = ReportPeriod.weekly,
    this.referenceDate,
    this.isRefresh = false,
  });

  @override
  List<Object?> get props => [period, referenceDate, isRefresh];
}

/// Switches between [ReportPeriod.weekly] and [ReportPeriod.monthly].
class ChangeReportPeriodEvent extends ReportsEvent {
  final ReportPeriod period;

  const ChangeReportPeriodEvent(this.period);

  @override
  List<Object?> get props => [period];
}

/// Navigates the current report window forward (`delta > 0`) or backward (`delta < 0`).
class NavigateReportDateEvent extends ReportsEvent {
  final int delta;

  const NavigateReportDateEvent(this.delta);

  @override
  List<Object?> get props => [delta];
}

/// Selects a tracked catalog item to display its price history trend chart.
class SelectPriceTrendItemEvent extends ReportsEvent {
  final int catalogId;

  const SelectPriceTrendItemEvent(this.catalogId);

  @override
  List<Object?> get props => [catalogId];
}
