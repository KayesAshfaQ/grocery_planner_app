import 'package:grocery_planner_app/core/db/dao/catalog_item_dao.dart';
import 'package:grocery_planner_app/core/db/dao/category_dao.dart';
import 'package:grocery_planner_app/core/db/dao/purchase_dao.dart';
import 'package:grocery_planner_app/core/extensions/datetime_extension.dart';
import 'package:grocery_planner_app/features/reports/domain/entities/spending_report.dart';
import 'package:grocery_planner_app/features/shared/data/models/catalog_item_model.dart';
import 'package:grocery_planner_app/features/shared/data/models/category_model.dart';
import 'package:grocery_planner_app/features/shared/data/models/purchase_list_model.dart';

/// Data source interface for spending analytics aggregation.
abstract class ReportsDataSource {
  /// Computes a [SpendingReport] for the given [period] anchored at [referenceDate].
  Future<SpendingReport> getSpendingReport({
    required ReportPeriod period,
    DateTime? referenceDate,
  });
}

/// Local SQLite implementation of [ReportsDataSource] powered by Floor DAOs.
class ReportsLocalDataSourceImpl implements ReportsDataSource {
  final PurchaseDao purchaseDao;
  final CatalogItemDao catalogItemDao;
  final CategoryDao categoryDao;

  static const List<String> _weekdayLabels = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  static const String _uncategorizedLabel = 'Uncategorized';

  const ReportsLocalDataSourceImpl({
    required this.purchaseDao,
    required this.catalogItemDao,
    required this.categoryDao,
  });

  @override
  Future<SpendingReport> getSpendingReport({
    required ReportPeriod period,
    DateTime? referenceDate,
  }) async {
    final ref = referenceDate ?? DateTime.now();
    final (:rangeStart, :rangeEnd, :bucketLabels, :bucketDates) =
        _buildTimeRange(period, ref);

    final listsInRange = await purchaseDao.getListsByDateRange(
      rangeStart.millisecondsSinceEpoch,
      rangeEnd.millisecondsSinceEpoch,
    );
    final allItems = await purchaseDao.getAllItems();
    final catalogItems = await catalogItemDao.getAllItems();
    final categories = await categoryDao.getAllItems();

    final listsById = <int, PurchaseListModel>{
      for (final list in listsInRange)
        if (list.id != null) list.id!: list,
    };
    final catalogById = <int, CatalogItemModel>{
      for (final item in catalogItems)
        if (item.id != null) item.id!: item,
    };
    final categoryById = <int, CategoryModel>{
      for (final category in categories)
        if (category.id != null) category.id!: category,
    };

    final bucketAmounts = List<double>.filled(bucketLabels.length, 0.0);
    final bucketBudgets = List<double>.filled(bucketLabels.length, 0.0);

    double totalBudget = 0.0;
    int completedListCount = 0;

    for (final list in listsInRange) {
      if (list.isCompleted == true) {
        completedListCount++;
      }
      final budget = list.budget;
      if (budget != null && budget > 0) {
        totalBudget += budget;
        final listDate = _clampDate(
          list.createdAt ?? rangeStart,
          rangeStart,
          rangeEnd,
        );
        final bucketIndex = _bucketIndexForDate(
          date: listDate,
          period: period,
          bucketCount: bucketLabels.length,
        );
        bucketBudgets[bucketIndex] += budget;
      }
    }

    double totalSpent = 0.0;
    int purchasedItemCount = 0;
    final categoryTotals = <int?, _CategoryAccumulator>{};

    for (final item in allItems) {
      final list = listsById[item.listId];
      if (list == null || !item.isPurchased) {
        continue;
      }

      purchasedItemCount++;

      final unitPrice = item.unitPrice;
      if (unitPrice == null || unitPrice <= 0 || item.quantity <= 0) {
        continue;
      }

      final itemCost = unitPrice * item.quantity;
      totalSpent += itemCost;

      final parsedPurchasedAt =
          item.purchasedAt != null ? DateTime.tryParse(item.purchasedAt!) : null;
      final effectiveDate = _clampDate(
        parsedPurchasedAt ?? list.createdAt ?? rangeStart,
        rangeStart,
        rangeEnd,
      );
      final bucketIndex = _bucketIndexForDate(
        date: effectiveDate,
        period: period,
        bucketCount: bucketLabels.length,
      );
      bucketAmounts[bucketIndex] += itemCost;

      final catalogItem =
          item.catalogId != null ? catalogById[item.catalogId!] : null;
      final categoryModel = catalogItem?.categoryId != null
          ? categoryById[catalogItem!.categoryId!]
          : null;
      final trimmedName = categoryModel?.name?.trim();
      final categoryName = (trimmedName != null && trimmedName.isNotEmpty)
          ? trimmedName
          : _uncategorizedLabel;
      final groupKey = categoryModel?.id;

      final accumulator = categoryTotals.putIfAbsent(
        groupKey,
        () => _CategoryAccumulator(
          categoryId: groupKey,
          categoryName: categoryName,
        ),
      );
      accumulator.amount += itemCost;
      accumulator.itemCount += 1;
    }

    final timelinePoints = List<PeriodSpendingPoint>.generate(
      bucketLabels.length,
      (index) => PeriodSpendingPoint(
        label: bucketLabels[index],
        date: bucketDates[index],
        amount: bucketAmounts[index],
        budget: bucketBudgets[index],
      ),
    );

    final categoryBreakdown = categoryTotals.values
        .map(
          (acc) => CategorySpending(
            categoryId: acc.categoryId,
            categoryName: acc.categoryName,
            amount: acc.amount,
            percentage: totalSpent > 0 ? (acc.amount / totalSpent) * 100.0 : 0.0,
            itemCount: acc.itemCount,
          ),
        )
        .toList()
      ..sort((a, b) {
        final amountComparison = b.amount.compareTo(a.amount);
        if (amountComparison != 0) return amountComparison;
        return a.categoryName.compareTo(b.categoryName);
      });

    return SpendingReport(
      period: period,
      rangeStart: rangeStart,
      rangeEnd: rangeEnd,
      totalSpent: totalSpent,
      totalBudget: totalBudget,
      purchasedItemCount: purchasedItemCount,
      completedListCount: completedListCount,
      timelinePoints: timelinePoints,
      categoryBreakdown: categoryBreakdown,
    );
  }

  ({
    DateTime rangeStart,
    DateTime rangeEnd,
    List<String> bucketLabels,
    List<DateTime> bucketDates,
  }) _buildTimeRange(ReportPeriod period, DateTime ref) {
    if (period == ReportPeriod.weekly) {
      final start = ref.startOfWeek;
      final end = DateTime(start.year, start.month, start.day + 6).endOfDay;
      final dates = List<DateTime>.generate(
        7,
        (i) => DateTime(start.year, start.month, start.day + i),
      );
      return (
        rangeStart: start,
        rangeEnd: end,
        bucketLabels: _weekdayLabels,
        bucketDates: dates,
      );
    }

    final start = ref.startOfMonth;
    final daysInMonth = DateTime(ref.year, ref.month + 1, 0).day;
    final end = DateTime(ref.year, ref.month, daysInMonth).endOfDay;
    final bucketCount = daysInMonth > 28 ? 5 : 4;
    final labels = List<String>.generate(bucketCount, (i) => 'W${i + 1}');
    final dates = List<DateTime>.generate(
      bucketCount,
      (i) => DateTime(ref.year, ref.month, 1 + (i * 7)),
    );

    return (
      rangeStart: start,
      rangeEnd: end,
      bucketLabels: labels,
      bucketDates: dates,
    );
  }

  DateTime _clampDate(DateTime date, DateTime min, DateTime max) {
    if (date.isBefore(min)) return min;
    if (date.isAfter(max)) return max;
    return date;
  }

  int _bucketIndexForDate({
    required DateTime date,
    required ReportPeriod period,
    required int bucketCount,
  }) {
    if (period == ReportPeriod.weekly) {
      return (date.weekday - 1).clamp(0, bucketCount - 1);
    }
    return ((date.day - 1) ~/ 7).clamp(0, bucketCount - 1);
  }
}

class _CategoryAccumulator {
  final int? categoryId;
  final String categoryName;
  double amount = 0.0;
  int itemCount = 0;

  _CategoryAccumulator({
    required this.categoryId,
    required this.categoryName,
  });
}
