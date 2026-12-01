import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_planner_app/core/db/dao/catalog_item_dao.dart';
import 'package:grocery_planner_app/core/db/dao/category_dao.dart';
import 'package:grocery_planner_app/features/catalog/data/datasources/catalog_data_source.dart';
import 'package:grocery_planner_app/features/shared/data/models/catalog_item_model.dart';
import 'package:grocery_planner_app/features/shared/data/models/category_model.dart';
import 'package:mocktail/mocktail.dart';

class MockCatalogItemDao extends Mock implements CatalogItemDao {}

class MockCategoryDao extends Mock implements CategoryDao {}

void main() {
  late MockCatalogItemDao mockCatalogDao;
  late MockCategoryDao mockCategoryDao;
  late CatalogLocalDataSourceImpl dataSource;

  setUp(() {
    mockCatalogDao = MockCatalogItemDao();
    mockCategoryDao = MockCategoryDao();
    dataSource = CatalogLocalDataSourceImpl(
      catalogItemDao: mockCatalogDao,
      categoryDao: mockCategoryDao,
    );
  });

  group('CatalogLocalDataSourceImpl', () {
    test('getCatalogById returns hydrated CatalogItem', () async {
      when(() => mockCatalogDao.getItemById(1)).thenAnswer(
        (_) async => CatalogItemModel(
          id: 1,
          name: 'Miniket Rice',
          defaultUnit: 'kg',
          categoryId: 2,
        ),
      );
      when(() => mockCategoryDao.getItemById(2))
          .thenAnswer((_) async => CategoryModel(id: 2, name: 'Rice & Grains'));

      final item = await dataSource.getCatalogById(1);
      expect(item.id, 1);
      expect(item.name, 'Miniket Rice');
      expect(item.category?.name, 'Rice & Grains');
    });

    test(
      'getCatalogsByCategory resolves category name and hydrates items',
      () async {
        when(() => mockCategoryDao.getCategoryByName('Vegetables'))
            .thenAnswer((_) async => CategoryModel(id: 3, name: 'Vegetables'));
        when(() => mockCatalogDao.getItemsByCategoryId(3)).thenAnswer(
          (_) async => [
            CatalogItemModel(
              id: 5,
              name: 'Potatoes',
              defaultUnit: 'kg',
              categoryId: 3,
            ),
          ],
        );
        when(() => mockCategoryDao.getItemById(3))
            .thenAnswer((_) async => CategoryModel(id: 3, name: 'Vegetables'));

        final items = await dataSource.getCatalogsByCategory('Vegetables');
        expect(items, hasLength(1));
        expect(items.first.name, 'Potatoes');
        expect(items.first.category?.name, 'Vegetables');
      },
    );

    test('searchCatalogs wraps query with SQL wildcards', () async {
      when(() => mockCatalogDao.searchItemsByName('%rice%')).thenAnswer(
        (_) async => [
          CatalogItemModel(id: 1, name: 'Miniket Rice', defaultUnit: 'kg'),
        ],
      );

      final items = await dataSource.searchCatalogs('rice');
      expect(items, hasLength(1));
      expect(items.first.name, 'Miniket Rice');
    });
  });
}
