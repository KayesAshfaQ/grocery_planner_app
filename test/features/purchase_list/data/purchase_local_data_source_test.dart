import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_planner_app/core/db/dao/catalog_item_dao.dart';
import 'package:grocery_planner_app/core/db/dao/category_dao.dart';
import 'package:grocery_planner_app/core/db/dao/price_history_dao.dart';
import 'package:grocery_planner_app/core/db/dao/purchase_dao.dart';
import 'package:grocery_planner_app/core/db/dao/schedule_dao.dart';
import 'package:grocery_planner_app/features/purchase_list/data/datasources/purchase_data_source.dart';
import 'package:grocery_planner_app/features/shared/data/models/catalog_item_model.dart';
import 'package:grocery_planner_app/features/shared/data/models/category_model.dart';
import 'package:grocery_planner_app/features/shared/data/models/price_history.dart';
import 'package:grocery_planner_app/features/shared/data/models/purchase_item_model.dart';
import 'package:grocery_planner_app/features/shared/data/models/purchase_list_model.dart';
import 'package:grocery_planner_app/features/shared/data/models/purchase_price_history_model.dart';
import 'package:grocery_planner_app/features/shared/data/models/purchase_schedule.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/purchase_item.dart';
import 'package:mocktail/mocktail.dart';

class MockPurchaseDao extends Mock implements PurchaseDao {}

class MockScheduleDao extends Mock implements ScheduleDao {}

class MockCatalogItemDao extends Mock implements CatalogItemDao {}

class MockCategoryDao extends Mock implements CategoryDao {}

class MockPriceHistoryDao extends Mock implements PriceHistoryDao {}

class FakePriceHistory extends Fake implements PriceHistory {}

class FakePurchasePriceHistoryModel extends Fake
    implements PurchasePriceHistoryModel {}

class FakePurchaseItemModel extends Fake implements PurchaseItemModel {}

class FakePurchaseListModel extends Fake implements PurchaseListModel {}

void main() {
  late MockPurchaseDao mockPurchaseDao;
  late MockScheduleDao mockScheduleDao;
  late MockCatalogItemDao mockCatalogItemDao;
  late MockCategoryDao mockCategoryDao;
  late MockPriceHistoryDao mockPriceHistoryDao;
  late PurchaseLocalDataSourceImpl dataSource;

  setUpAll(() {
    registerFallbackValue(FakePriceHistory());
    registerFallbackValue(FakePurchasePriceHistoryModel());
    registerFallbackValue(FakePurchaseItemModel());
    registerFallbackValue(FakePurchaseListModel());
  });

  setUp(() {
    mockPurchaseDao = MockPurchaseDao();
    mockScheduleDao = MockScheduleDao();
    mockCatalogItemDao = MockCatalogItemDao();
    mockCategoryDao = MockCategoryDao();
    mockPriceHistoryDao = MockPriceHistoryDao();

    dataSource = PurchaseLocalDataSourceImpl(
      purchaseDao: mockPurchaseDao,
      scheduleDao: mockScheduleDao,
      catalogItemDao: mockCatalogItemDao,
      categoryDao: mockCategoryDao,
      priceHistoryDao: mockPriceHistoryDao,
    );
  });

  group('PurchaseLocalDataSourceImpl', () {
    test(
      'deletePurchaseList cascades item history, items, schedules, and list',
      () async {
        when(() => mockPriceHistoryDao.deletePurchaseHistoryByListId(5))
            .thenAnswer((_) async {});
        when(() => mockPurchaseDao.deleteItemsByListId(5))
            .thenAnswer((_) async {});
        when(() => mockScheduleDao.deleteSchedulesByListId(5))
            .thenAnswer((_) async {});
        when(() => mockPurchaseDao.deleteListById(5)).thenAnswer((_) async {});

        await dataSource.deletePurchaseList(5);

        verifyInOrder([
          () => mockPriceHistoryDao.deletePurchaseHistoryByListId(5),
          () => mockPurchaseDao.deleteItemsByListId(5),
          () => mockScheduleDao.deleteSchedulesByListId(5),
          () => mockPurchaseDao.deleteListById(5),
        ]);
      },
    );

    test(
      'getLinkedScheduleIds returns non-null IDs from ScheduleDao',
      () async {
        when(() => mockScheduleDao.getSchedulesByListId(10)).thenAnswer(
          (_) async => [
            PurchaseScheduleModel(
              id: 1,
              listId: 10,
              marketDate: DateTime(2027, 1, 1),
            ),
            PurchaseScheduleModel(
              id: 2,
              listId: 10,
              marketDate: DateTime(2027, 1, 8),
            ),
          ],
        );

        final ids = await dataSource.getLinkedScheduleIds(10);
        expect(ids, [1, 2]);
      },
    );

    test(
      'getPurchaseListsByStatus hydrates items for matching lists',
      () async {
        when(() => mockPurchaseDao.getListsByStatus(false)).thenAnswer(
          (_) async => [
            PurchaseListModel(id: 1, name: 'Active', isCompleted: false),
          ],
        );
        when(() => mockPurchaseDao.getAllItemsByListId(1)).thenAnswer(
          (_) async => [
            PurchaseItemModel(
              id: 11,
              listId: 1,
              customName: 'Rice',
              quantity: 2,
              isPurchased: false,
            ),
          ],
        );

        final result = await dataSource.getPurchaseListsByStatus(false);
        expect(result, hasLength(1));
        expect(result.first.purchaseItems, hasLength(1));
        expect(result.first.purchaseItems.first.customName, 'Rice');
      },
    );

    test(
      'markItemAsPurchased updates item and records price snapshot',
      () async {
        when(() => mockPurchaseDao.getItemById(4)).thenAnswer(
          (_) async => PurchaseItemModel(
            id: 4,
            listId: 1,
            catalogId: 9,
            customName: 'Milk',
            quantity: 1,
            unitPrice: 80.0,
            isPurchased: false,
          ),
        );
        when(() => mockPurchaseDao.updateItem(any())).thenAnswer((_) async {});
        when(() => mockPriceHistoryDao.getLatestPurchaseHistoryForItem(4))
            .thenAnswer((_) async => null);
        when(() => mockPriceHistoryDao.insertPurchasePriceHistory(any()))
            .thenAnswer((_) async => 1);
        when(() => mockPriceHistoryDao.getLatestForCatalogItem(9))
            .thenAnswer((_) async => null);
        when(() => mockPriceHistoryDao.insertPriceHistory(any()))
            .thenAnswer((_) async => 1);

        final updated = await dataSource.markItemAsPurchased(
          '4',
          actualPrice: 85.0,
        );

        expect(updated.isPurchased, isTrue);
        expect(updated.unitPrice, 85.0);
        expect(updated.purchasedAt, isNotNull);
        verify(() => mockPriceHistoryDao.insertPriceHistory(any())).called(1);
      },
    );

    test(
      'deduplicates identical catalog price recorded on the same day',
      () async {
        final nowIso = DateTime.now().toIso8601String();
        when(() => mockPurchaseDao.updateItem(any())).thenAnswer((_) async {});
        when(() => mockPriceHistoryDao.getLatestPurchaseHistoryForItem(7))
            .thenAnswer(
              (_) async => PurchasePriceHistoryModel(
                id: 1,
                itemId: 7,
                price: 75.0,
                recordedAt: nowIso,
              ),
            );
        when(() => mockPriceHistoryDao.getLatestForCatalogItem(3)).thenAnswer(
          (_) async => PriceHistory(
            id: 1,
            catalogId: 3,
            price: 75.0,
            recordedAt: nowIso,
          ),
        );

        await dataSource.updatePurchaseItem(
          const PurchaseItem(
            id: 7,
            listId: 1,
            catalogId: 3,
            customName: 'Dal',
            quantity: 2,
            unitPrice: 75.0,
            isPurchased: false,
          ),
        );

        verifyNever(() => mockPriceHistoryDao.insertPriceHistory(any()));
        verifyNever(
          () => mockPriceHistoryDao.insertPurchasePriceHistory(any()),
        );
      },
    );

    test(
      'getPurchaseItemsByCategory resolves category name and filters items',
      () async {
        when(() => mockCategoryDao.getCategoryByName('Produce'))
            .thenAnswer((_) async => CategoryModel(id: 2, name: 'Produce'));
        when(() => mockCatalogItemDao.getItemsByCategoryId(2)).thenAnswer(
          (_) async => [
            CatalogItemModel(
              id: 10,
              name: 'Tomato',
              defaultUnit: 'kg',
              categoryId: 2,
            ),
          ],
        );
        when(() => mockPurchaseDao.getAllItems()).thenAnswer(
          (_) async => [
            PurchaseItemModel(
              id: 1,
              listId: 1,
              catalogId: 10,
              quantity: 1,
              isPurchased: false,
            ),
            PurchaseItemModel(
              id: 2,
              listId: 1,
              catalogId: 99,
              quantity: 1,
              isPurchased: false,
            ),
          ],
        );

        final items = await dataSource.getPurchaseItemsByCategory('Produce');
        expect(items, hasLength(1));
        expect(items.first.catalogId, 10);
      },
    );

    test('addPurchaseItem resets isCompleted to false when adding unpurchased item to completed list', () async {
      when(() => mockPurchaseDao.insertItem(any())).thenAnswer((_) async => 12);
      when(() => mockPurchaseDao.getListById(1)).thenAnswer(
        (_) async =>
            PurchaseListModel(id: 1, name: 'Weekly', isCompleted: true),
      );
      when(() => mockPurchaseDao.updateList(any())).thenAnswer((_) async {});

      final saved = await dataSource.addPurchaseItem(
        const PurchaseItem(
          listId: 1,
          customName: 'Bread',
          quantity: 1,
          isPurchased: false,
        ),
      );

      expect(saved.id, 12);
      final captured =
          verify(() => mockPurchaseDao.updateList(captureAny())).captured.single
              as PurchaseListModel;
      expect(captured.isCompleted, isFalse);
    });

    test(
      'addPurchaseItem does not call updateList when list is not completed',
      () async {
        when(() => mockPurchaseDao.insertItem(any()))
            .thenAnswer((_) async => 13);
        when(() => mockPurchaseDao.getListById(1)).thenAnswer(
          (_) async =>
              PurchaseListModel(id: 1, name: 'Weekly', isCompleted: false),
        );

        await dataSource.addPurchaseItem(
          const PurchaseItem(
            listId: 1,
            customName: 'Eggs',
            quantity: 6,
            isPurchased: false,
          ),
        );

        verifyNever(() => mockPurchaseDao.updateList(any()));
      },
    );

    test('addMultiplePurchaseItems reopens completed list once when any item is unpurchased', () async {
      when(() => mockPurchaseDao.insertItems(any()))
          .thenAnswer((_) async => [21, 22]);
      when(() => mockPurchaseDao.getListById(3)).thenAnswer(
        (_) async => PurchaseListModel(id: 3, name: 'Party', isCompleted: true),
      );
      when(() => mockPurchaseDao.updateList(any())).thenAnswer((_) async {});

      final saved = await dataSource.addMultiplePurchaseItems(const [
        PurchaseItem(
          listId: 3,
          customName: 'Cake',
          quantity: 1,
          isPurchased: false,
        ),
        PurchaseItem(
          listId: 3,
          customName: 'Juice',
          quantity: 2,
          isPurchased: false,
        ),
      ]);

      expect(saved.map((e) => e.id), [21, 22]);
      verify(() => mockPurchaseDao.updateList(any())).called(1);
    });

    test(
      'getPurchaseLists preserves manual isCompleted flag on read',
      () async {
        when(() => mockPurchaseDao.getAllLists()).thenAnswer(
          (_) async => [
            PurchaseListModel(id: 5, name: 'Empty Done', isCompleted: true),
          ],
        );
        when(() => mockPurchaseDao.getAllItemsByListId(5))
            .thenAnswer((_) async => []);

        final lists = await dataSource.getPurchaseLists();
        expect(lists, hasLength(1));
        expect(lists.first.isCompleted, isTrue);
        verifyNever(() => mockPurchaseDao.updateList(any()));
      },
    );

    test('updatePurchaseItem normalizes catalog PriceHistory back to catalog defaultUnit when item unit differs', () async {
      when(() => mockPurchaseDao.updateItem(any())).thenAnswer((_) async {});
      when(() => mockPriceHistoryDao.getLatestPurchaseHistoryForItem(8))
          .thenAnswer((_) async => null);
      when(() => mockPriceHistoryDao.insertPurchasePriceHistory(any()))
          .thenAnswer((_) async => 1);
      when(() => mockCatalogItemDao.getItemById(9)).thenAnswer(
        (_) async => CatalogItemModel(
          id: 9,
          name: 'Rice',
          defaultUnit: 'kg',
          categoryId: 1,
        ),
      );
      when(() => mockPriceHistoryDao.getLatestForCatalogItem(9))
          .thenAnswer((_) async => null);
      when(() => mockPriceHistoryDao.insertPriceHistory(any()))
          .thenAnswer((_) async => 1);

      await dataSource.updatePurchaseItem(
        const PurchaseItem(
          id: 8,
          listId: 1,
          catalogId: 9,
          customName: 'Rice',
          quantity: 500,
          unit: 'g',
          unitPrice: 0.12,
          isPurchased: true,
        ),
      );

      final capturedItemHistory =
          verify(
                () => mockPriceHistoryDao.insertPurchasePriceHistory(
                  captureAny(),
                ),
              ).captured.single
              as PurchasePriceHistoryModel;
      expect(capturedItemHistory.price, 0.12);

      final capturedCatalogHistory =
          verify(() => mockPriceHistoryDao.insertPriceHistory(captureAny()))
                  .captured
                  .single
              as PriceHistory;
      expect(capturedCatalogHistory.price, 120.0);
    });
  });
}
