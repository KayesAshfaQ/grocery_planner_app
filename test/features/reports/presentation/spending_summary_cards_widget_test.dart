import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_planner_app/config/theme/app_theme.dart';
import 'package:grocery_planner_app/core/extensions/datetime_extension.dart';
import 'package:grocery_planner_app/features/reports/domain/entities/spending_report.dart';
import 'package:grocery_planner_app/features/reports/presentation/widgets/spending_summary_cards.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
    'SpendingSummaryCards displays range-aware subtitle for current vs historical periods',
    (tester) async {
      final now = DateTime.now();
      final currentWeek = SpendingReport(
        period: ReportPeriod.weekly,
        rangeStart: now.startOfWeek,
        rangeEnd: now.startOfWeek.add(const Duration(days: 6)),
        totalSpent: 100,
        totalBudget: 200,
        purchasedItemCount: 3,
        completedListCount: 1,
        timelinePoints: const [],
        categoryBreakdown: const [],
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: SpendingSummaryCards(
              report: currentWeek,
              currencySymbol: '৳',
            ),
          ),
        ),
      );
      expect(find.text('This week'), findsOneWidget);

      final lastWeekStart = now.startOfWeek.subtract(const Duration(days: 7));
      final pastWeek = SpendingReport(
        period: ReportPeriod.weekly,
        rangeStart: lastWeekStart,
        rangeEnd: lastWeekStart.add(const Duration(days: 6)),
        totalSpent: 80,
        totalBudget: 200,
        purchasedItemCount: 2,
        completedListCount: 1,
        timelinePoints: const [],
        categoryBreakdown: const [],
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: SpendingSummaryCards(report: pastWeek, currencySymbol: '৳'),
          ),
        ),
      );
      expect(find.text('Selected week'), findsOneWidget);

      final pastMonthStart = DateTime(now.year - 1, now.month, 1);
      final pastMonth = SpendingReport(
        period: ReportPeriod.monthly,
        rangeStart: pastMonthStart,
        rangeEnd: DateTime(pastMonthStart.year, pastMonthStart.month + 1, 0),
        totalSpent: 300,
        totalBudget: 500,
        purchasedItemCount: 5,
        completedListCount: 2,
        timelinePoints: const [],
        categoryBreakdown: const [],
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: SpendingSummaryCards(report: pastMonth, currencySymbol: '৳'),
          ),
        ),
      );
      expect(find.text('Selected month'), findsOneWidget);
    },
  );
}
