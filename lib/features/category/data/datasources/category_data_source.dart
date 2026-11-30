import 'package:grocery_planner_app/core/db/dao/category_dao.dart';
import 'package:grocery_planner_app/features/shared/data/models/category_model.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/category.dart';

/// Interface for local grocery data operations
abstract class CategoryDataSource {
  /// Fetches all categories from db
  Future<List<Category>> getCategories();

  /// Searches for categories by their name
  Future<List<Category>> searchCategories(String query);

  /// Fetches a category by its ID
  Future<Category> getCategoryById(int id);

  /// Adds a new category to db
  Future<Category> addCategory(Category item);

  /// Updates an existing category in db
  Future<Category> updateCategory(Category item);

  /// Deletes a category from db
  Future<void> deleteCategory(int id);
}

class CategoryLocalDataSourceImpl extends CategoryDataSource {
  final CategoryDao categoryItemDao;

  CategoryLocalDataSourceImpl({required this.categoryItemDao});

  @override
  Future<Category> addCategory(Category item) async {
    try {
      final categoryModel = CategoryModel.fromEntity(item);
      final insertedId = await categoryItemDao.insertItem(categoryModel);
      return item.copyWith(id: insertedId);
    } catch (e) {
      throw Exception('Failed to add category item: $e');
    }
  }

  @override
  Future<void> deleteCategory(int id) async {
    try {
      await categoryItemDao.deleteItemById(id);
    } catch (e) {
      throw Exception('Failed to delete category item: $e');
    }
  }

  @override
  Future<List<Category>> getCategories() async {
    try {
      final categoryItemModels = await categoryItemDao.getAllItems();
      return categoryItemModels.map((item) => item.toEntity()).toList();
    } catch (e) {
      throw Exception('Failed to fetch category items: $e');
    }
  }

  @override
  Future<Category> getCategoryById(int id) async {
    try {
      final model = await categoryItemDao.getItemById(id);
      if (model == null) {
        throw Exception('Category not found with ID: $id');
      }
      return model.toEntity();
    } catch (e) {
      throw Exception('Failed to fetch category by ID: $e');
    }
  }

  @override
  Future<List<Category>> searchCategories(String query) async {
    try {
      final trimmed = query.trim();
      if (trimmed.isEmpty) {
        return await getCategories();
      }
      final models = await categoryItemDao.searchItemsByName('%$trimmed%');
      return models.map((item) => item.toEntity()).toList();
    } catch (e) {
      throw Exception('Failed to search categories: $e');
    }
  }

  @override
  Future<Category> updateCategory(Category item) async {
    try {
      final categoryModel = CategoryModel.fromEntity(item);
      await categoryItemDao.updateItem(categoryModel);
      return item;
    } catch (e) {
      throw Exception('Failed to update category item: $e');
    }
  }
}
