import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_planner_app/core/error/exceptions.dart';
import 'package:grocery_planner_app/core/event/app_event_bus.dart';
import 'package:grocery_planner_app/features/purchase_list/presentation/blocs/purchase_list_editor/purchase_list_editor_bloc.dart'
    show UpdatePurchaseItemEvent;
import 'package:grocery_planner_app/features/reports/domain/entities/price_trend_report.dart';
import 'package:grocery_planner_app/features/reports/domain/entities/spending_report.dart';
import 'package:grocery_planner_app/features/reports/domain/usecases/get_price_trend_usecase.dart';
import 'package:grocery_planner_app/features/reports/domain/usecases/get_spending_report_usecase.dart';
import 'package:grocery_planner_app/features/reports/presentation/blocs/reports_bloc.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/catalog_item.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/purchase_item.dart';
import 'package:mocktail/mocktail.dart';

class MockGetSpendingReportUsecase extends Mock
    implements GetSpendingReportUsecase {}

class MockGetPriceTrendUsecase extends Mock implements GetPriceTrendUsecase {}

class MockAppEventBus extends Mock implements AppEventBus {}

void main() {
  late MockGetSpendingReportUsecase mockUsecase;
  late MockAppEventBus mockEventBus;
  late StreamController<AppEvent> eventBusController;

  final baseRefDate = DateTime(2026, 11, 25);

  SpendingReport buildReport({
    ReportPeriod period = ReportPeriod.weekly,
    DateTime? start,
    DateTime? end,
    double totalSpent = 120.0,
    double totalBudget = 200.0,
  }) {
    return SpendingReport(
      period: period,
      rangeStart: start ?? DateTime(2026, 11, 23),
      rangeEnd: end ?? DateTime(2026, 11, 29, 23, 59, 59, 999),
      totalSpent: totalSpent,
      totalBudget: totalBudget,
      purchasedItemCount: 5,
      completedListCount: 1,
      timelinePoints: [
        PeriodSpendingPoint(
          label: period == ReportPeriod.weekly ? 'Mon' : 'W1',
          date: start ?? DateTime(2026, 11, 23),
          amount: totalSpent,
          budget: totalBudget,
        ),
      ],
      categoryBreakdown: [
        CategorySpending(
          categoryId: 1,
          categoryName: 'Produce',
          amount: totalSpent,
          percentage: 100.0,
          itemCount: 5,
        ),
      ],
    );
  }

  setUpAll(() {
    registerFallbackValue(ReportPeriod.weekly);
  });

  setUp(() {
    mockUsecase = MockGetSpendingReportUsecase();
    mockEventBus = MockAppEventBus();
    eventBusController = StreamController<AppEvent>.broadcast();

    when(() => mockEventBus.stream)
        .thenAnswer((_) => eventBusController.stream);
  });

  tearDown(() async {
    await eventBusController.close();
  });

  ReportsBloc buildBloc() => ReportsBloc(
        getSpendingReportUsecase: mockUsecase,
        eventBus: mockEventBus,
      );

  group('ReportsBloc', () {
    final weeklyReport = buildReport(period: ReportPeriod.weekly);
    final monthlyReport = buildReport(
      period: ReportPeriod.monthly,
      start: DateTime(2026, 11, 1),
      end: DateTime(2026, 11, 30, 23, 59, 59, 999),
      totalSpent: 480.0,
      totalBudget: 600.0,
    );

    blocTest<ReportsBloc, ReportsState>(
      'emits [ReportsLoadingState, ReportsLoadedState] on initial LoadSpendingReportEvent',
      setUp: () {
        when(
          () => mockUsecase(
            period: ReportPeriod.weekly,
            referenceDate: baseRefDate,
          ),
        ).thenAnswer((_) async => Right(weeklyReport));
      },
      build: buildBloc,
      act: (bloc) => bloc.add(
        LoadSpendingReportEvent(
          period: ReportPeriod.weekly,
          referenceDate: baseRefDate,
        ),
      ),
      expect: () => [
        const ReportsLoadingState(),
        ReportsLoadedState(weeklyReport),
      ],
      verify: (_) {
        verify(
          () => mockUsecase(
            period: ReportPeriod.weekly,
            referenceDate: baseRefDate,
          ),
        ).called(1);
      },
    );

    blocTest<ReportsBloc, ReportsState>(
      'ChangeReportPeriodEvent(monthly) transitions smoothly without full-screen loading flicker when already loaded',
      setUp: () {
        when(
          () => mockUsecase(
            period: ReportPeriod.weekly,
            referenceDate: baseRefDate,
          ),
        ).thenAnswer((_) async => Right(weeklyReport));
        when(
          () => mockUsecase(
            period: ReportPeriod.monthly,
            referenceDate: baseRefDate,
          ),
        ).thenAnswer((_) async => Right(monthlyReport));
      },
      build: buildBloc,
      act: (bloc) async {
        bloc.add(
          LoadSpendingReportEvent(
            period: ReportPeriod.weekly,
            referenceDate: baseRefDate,
          ),
        );
        await Future<void>.delayed(Duration.zero);
        bloc.add(const ChangeReportPeriodEvent(ReportPeriod.monthly));
      },
      expect: () => [
        const ReportsLoadingState(),
        ReportsLoadedState(weeklyReport, isRefreshing: false),
        ReportsLoadedState(weeklyReport, isRefreshing: true),
        ReportsLoadedState(monthlyReport, isRefreshing: false),
      ],
      verify: (_) {
        verify(
          () => mockUsecase(
            period: ReportPeriod.monthly,
            referenceDate: baseRefDate,
          ),
        ).called(1);
      },
    );

    blocTest<ReportsBloc, ReportsState>(
      'ChangeReportPeriodEvent with the same period while loaded is a no-op',
      build: buildBloc,
      seed: () => ReportsLoadedState(weeklyReport),
      act: (bloc) =>
          bloc.add(const ChangeReportPeriodEvent(ReportPeriod.weekly)),
      expect: () => const <ReportsState>[],
      verify: (_) {
        verifyNever(
          () => mockUsecase(
            period: any(named: 'period'),
            referenceDate: any(named: 'referenceDate'),
          ),
        );
      },
    );

    blocTest<ReportsBloc, ReportsState>(
      'NavigateReportDateEvent(-1) and (+1) shift weekly reference date by +/- 7 days',
      setUp: () {
        final prevWeekDate = DateTime(2026, 11, 18);
        final prevWeekReport = buildReport(
          start: DateTime(2026, 11, 16),
          end: DateTime(2026, 11, 22, 23, 59, 59, 999),
          totalSpent: 80.0,
        );

        when(
          () => mockUsecase(
            period: ReportPeriod.weekly,
            referenceDate: baseRefDate,
          ),
        ).thenAnswer((_) async => Right(weeklyReport));
        when(
          () => mockUsecase(
            period: ReportPeriod.weekly,
            referenceDate: prevWeekDate,
          ),
        ).thenAnswer((_) async => Right(prevWeekReport));
      },
      build: buildBloc,
      act: (bloc) async {
        bloc.add(
          LoadSpendingReportEvent(
            period: ReportPeriod.weekly,
            referenceDate: baseRefDate,
          ),
        );
        await Future<void>.delayed(Duration.zero);
        bloc.add(const NavigateReportDateEvent(-1));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const NavigateReportDateEvent(1));
      },
      verify: (_) {
        verify(
          () => mockUsecase(
            period: ReportPeriod.weekly,
            referenceDate: DateTime(2026, 11, 18),
          ),
        ).called(1);
        verify(
          () => mockUsecase(
            period: ReportPeriod.weekly,
            referenceDate: baseRefDate,
          ),
        ).called(2);
      },
    );

    blocTest<ReportsBloc, ReportsState>(
      'NavigateReportDateEvent(+1) and (-1) in monthly mode shift cleanly without month-end overflow',
      setUp: () {
        final janEnd = DateTime(2026, 1, 31);
        final febStart = DateTime(2026, 2, 1);
        final janStart = DateTime(2026, 1, 1);

        final janReport = buildReport(
          period: ReportPeriod.monthly,
          start: janStart,
          end: DateTime(2026, 1, 31, 23, 59, 59, 999),
          totalSpent: 200.0,
        );
        final febReport = buildReport(
          period: ReportPeriod.monthly,
          start: febStart,
          end: DateTime(2026, 2, 28, 23, 59, 59, 999),
          totalSpent: 150.0,
        );

        when(
          () => mockUsecase(
            period: ReportPeriod.monthly,
            referenceDate: janEnd,
          ),
        ).thenAnswer((_) async => Right(janReport));
        when(
          () => mockUsecase(
            period: ReportPeriod.monthly,
            referenceDate: febStart,
          ),
        ).thenAnswer((_) async => Right(febReport));
        when(
          () => mockUsecase(
            period: ReportPeriod.monthly,
            referenceDate: janStart,
          ),
        ).thenAnswer((_) async => Right(janReport));
      },
      build: buildBloc,
      act: (bloc) async {
        bloc.add(
          LoadSpendingReportEvent(
            period: ReportPeriod.monthly,
            referenceDate: DateTime(2026, 1, 31),
          ),
        );
        await Future<void>.delayed(Duration.zero);
        bloc.add(const NavigateReportDateEvent(1));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const NavigateReportDateEvent(-1));
      },
      verify: (_) {
        verify(
          () => mockUsecase(
            period: ReportPeriod.monthly,
            referenceDate: DateTime(2026, 2, 1),
          ),
        ).called(1);
        verify(
          () => mockUsecase(
            period: ReportPeriod.monthly,
            referenceDate: DateTime(2026, 1, 1),
          ),
        ).called(1);
      },
    );

    blocTest<ReportsBloc, ReportsState>(
      'emits ReportsErrorState when usecase returns Left(AppException)',
      setUp: () {
        when(
          () => mockUsecase(
            period: ReportPeriod.weekly,
            referenceDate: baseRefDate,
          ),
        ).thenAnswer(
          (_) async => const Left(AppException(message: 'Database read failed')),
        );
      },
      build: buildBloc,
      act: (bloc) => bloc.add(
        LoadSpendingReportEvent(
          period: ReportPeriod.weekly,
          referenceDate: baseRefDate,
        ),
      ),
      expect: () => const [
        ReportsLoadingState(),
        ReportsErrorState('Database read failed'),
      ],
    );

    blocTest<ReportsBloc, ReportsState>(
      'refreshes active report when AppEventBus emits UpdatePurchaseItemEvent',
      setUp: () {
        final refreshedReport = buildReport(
          period: ReportPeriod.weekly,
          totalSpent: 165.0,
        );
        var callCount = 0;

        when(
          () => mockUsecase(
            period: ReportPeriod.weekly,
            referenceDate: baseRefDate,
          ),
        ).thenAnswer((_) async {
          callCount++;
          return Right(callCount == 1 ? weeklyReport : refreshedReport);
        });
      },
      build: buildBloc,
      act: (bloc) async {
        bloc.add(
          LoadSpendingReportEvent(
            period: ReportPeriod.weekly,
            referenceDate: baseRefDate,
          ),
        );
        await Future<void>.delayed(Duration.zero);
        eventBusController.add(
          const UpdatePurchaseItemEvent(
            item: PurchaseItem(
              id: 1,
              listId: 1,
              quantity: 2,
              unitPrice: 22.5,
              isPurchased: true,
            ),
          ),
        );
      },
      expect: () => [
        const ReportsLoadingState(),
        ReportsLoadedState(weeklyReport, isRefreshing: false),
        ReportsLoadedState(weeklyReport, isRefreshing: true),
        ReportsLoadedState(
          buildReport(period: ReportPeriod.weekly, totalSpent: 165.0),
          isRefreshing: false,
        ),
      ],
      verify: (_) {
        verify(
          () => mockUsecase(
            period: ReportPeriod.weekly,
            referenceDate: baseRefDate,
          ),
        ).called(2);
      },
    );

    blocTest<ReportsBloc, ReportsState>(
      'SelectPriceTrendItemEvent updates selectedPriceTrend when GetPriceTrendUsecase is provided',
      build: () {
        final mockTrendUsecase = MockGetPriceTrendUsecase();
        const item1 = CatalogItem(id: 1, name: 'Rice', defaultUnit: 'kg');
        const item2 = CatalogItem(id: 2, name: 'Oil', defaultUnit: 'L');
        final trend1 = PriceTrendReport(
          catalogItem: item1,
          points: [PricePoint(recordedAt: DateTime(2026, 1, 1), price: 70)],
          minPrice: 70,
          maxPrice: 70,
          averagePrice: 70,
          latestPrice: 70,
        );
        final trend2 = PriceTrendReport(
          catalogItem: item2,
          points: [
            PricePoint(recordedAt: DateTime(2026, 1, 1), price: 160),
            PricePoint(recordedAt: DateTime(2026, 1, 5), price: 175),
          ],
          minPrice: 160,
          maxPrice: 175,
          averagePrice: 167.5,
          latestPrice: 175,
          deltaAmount: 15,
          deltaPercentage: 9.375,
        );

        when(
          () => mockUsecase(
            period: ReportPeriod.weekly,
            referenceDate: baseRefDate,
          ),
        ).thenAnswer((_) async => Right(weeklyReport));
        when(() => mockTrendUsecase.getTrackedItems())
            .thenAnswer((_) async => const Right([item1, item2]));
        when(() => mockTrendUsecase(1)).thenAnswer((_) async => Right(trend1));
        when(() => mockTrendUsecase(2)).thenAnswer((_) async => Right(trend2));

        return ReportsBloc(
          getSpendingReportUsecase: mockUsecase,
          getPriceTrendUsecase: mockTrendUsecase,
          eventBus: mockEventBus,
        );
      },
      act: (bloc) async {
        bloc.add(
          LoadSpendingReportEvent(
            period: ReportPeriod.weekly,
            referenceDate: baseRefDate,
          ),
        );
        await Future<void>.delayed(Duration.zero);
        bloc.add(const SelectPriceTrendItemEvent(2));
      },
      verify: (bloc) {
        final loaded = bloc.state as ReportsLoadedState;
        expect(loaded.trackedCatalogItems, hasLength(2));
        expect(loaded.selectedPriceTrend?.catalogItem.id, 2);
        expect(loaded.selectedPriceTrend?.latestPrice, 175);
      },
    );
  });
}
