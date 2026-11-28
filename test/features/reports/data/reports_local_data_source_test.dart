import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_planner_app/core/db/dao/catalog_item_dao.dart';
import 'package:grocery_planner_app/core/db/dao/category_dao.dart';
import 'package:grocery_planner_app/core/db/dao/purchase_dao.dart';
import 'package:grocery_planner_app/features/reports/data/datasources/reports_data_source.dart';
import 'package:grocery_planner_app/features/reports/domain/entities/spending_report.dart';
import 'package:grocery_planner_app/features/shared/data/models/catalog_item_model.dart';
import 'package:grocery_planner_app/features/shared/data/models/category_model.dart';
import 'package:grocery_planner_app/features/shared/data/models/purchase_item_model.dart';
import 'package:grocery_planner_app/features/shared/data/models/purchase_list_model.dart';
import 'package:mocktail/mocktail.dart';

class MockPurchaseDao extends Mock implements PurchaseDao {}

class MockCatalogItemDao extends Mock implements CatalogItemDao {}

class MockCategoryDao extends Mock implements CategoryDao {}

void main() {
  late MockPurchaseDao mockPurchaseDao;
  late MockCatalogItemDao mockCatalogItemDao;
  late MockCategoryDao mockCategoryDao;
  late ReportsLocalDataSourceImpl dataSource;

  setUp(() {
    mockPurchaseDao = MockPurchaseDao();
    mockCatalogItemDao = MockCatalogItemDao();
    mockCategoryDao = MockCategoryDao();
    dataSource = ReportsLocalDataSourceImpl(
      purchaseDao: mockPurchaseDao,
      catalogItemDao: mockCatalogItemDao,
      categoryDao: mockCategoryDao,
    );
  });

  group('ReportsLocalDataSourceImpl', () {
    test(
      'computes weekly report with 7 daily buckets (Mon-Sun), totals, and ignores unpurchased or zero/null priced items',
      () async {
        // Wednesday Nov 25, 2026 -> week is Mon Nov 23 .. Sun Nov 29, 2026
        final referenceDate = DateTime(2026, 11, 25, 14, 30);
        final expectedStart = DateTime(2026, 11, 23);
        final expectedEnd = DateTime(2026, 11, 29, 23, 59, 59, 999);

        final lists = [
          PurchaseListModel(
            id: 1,
            name: 'Monday Groceries',
            isCompleted: true,
            budget: 100.0,
            createdAt: DateTime(2026, 11, 23, 10, 0),
          ),
          PurchaseListModel(
            id: 2,
            name: 'Friday Top-up',
            isCompleted: false,
            budget: 50.0,
            createdAt: DateTime(2026, 11, 27, 18, 0),
          ),
        ];

        final items = [
          // Purchased on Monday: 10.0 * 2 = 20.0
          PurchaseItemModel(
            id: 1,
            listId: 1,
            catalogId: 10,
            quantity: 2,
            unitPrice: 10.0,
            isPurchased: true,
            purchasedAt: DateTime(2026, 11, 23, 11, 0).toIso8601String(),
          ),
          // Purchased on Friday (falls back to list.createdAt): 15.5 * 2 = 31.0
          PurchaseItemModel(
            id: 2,
            listId: 2,
            catalogId: 10,
            quantity: 2,
            unitPrice: 15.5,
            isPurchased: true,
          ),
          // Purchased with null unitPrice: counted in purchasedItemCount, 0 spend
          PurchaseItemModel(
            id: 3,
            listId: 1,
            customName: 'Free sample',
            quantity: 3,
            unitPrice: null,
            isPurchased: true,
          ),
          // Purchased with zero unitPrice: counted in purchasedItemCount, 0 spend
          PurchaseItemModel(
            id: 4,
            listId: 2,
            customName: 'Coupon item',
            quantity: 1,
            unitPrice: 0.0,
            isPurchased: true,
          ),
          // Unpurchased item: completely ignored
          PurchaseItemModel(
            id: 5,
            listId: 1,
            catalogId: 10,
            quantity: 1,
            unitPrice: 50.0,
            isPurchased: false,
          ),
          // Purchased item from a list outside the range: completely ignored
          PurchaseItemModel(
            id: 6,
            listId: 999,
            catalogId: 10,
            quantity: 4,
            unitPrice: 25.0,
            isPurchased: true,
            purchasedAt: DateTime(2026, 11, 24, 9, 0).toIso8601String(),
          ),
        ];

        when(
          () => mockPurchaseDao.getListsByDateRange(
            expectedStart.millisecondsSinceEpoch,
            expectedEnd.millisecondsSinceEpoch,
          ),
        ).thenAnswer((_) async => lists);
        when(() => mockPurchaseDao.getAllItems())
            .thenAnswer((_) async => items);
        when(() => mockCatalogItemDao.getAllItems()).thenAnswer(
          (_) async => [
            CatalogItemModel(
              id: 10,
              name: 'Apples',
              defaultUnit: 'kg',
              categoryId: 1,
            ),
          ],
        );
        when(() => mockCategoryDao.getAllItems()).thenAnswer(
          (_) async => [CategoryModel(id: 1, name: 'Produce')],
        );

        final report = await dataSource.getSpendingReport(
          period: ReportPeriod.weekly,
          referenceDate: referenceDate,
        );

        expect(report.period, ReportPeriod.weekly);
        expect(report.rangeStart, expectedStart);
        expect(report.rangeEnd, expectedEnd);
        expect(report.totalSpent, closeTo(51.0, 0.001));
        expect(report.totalBudget, closeTo(150.0, 0.001));
        expect(report.budgetUtilization, closeTo(34.0, 0.001));
        expect(report.purchasedItemCount, 4);
        expect(report.completedListCount, 1);
        expect(report.hasData, isTrue);
        expect(report.hasSpending, isTrue);
        expect(report.hasBudget, isTrue);

        expect(report.timelinePoints.length, 7);
        expect(
          report.timelinePoints.map((p) => p.label).toList(),
          ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
        );
        expect(report.timelinePoints[0].amount, closeTo(20.0, 0.001));
        expect(report.timelinePoints[0].budget, closeTo(100.0, 0.001));
        expect(report.timelinePoints[1].amount, 0.0);
        expect(report.timelinePoints[2].amount, 0.0);
        expect(report.timelinePoints[3].amount, 0.0);
        expect(report.timelinePoints[4].amount, closeTo(31.0, 0.001));
        expect(report.timelinePoints[4].budget, closeTo(50.0, 0.001));
        expect(report.timelinePoints[5].amount, 0.0);
        expect(report.timelinePoints[6].amount, 0.0);

        verify(
          () => mockPurchaseDao.getListsByDateRange(
            expectedStart.millisecondsSinceEpoch,
            expectedEnd.millisecondsSinceEpoch,
          ),
        ).called(1);
      },
    );

    test(
      'computes monthly report with 5 weekly buckets (W1-W5) for a 31-day month',
      () async {
        final referenceDate = DateTime(2026, 10, 15);
        final expectedStart = DateTime(2026, 10, 1);
        final expectedEnd = DateTime(2026, 10, 31, 23, 59, 59, 999);

        final list = PurchaseListModel(
          id: 1,
          name: 'October Shopping',
          isCompleted: true,
          budget: 300.0,
          createdAt: DateTime(2026, 10, 1, 9, 0),
        );

        final items = [
          // Day 1 -> W1 (10.0)
          PurchaseItemModel(
            id: 1,
            listId: 1,
            quantity: 1,
            unitPrice: 10.0,
            isPurchased: true,
            purchasedAt: DateTime(2026, 10, 1, 12, 0).toIso8601String(),
          ),
          // Day 7 -> W1 (5.0 => W1 total 15.0)
          PurchaseItemModel(
            id: 2,
            listId: 1,
            quantity: 1,
            unitPrice: 5.0,
            isPurchased: true,
            purchasedAt: DateTime(2026, 10, 7, 12, 0).toIso8601String(),
          ),
          // Day 8 -> W2 (20.0)
          PurchaseItemModel(
            id: 3,
            listId: 1,
            quantity: 2,
            unitPrice: 10.0,
            isPurchased: true,
            purchasedAt: DateTime(2026, 10, 8, 12, 0).toIso8601String(),
          ),
          // Day 15 -> W3 (30.0)
          PurchaseItemModel(
            id: 4,
            listId: 1,
            quantity: 3,
            unitPrice: 10.0,
            isPurchased: true,
            purchasedAt: DateTime(2026, 10, 15, 12, 0).toIso8601String(),
          ),
          // Day 28 -> W4 (40.0)
          PurchaseItemModel(
            id: 5,
            listId: 1,
            quantity: 4,
            unitPrice: 10.0,
            isPurchased: true,
            purchasedAt: DateTime(2026, 10, 28, 12, 0).toIso8601String(),
          ),
          // Day 29 -> W5 (25.0)
          PurchaseItemModel(
            id: 6,
            listId: 1,
            quantity: 1,
            unitPrice: 25.0,
            isPurchased: true,
            purchasedAt: DateTime(2026, 10, 29, 12, 0).toIso8601String(),
          ),
          // Day 31 -> W5 (15.0 => W5 total 40.0)
          PurchaseItemModel(
            id: 7,
            listId: 1,
            quantity: 1,
            unitPrice: 15.0,
            isPurchased: true,
            purchasedAt: DateTime(2026, 10, 31, 20, 0).toIso8601String(),
          ),
        ];

        when(
          () => mockPurchaseDao.getListsByDateRange(
            expectedStart.millisecondsSinceEpoch,
            expectedEnd.millisecondsSinceEpoch,
          ),
        ).thenAnswer((_) async => [list]);
        when(() => mockPurchaseDao.getAllItems())
            .thenAnswer((_) async => items);
        when(() => mockCatalogItemDao.getAllItems())
            .thenAnswer((_) async => []);
        when(() => mockCategoryDao.getAllItems()).thenAnswer((_) async => []);

        final report = await dataSource.getSpendingReport(
          period: ReportPeriod.monthly,
          referenceDate: referenceDate,
        );

        expect(report.period, ReportPeriod.monthly);
        expect(report.rangeStart, expectedStart);
        expect(report.rangeEnd, expectedEnd);
        expect(report.totalSpent, closeTo(145.0, 0.001));
        expect(report.timelinePoints.length, 5);
        expect(
          report.timelinePoints.map((p) => p.label).toList(),
          ['W1', 'W2', 'W3', 'W4', 'W5'],
        );
        expect(report.timelinePoints[0].amount, closeTo(15.0, 0.001));
        expect(report.timelinePoints[1].amount, closeTo(20.0, 0.001));
        expect(report.timelinePoints[2].amount, closeTo(30.0, 0.001));
        expect(report.timelinePoints[3].amount, closeTo(40.0, 0.001));
        expect(report.timelinePoints[4].amount, closeTo(40.0, 0.001));
      },
    );

    test(
      'computes monthly report with 4 weekly buckets (W1-W4) for a 28-day February',
      () async {
        final referenceDate = DateTime(2026, 2, 10);
        final expectedStart = DateTime(2026, 2, 1);
        final expectedEnd = DateTime(2026, 2, 28, 23, 59, 59, 999);

        when(
          () => mockPurchaseDao.getListsByDateRange(
            expectedStart.millisecondsSinceEpoch,
            expectedEnd.millisecondsSinceEpoch,
          ),
        ).thenAnswer((_) async => []);
        when(() => mockPurchaseDao.getAllItems()).thenAnswer((_) async => []);
        when(() => mockCatalogItemDao.getAllItems())
            .thenAnswer((_) async => []);
        when(() => mockCategoryDao.getAllItems()).thenAnswer((_) async => []);

        final report = await dataSource.getSpendingReport(
          period: ReportPeriod.monthly,
          referenceDate: referenceDate,
        );

        expect(report.rangeStart, expectedStart);
        expect(report.rangeEnd, expectedEnd);
        expect(report.timelinePoints.length, 4);
        expect(
          report.timelinePoints.map((p) => p.label).toList(),
          ['W1', 'W2', 'W3', 'W4'],
        );
      },
    );

    test(
      'maps category breakdown, groups uncategorized/missing categories, sorts descending, and sums percentages to ~100%',
      () async {
        final referenceDate = DateTime(2026, 11, 25);

        final list = PurchaseListModel(
          id: 1,
          name: 'Weekly Run',
          isCompleted: true,
          createdAt: DateTime(2026, 11, 24, 10, 0),
        );

        final categories = [
          CategoryModel(id: 1, name: 'Produce'),
          CategoryModel(id: 2, name: 'Dairy'),
        ];

        final catalogItems = [
          CatalogItemModel(
            id: 10,
            name: 'Spinach',
            defaultUnit: 'pack',
            categoryId: 1,
          ),
          CatalogItemModel(
            id: 20,
            name: 'Milk',
            defaultUnit: 'L',
            categoryId: 2,
          ),
          CatalogItemModel(
            id: 30,
            name: 'Misc Gadget',
            defaultUnit: 'pcs',
            categoryId: null,
          ),
          CatalogItemModel(
            id: 40,
            name: 'Orphaned Category Item',
            defaultUnit: 'pcs',
            categoryId: 999, // Does not exist in categories table
          ),
        ];

        final items = [
          // Dairy: 25 + 35 = 60 (60%)
          PurchaseItemModel(
            id: 1,
            listId: 1,
            catalogId: 20,
            quantity: 5,
            unitPrice: 5.0,
            isPurchased: true,
          ),
          PurchaseItemModel(
            id: 2,
            listId: 1,
            catalogId: 20,
            quantity: 7,
            unitPrice: 5.0,
            isPurchased: true,
          ),
          // Produce: 25 (25%)
          PurchaseItemModel(
            id: 3,
            listId: 1,
            catalogId: 10,
            quantity: 2.5,
            unitPrice: 10.0,
            isPurchased: true,
          ),
          // Custom item with null catalogId -> Uncategorized (10)
          PurchaseItemModel(
            id: 4,
            listId: 1,
            catalogId: null,
            customName: 'Paper Bags',
            quantity: 2,
            unitPrice: 5.0,
            isPurchased: true,
          ),
          // Catalog item with null categoryId -> Uncategorized (3)
          PurchaseItemModel(
            id: 5,
            listId: 1,
            catalogId: 30,
            quantity: 1,
            unitPrice: 3.0,
            isPurchased: true,
          ),
          // Catalog item with deleted categoryId -> Uncategorized (2) => total 15 (15%)
          PurchaseItemModel(
            id: 6,
            listId: 1,
            catalogId: 40,
            quantity: 1,
            unitPrice: 2.0,
            isPurchased: true,
          ),
        ];

        when(() => mockPurchaseDao.getListsByDateRange(any(), any()))
            .thenAnswer((_) async => [list]);
        when(() => mockPurchaseDao.getAllItems())
            .thenAnswer((_) async => items);
        when(() => mockCatalogItemDao.getAllItems())
            .thenAnswer((_) async => catalogItems);
        when(() => mockCategoryDao.getAllItems())
            .thenAnswer((_) async => categories);

        final report = await dataSource.getSpendingReport(
          period: ReportPeriod.weekly,
          referenceDate: referenceDate,
        );

        expect(report.totalSpent, closeTo(100.0, 0.001));
        expect(report.categoryBreakdown.length, 3);

        // Sorted descending by amount: Dairy (60), Produce (25), Uncategorized (15)
        expect(report.categoryBreakdown[0].categoryId, 2);
        expect(report.categoryBreakdown[0].categoryName, 'Dairy');
        expect(report.categoryBreakdown[0].amount, closeTo(60.0, 0.001));
        expect(report.categoryBreakdown[0].percentage, closeTo(60.0, 0.001));
        expect(report.categoryBreakdown[0].itemCount, 2);

        expect(report.categoryBreakdown[1].categoryId, 1);
        expect(report.categoryBreakdown[1].categoryName, 'Produce');
        expect(report.categoryBreakdown[1].amount, closeTo(25.0, 0.001));
        expect(report.categoryBreakdown[1].percentage, closeTo(25.0, 0.001));
        expect(report.categoryBreakdown[1].itemCount, 1);

        expect(report.categoryBreakdown[2].categoryId, isNull);
        expect(report.categoryBreakdown[2].categoryName, 'Uncategorized');
        expect(report.categoryBreakdown[2].amount, closeTo(15.0, 0.001));
        expect(report.categoryBreakdown[2].percentage, closeTo(15.0, 0.001));
        expect(report.categoryBreakdown[2].itemCount, 3);

        final totalPercentage = report.categoryBreakdown.fold<double>(
          0.0,
          (sum, c) => sum + c.percentage,
        );
        expect(totalPercentage, closeTo(100.0, 0.001));
      },
    );

    test(
      'returns zeroed totals, empty categoryBreakdown, and hasData/hasSpending false on empty dataset',
      () async {
        when(() => mockPurchaseDao.getListsByDateRange(any(), any()))
            .thenAnswer((_) async => []);
        when(() => mockPurchaseDao.getAllItems()).thenAnswer((_) async => []);
        when(() => mockCatalogItemDao.getAllItems())
            .thenAnswer((_) async => []);
        when(() => mockCategoryDao.getAllItems()).thenAnswer((_) async => []);

        final report = await dataSource.getSpendingReport(
          period: ReportPeriod.weekly,
          referenceDate: DateTime(2026, 11, 25),
        );

        expect(report.totalSpent, 0.0);
        expect(report.totalBudget, 0.0);
        expect(report.budgetUtilization, 0.0);
        expect(report.purchasedItemCount, 0);
        expect(report.completedListCount, 0);
        expect(report.categoryBreakdown, isEmpty);
        expect(report.timelinePoints.length, 7);
        expect(report.timelinePoints.every((p) => p.amount == 0.0), isTrue);
        expect(report.hasData, isFalse);
        expect(report.hasSpending, isFalse);
        expect(report.hasBudget, isFalse);
      },
    );

    test(
      'clamps item purchasedAt date outside range into boundary bucket without losing spend',
      () async {
        final referenceDate = DateTime(2026, 11, 25); // Mon Nov 23 .. Sun Nov 29
        final list = PurchaseListModel(
          id: 1,
          name: 'Late Checkout List',
          isCompleted: true,
          createdAt: DateTime(2026, 11, 28, 12, 0),
        );
        final items = [
          // Purchased after week ended (Dec 1) -> clamps to Sun Nov 29 (index 6)
          PurchaseItemModel(
            id: 1,
            listId: 1,
            quantity: 1,
            unitPrice: 42.0,
            isPurchased: true,
            purchasedAt: DateTime(2026, 12, 1, 9, 0).toIso8601String(),
          ),
        ];

        when(() => mockPurchaseDao.getListsByDateRange(any(), any()))
            .thenAnswer((_) async => [list]);
        when(() => mockPurchaseDao.getAllItems())
            .thenAnswer((_) async => items);
        when(() => mockCatalogItemDao.getAllItems())
            .thenAnswer((_) async => []);
        when(() => mockCategoryDao.getAllItems()).thenAnswer((_) async => []);

        final report = await dataSource.getSpendingReport(
          period: ReportPeriod.weekly,
          referenceDate: referenceDate,
        );

        expect(report.totalSpent, closeTo(42.0, 0.001));
        expect(report.timelinePoints[6].label, 'Sun');
        expect(report.timelinePoints[6].amount, closeTo(42.0, 0.001));
      },
    );
  });
}
