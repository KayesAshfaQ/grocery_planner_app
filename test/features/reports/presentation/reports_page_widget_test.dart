import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_planner_app/config/theme/app_theme.dart';
import 'package:grocery_planner_app/core/extensions/datetime_extension.dart';
import 'package:grocery_planner_app/features/reports/domain/entities/spending_report.dart';
import 'package:grocery_planner_app/features/reports/presentation/blocs/reports_bloc.dart';
import 'package:grocery_planner_app/features/reports/presentation/pages/reports_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class MockReportsBloc extends MockBloc<ReportsEvent, ReportsState>
    implements ReportsBloc {}

void main() {
  late MockReportsBloc mockReportsBloc;

  setUp(() {
    mockReportsBloc = MockReportsBloc();
    final now = DateTime.now();
    final report = SpendingReport(
      period: ReportPeriod.weekly,
      rangeStart: now.startOfWeek,
      rangeEnd: now.startOfWeek.add(const Duration(days: 6)),
      totalSpent: 250,
      totalBudget: 400,
      purchasedItemCount: 6,
      completedListCount: 2,
      timelinePoints: [
        PeriodSpendingPoint(
          label: 'Mon',
          date: now.startOfWeek,
          amount: 120,
          budget: 200,
        ),
        PeriodSpendingPoint(
          label: 'Tue',
          date: now.startOfWeek.add(const Duration(days: 1)),
          amount: 130,
          budget: 200,
        ),
      ],
      categoryBreakdown: const [
        CategorySpending(
          categoryId: 1,
          categoryName: 'Produce',
          amount: 250,
          percentage: 100,
          itemCount: 6,
        ),
      ],
    );
    final loaded = ReportsLoadedState(report);
    when(() => mockReportsBloc.state).thenReturn(loaded);
    when(() => mockReportsBloc.currentPeriod).thenReturn(ReportPeriod.weekly);
    when(() => mockReportsBloc.currentReferenceDate).thenReturn(now);
    whenListen(
      mockReportsBloc,
      Stream<ReportsState>.value(loaded),
      initialState: loaded,
    );
  });

  testWidgets(
    'ReportsPage renders SafeArea, floating/snap SliverAppBar (primary: false), and pinned Date Range header',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: BlocProvider<ReportsBloc>.value(
            value: mockReportsBloc,
            child: const ReportsPage(currencySymbol: '\$'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      final safeArea = tester.widget<SafeArea>(
        find
            .ancestor(
              of: find.byType(CustomScrollView),
              matching: find.byType(SafeArea),
            )
            .first,
      );
      expect(safeArea.top, isTrue);
      expect(safeArea.bottom, isFalse);

      expect(find.byType(CustomScrollView), findsOneWidget);
      final sliverAppBar = tester.widget<SliverAppBar>(
        find.byType(SliverAppBar),
      );
      expect(sliverAppBar.floating, isTrue);
      expect(sliverAppBar.snap, isTrue);
      expect(sliverAppBar.pinned, isFalse);
      expect(sliverAppBar.primary, isFalse);

      final pinnedHeader = tester.widget<SliverPersistentHeader>(
        find.ancestor(
          of: find.byIcon(Icons.chevron_left),
          matching: find.byType(SliverPersistentHeader),
        ),
      );
      expect(pinnedHeader.pinned, isTrue);

      expect(find.text('Reports & Analytics'), findsOneWidget);
      expect(find.text('Weekly'), findsOneWidget);
      expect(find.text('Monthly'), findsOneWidget);
    },
  );

  testWidgets(
    'ReportsPage keeps Date Range header pinned below top SafeArea when scrolled on historical refreshing period without overflow',
    (tester) async {
      final now = DateTime.now();
      final lastWeekStart = now.startOfWeek.subtract(const Duration(days: 7));
      final historicalReport = SpendingReport(
        period: ReportPeriod.weekly,
        rangeStart: lastWeekStart,
        rangeEnd: lastWeekStart.add(const Duration(days: 6)),
        totalSpent: 180,
        totalBudget: 300,
        purchasedItemCount: 4,
        completedListCount: 1,
        timelinePoints: [
          PeriodSpendingPoint(
            label: 'Mon',
            date: lastWeekStart,
            amount: 180,
            budget: 300,
          ),
        ],
        categoryBreakdown: const [
          CategorySpending(
            categoryId: 1,
            categoryName: 'Produce',
            amount: 180,
            percentage: 100,
            itemCount: 4,
          ),
        ],
      );
      final refreshingState = ReportsLoadedState(
        historicalReport,
        isRefreshing: true,
      );
      when(() => mockReportsBloc.state).thenReturn(refreshingState);
      whenListen(
        mockReportsBloc,
        Stream<ReportsState>.value(refreshingState),
        initialState: refreshingState,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(390, 844),
              padding: EdgeInsets.only(top: 44),
            ),
            child: BlocProvider<ReportsBloc>.value(
              value: mockReportsBloc,
              child: const ReportsPage(currencySymbol: '\$'),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.text('Tap to jump to current'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);

      // Scroll down so SliverAppBar & Weekly/Monthly toggle collapse
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -350));
      await tester.pump();

      expect(tester.takeException(), isNull);
      final jumpRect = tester.getRect(find.text('Tap to jump to current'));
      expect(jumpRect.top, greaterThanOrEqualTo(44.0));
    },
  );
}
