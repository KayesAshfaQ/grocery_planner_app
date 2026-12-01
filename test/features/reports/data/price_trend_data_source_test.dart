import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_planner_app/core/db/dao/catalog_item_dao.dart';
import 'package:grocery_planner_app/core/db/dao/category_dao.dart';
import 'package:grocery_planner_app/core/db/dao/price_history_dao.dart';
import 'package:grocery_planner_app/core/db/dao/purchase_dao.dart';
import 'package:grocery_planner_app/features/reports/data/datasources/reports_data_source.dart';
import 'package:grocery_planner_app/features/shared/data/models/catalog_item_model.dart';
import 'package:grocery_planner_app/features/shared/data/models/category_model.dart';
import 'package:grocery_planner_app/features/shared/data/models/price_history.dart';
import 'package:mocktail/mocktail.dart';

class MockPurchaseDao extends Mock implements PurchaseDao {}

class MockCatalogItemDao extends Mock implements CatalogItemDao {}

class MockCategoryDao extends Mock implements CategoryDao {}

class MockPriceHistoryDao extends Mock implements PriceHistoryDao {}

void main() {
  late MockPurchaseDao mockPurchaseDao;
  late MockCatalogItemDao mockCatalogDao;
  late MockCategoryDao mockCategoryDao;
  late MockPriceHistoryDao mockPriceHistoryDao;
  late ReportsLocalDataSourceImpl dataSource;

  setUp(() {
    mockPurchaseDao = MockPurchaseDao();
    mockCatalogDao = MockCatalogItemDao();
    mockCategoryDao = MockCategoryDao();
    mockPriceHistoryDao = MockPriceHistoryDao();
    dataSource = ReportsLocalDataSourceImpl(
      purchaseDao: mockPurchaseDao,
      catalogItemDao: mockCatalogDao,
      categoryDao: mockCategoryDao,
      priceHistoryDao: mockPriceHistoryDao,
    );
  });

  group('ReportsLocalDataSourceImpl price trends', () {
    test(
      'getTrackedPriceCatalogItems returns sorted tracked catalog items',
      () async {
        when(() => mockPriceHistoryDao.getTrackedCatalogIds())
            .thenAnswer((_) async => [2, 1]);
        when(() => mockCatalogDao.getAllItems()).thenAnswer(
          (_) async => [
            CatalogItemModel(
              id: 1,
              name: 'Potatoes',
              defaultUnit: 'kg',
              categoryId: 1,
            ),
            CatalogItemModel(
              id: 2,
              name: 'Apples',
              defaultUnit: 'kg',
              categoryId: 2,
            ),
            CatalogItemModel(id: 3, name: 'Untracked', defaultUnit: 'pcs'),
          ],
        );
        when(() => mockCategoryDao.getAllItems()).thenAnswer(
          (_) async => [
            CategoryModel(id: 1, name: 'Vegetables'),
            CategoryModel(id: 2, name: 'Fruits'),
          ],
        );

        final tracked = await dataSource.getTrackedPriceCatalogItems();
        expect(tracked.map((e) => e.name).toList(), ['Apples', 'Potatoes']);
      },
    );

    test(
      'getPriceTrendForItem computes min, max, avg, and delta accurately',
      () async {
        when(() => mockCatalogDao.getItemById(1)).thenAnswer(
          (_) async =>
              CatalogItemModel(id: 1, name: 'Miniket Rice', defaultUnit: 'kg'),
        );
        when(() => mockPriceHistoryDao.getHistoryForCatalogItem(1)).thenAnswer(
          (_) async => [
            PriceHistory(
              id: 1,
              catalogId: 1,
              price: 60.0,
              recordedAt: DateTime(2026, 1, 1).toIso8601String(),
            ),
            PriceHistory(
              id: 2,
              catalogId: 1,
              price: 80.0,
              recordedAt: DateTime(2026, 1, 10).toIso8601String(),
            ),
            PriceHistory(
              id: 3,
              catalogId: 1,
              price: 75.0,
              recordedAt: DateTime(2026, 1, 20).toIso8601String(),
            ),
          ],
        );

        final trend = await dataSource.getPriceTrendForItem(1);
        expect(trend.hasEnoughData, isTrue);
        expect(trend.minPrice, 60.0);
        expect(trend.maxPrice, 80.0);
        expect(trend.averagePrice, closeTo(71.666, 0.01));
        expect(trend.latestPrice, 75.0);
        expect(trend.deltaAmount, 15.0);
        expect(trend.deltaPercentage, closeTo(25.0, 0.01));
      },
    );

    test(
      'getPriceTrendForItem handles single price point without delta',
      () async {
        when(() => mockCatalogDao.getItemById(1)).thenAnswer(
          (_) async => CatalogItemModel(id: 1, name: 'Salt', defaultUnit: 'kg'),
        );
        when(() => mockPriceHistoryDao.getHistoryForCatalogItem(1)).thenAnswer(
          (_) async => [
            PriceHistory(
              id: 1,
              catalogId: 1,
              price: 40.0,
              recordedAt: DateTime(2026, 2, 1).toIso8601String(),
            ),
          ],
        );

        final trend = await dataSource.getPriceTrendForItem(1);
        expect(trend.hasData, isTrue);
        expect(trend.hasEnoughData, isFalse);
        expect(trend.deltaAmount, isNull);
        expect(trend.deltaPercentage, isNull);
        expect(trend.latestPrice, 40.0);
      },
    );
  });
}
