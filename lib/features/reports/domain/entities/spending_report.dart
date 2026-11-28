import 'package:equatable/equatable.dart';

/// Supported aggregation periods for spending analytics reports.
enum ReportPeriod {
  weekly,
  monthly,
}

/// A single time-bucketed spending data point (a day in a weekly report,
/// or a week slice in a monthly report).
class PeriodSpendingPoint extends Equatable {
  /// Short display label for the x-axis (e.g. 'Mon', 'Tue' or 'W1', 'W2').
  final String label;

  /// Start date represented by this bucket.
  final DateTime date;

  /// Total amount spent within this bucket.
  final double amount;

  /// Total budget allocated to lists created within this bucket.
  final double budget;

  const PeriodSpendingPoint({
    required this.label,
    required this.date,
    required this.amount,
    this.budget = 0.0,
  });

  @override
  List<Object?> get props => [label, date, amount, budget];
}

/// Aggregated spending totals for a single grocery category.
class CategorySpending extends Equatable {
  /// Category identifier, or `null` for uncategorized items.
  final int? categoryId;

  /// Display name of the category (defaults to `'Uncategorized'`).
  final String categoryName;

  /// Total amount spent in this category for the report range.
  final double amount;

  /// Share of total period spending as a percentage (`0.0` to `100.0`).
  final double percentage;

  /// Number of purchased items contributing to this category.
  final int itemCount;

  const CategorySpending({
    this.categoryId,
    required this.categoryName,
    required this.amount,
    required this.percentage,
    required this.itemCount,
  });

  @override
  List<Object?> get props => [
        categoryId,
        categoryName,
        amount,
        percentage,
        itemCount,
      ];
}

/// Complete aggregated spending analytics report for a weekly or monthly window.
class SpendingReport extends Equatable {
  /// Selected report period.
  final ReportPeriod period;

  /// Inclusive start timestamp of the reporting window.
  final DateTime rangeStart;

  /// Inclusive end timestamp of the reporting window.
  final DateTime rangeEnd;

  /// Total spend across all purchased items with positive prices in the window.
  final double totalSpent;

  /// Sum of budgets from purchase lists created in the window.
  final double totalBudget;

  /// Total count of purchased items belonging to lists in the window.
  final int purchasedItemCount;

  /// Total count of completed purchase lists in the window.
  final int completedListCount;

  /// Ordered time-series buckets for the spending bar chart.
  final List<PeriodSpendingPoint> timelinePoints;

  /// Spending grouped by category, sorted descending by [CategorySpending.amount].
  final List<CategorySpending> categoryBreakdown;

  const SpendingReport({
    required this.period,
    required this.rangeStart,
    required this.rangeEnd,
    required this.totalSpent,
    required this.totalBudget,
    required this.purchasedItemCount,
    required this.completedListCount,
    required this.timelinePoints,
    required this.categoryBreakdown,
  });

  /// Percentage of [totalBudget] spent (`0.0` when no budget is configured).
  double get budgetUtilization =>
      totalBudget > 0 ? (totalSpent / totalBudget) * 100.0 : 0.0;

  /// Whether any spending, budget, purchased items, or completed lists exist.
  bool get hasData =>
      totalSpent > 0 ||
      totalBudget > 0 ||
      purchasedItemCount > 0 ||
      completedListCount > 0;

  /// Whether there is non-zero monetary spending recorded in this report.
  bool get hasSpending => totalSpent > 0;

  /// Whether at least one list in this report has a positive budget.
  bool get hasBudget => totalBudget > 0;

  @override
  List<Object?> get props => [
        period,
        rangeStart,
        rangeEnd,
        totalSpent,
        totalBudget,
        purchasedItemCount,
        completedListCount,
        timelinePoints,
        categoryBreakdown,
      ];
}
