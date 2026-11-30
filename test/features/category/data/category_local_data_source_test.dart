import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_planner_app/core/db/dao/category_dao.dart';
import 'package:grocery_planner_app/features/category/data/datasources/category_data_source.dart';
import 'package:grocery_planner_app/features/shared/data/models/category_model.dart';
import 'package:mocktail/mocktail.dart';

class MockCategoryDao extends Mock implements CategoryDao {}

void main() {
  late MockCategoryDao mockCategoryDao;
  late CategoryLocalDataSourceImpl dataSource;

  setUp(() {
    mockCategoryDao = MockCategoryDao();
    dataSource = CategoryLocalDataSourceImpl(categoryItemDao: mockCategoryDao);
  });

  group('CategoryLocalDataSourceImpl', () {
    test('getCategoryById returns entity when found', () async {
      when(() => mockCategoryDao.getItemById(4)).thenAnswer(
        (_) async => CategoryModel(id: 4, name: 'Fruits', description: 'Fresh'),
      );

      final category = await dataSource.getCategoryById(4);
      expect(category.id, 4);
      expect(category.name, 'Fruits');
    });

    test('getCategoryById throws when not found', () async {
      when(() => mockCategoryDao.getItemById(99)).thenAnswer((_) async => null);

      expect(
        () => dataSource.getCategoryById(99),
        throwsException,
      );
    });

    test('searchCategories queries DAO with wildcards', () async {
      when(() => mockCategoryDao.searchItemsByName('%fish%')).thenAnswer(
        (_) async => [CategoryModel(id: 5, name: 'Meat & Fish')],
      );

      final results = await dataSource.searchCategories('fish');
      expect(results, hasLength(1));
      expect(results.first.name, 'Meat & Fish');
    });
  });
}
