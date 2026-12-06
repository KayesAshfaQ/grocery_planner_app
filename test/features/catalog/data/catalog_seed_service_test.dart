import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_planner_app/core/db/dao/catalog_item_dao.dart';
import 'package:grocery_planner_app/core/db/dao/category_dao.dart';
import 'package:grocery_planner_app/core/services/catalog_seed_service.dart';
import 'package:grocery_planner_app/features/shared/data/models/catalog_item_model.dart';
import 'package:grocery_planner_app/features/shared/data/models/category_model.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockCategoryDao extends Mock implements CategoryDao {}

class MockCatalogItemDao extends Mock implements CatalogItemDao {}

class FakeCategoryModel extends Fake implements CategoryModel {}

class FakeCatalogItemModel extends Fake implements CatalogItemModel {}

void main() {
  late MockCategoryDao mockCategoryDao;
  late MockCatalogItemDao mockCatalogItemDao;

  setUpAll(() {
    registerFallbackValue(FakeCategoryModel());
    registerFallbackValue(FakeCatalogItemModel());
  });

  setUp(() {
    mockCategoryDao = MockCategoryDao();
    mockCatalogItemDao = MockCatalogItemDao();
  });

  group('CatalogSeedService', () {
    test(
      'seeds starter categories and items once when database is empty',
      () async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final service = CatalogSeedService(
          categoryDao: mockCategoryDao,
          catalogItemDao: mockCatalogItemDao,
          prefs: prefs,
        );

        var nextCatId = 1;
        when(() => mockCategoryDao.getTotalCount()).thenAnswer((_) async => 0);
        when(() => mockCatalogItemDao.getTotalCount())
            .thenAnswer((_) async => 0);
        when(() => mockCategoryDao.insertItem(any()))
            .thenAnswer((_) async => nextCatId++);
        when(() => mockCatalogItemDao.insertItems(any())).thenAnswer((
          invocation,
        ) async {
          final items =
              invocation.positionalArguments.first as List<CatalogItemModel>;
          return List<int>.generate(items.length, (i) => i + 1);
        });

        await service.seedIfNeeded();

        verify(() => mockCategoryDao.insertItem(any())).called(10);
        final captured =
            verify(() => mockCatalogItemDao.insertItems(captureAny()))
                    .captured
                    .single
                as List<CatalogItemModel>;
        expect(captured.length, greaterThanOrEqualTo(40));
        expect(
          captured.every((item) => (item.imageUri ?? '').startsWith('emoji:')),
          isTrue,
        );
        expect(prefs.getBool(CatalogSeedService.seededPrefKey), isTrue);
        expect(
          prefs.getBool(CatalogSeedService.visualsBackfilledPrefKey),
          isTrue,
        );

        // Calling a second time is a no-op
        clearInteractions(mockCategoryDao);
        clearInteractions(mockCatalogItemDao);
        await service.seedIfNeeded();
        verifyNoMoreInteractions(mockCategoryDao);
        verifyNoMoreInteractions(mockCatalogItemDao);
      },
    );

    test(
      'skips seeding and marks flag if user already has categories',
      () async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final service = CatalogSeedService(
          categoryDao: mockCategoryDao,
          catalogItemDao: mockCatalogItemDao,
          prefs: prefs,
        );

        when(() => mockCategoryDao.getTotalCount()).thenAnswer((_) async => 3);
        when(() => mockCatalogItemDao.getTotalCount())
            .thenAnswer((_) async => 0);

        await service.seedIfNeeded();

        verifyNever(() => mockCategoryDao.insertItem(any()));
        verifyNever(() => mockCatalogItemDao.insertItems(any()));
        expect(prefs.getBool(CatalogSeedService.seededPrefKey), isTrue);
        expect(
          prefs.getBool(CatalogSeedService.visualsBackfilledPrefKey),
          isTrue,
        );
      },
    );

    test('backfills empty imageUri items once without overwriting custom user visuals', () async {
      SharedPreferences.setMockInitialValues({
        CatalogSeedService.seededPrefKey: true,
      });
      final prefs = await SharedPreferences.getInstance();
      final service = CatalogSeedService(
        categoryDao: mockCategoryDao,
        catalogItemDao: mockCatalogItemDao,
        prefs: prefs,
      );

      final apples = CatalogItemModel(id: 1, name: 'Apples', defaultUnit: 'kg');
      final customBanana = CatalogItemModel(
        id: 2,
        name: 'Bananas',
        defaultUnit: 'dozen',
        imageUri: 'https://example.com/banana.png',
      );
      final unknownItem = CatalogItemModel(
        id: 3,
        name: 'Mystery Item',
        defaultUnit: null,
      );

      when(() => mockCatalogItemDao.getAllItems())
          .thenAnswer((_) async => [apples, customBanana, unknownItem]);
      when(() => mockCatalogItemDao.updateItem(any())).thenAnswer((_) async {});

      await service.seedIfNeeded();

      final updated =
          verify(() => mockCatalogItemDao.updateItem(captureAny()))
                  .captured
                  .single
              as CatalogItemModel;
      expect(updated.id, 1);
      expect(updated.imageUri, 'emoji:🍎');
      expect(
        prefs.getBool(CatalogSeedService.visualsBackfilledPrefKey),
        isTrue,
      );

      // Second run is a no-op
      clearInteractions(mockCatalogItemDao);
      await service.seedIfNeeded();
      verifyNoMoreInteractions(mockCatalogItemDao);
    });
  });
}
