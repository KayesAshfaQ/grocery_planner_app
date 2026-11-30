// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// **************************************************************************
// FloorGenerator
// **************************************************************************

abstract class $AppDatabaseBuilderContract {
  /// Adds migrations to the builder.
  $AppDatabaseBuilderContract addMigrations(List<Migration> migrations);

  /// Adds a database [Callback] to the builder.
  $AppDatabaseBuilderContract addCallback(Callback callback);

  /// Creates the database and initializes it.
  Future<AppDatabase> build();
}

// ignore: avoid_classes_with_only_static_members
class $FloorAppDatabase {
  /// Creates a database builder for a persistent database.
  /// Once a database is built, you should keep a reference to it and re-use it.
  static $AppDatabaseBuilderContract databaseBuilder(String name) =>
      _$AppDatabaseBuilder(name);

  /// Creates a database builder for an in memory database.
  /// Information stored in an in memory database disappears when the process is killed.
  /// Once a database is built, you should keep a reference to it and re-use it.
  static $AppDatabaseBuilderContract inMemoryDatabaseBuilder() =>
      _$AppDatabaseBuilder(null);
}

class _$AppDatabaseBuilder implements $AppDatabaseBuilderContract {
  _$AppDatabaseBuilder(this.name);

  final String? name;

  final List<Migration> _migrations = [];

  Callback? _callback;

  @override
  $AppDatabaseBuilderContract addMigrations(List<Migration> migrations) {
    _migrations.addAll(migrations);
    return this;
  }

  @override
  $AppDatabaseBuilderContract addCallback(Callback callback) {
    _callback = callback;
    return this;
  }

  @override
  Future<AppDatabase> build() async {
    final path = name != null
        ? await sqfliteDatabaseFactory.getDatabasePath(name!)
        : ':memory:';
    final database = _$AppDatabase();
    database.database = await database.open(
      path,
      _migrations,
      _callback,
    );
    return database;
  }
}

class _$AppDatabase extends AppDatabase {
  _$AppDatabase([StreamController<String>? listener]) {
    changeListener = listener ?? StreamController<String>.broadcast();
  }

  CategoryDao? _categoryDaoInstance;

  CatalogItemDao? _catalogItemDaoInstance;

  PurchaseDao? _purchaseDaoInstance;

  ScheduleDao? _scheduleDaoInstance;

  PriceHistoryDao? _priceHistoryDaoInstance;

  Future<sqflite.Database> open(
    String path,
    List<Migration> migrations, [
    Callback? callback,
  ]) async {
    final databaseOptions = sqflite.OpenDatabaseOptions(
      version: 3,
      onConfigure: (database) async {
        await database.execute('PRAGMA foreign_keys = ON');
        await callback?.onConfigure?.call(database);
      },
      onOpen: (database) async {
        await callback?.onOpen?.call(database);
      },
      onUpgrade: (database, startVersion, endVersion) async {
        await MigrationAdapter.runMigrations(
            database, startVersion, endVersion, migrations);

        await callback?.onUpgrade?.call(database, startVersion, endVersion);
      },
      onCreate: (database, version) async {
        await database.execute(
            'CREATE TABLE IF NOT EXISTS `categories` (`id` INTEGER PRIMARY KEY AUTOINCREMENT, `name` TEXT, `description` TEXT, `image_uri` TEXT)');
        await database.execute(
            'CREATE TABLE IF NOT EXISTS `catalog_items` (`id` INTEGER PRIMARY KEY AUTOINCREMENT, `name` TEXT NOT NULL, `default_unit` TEXT, `barcode` TEXT, `category_id` INTEGER, `image_uri` TEXT)');
        await database.execute(
            'CREATE TABLE IF NOT EXISTS `price_history` (`id` INTEGER PRIMARY KEY AUTOINCREMENT, `catalog_id` INTEGER NOT NULL, `price` REAL NOT NULL, `recorded_at` TEXT NOT NULL)');
        await database.execute(
            'CREATE TABLE IF NOT EXISTS `purchase_lists` (`id` INTEGER PRIMARY KEY AUTOINCREMENT, `name` TEXT, `is_completed` INTEGER, `budget` REAL, `currency_symbol` TEXT, `note` TEXT, `created_at` INTEGER)');
        await database.execute(
            'CREATE TABLE IF NOT EXISTS `purchase_list_items` (`id` INTEGER PRIMARY KEY AUTOINCREMENT, `list_id` INTEGER NOT NULL, `catalog_id` INTEGER, `custom_name` TEXT, `quantity` REAL NOT NULL, `unit_price` REAL, `note` TEXT, `is_purchased` INTEGER NOT NULL, `purchased_at` TEXT)');
        await database.execute(
            'CREATE TABLE IF NOT EXISTS `purchase_price_history` (`id` INTEGER PRIMARY KEY AUTOINCREMENT, `item_id` INTEGER, `price` REAL NOT NULL, `recorded_at` TEXT NOT NULL)');
        await database.execute(
            'CREATE TABLE IF NOT EXISTS `purchase_schedules` (`id` INTEGER PRIMARY KEY AUTOINCREMENT, `list_id` INTEGER NOT NULL, `market_date` INTEGER NOT NULL, `notify_at` INTEGER, `store_address` TEXT, `note` TEXT, `is_completed` INTEGER NOT NULL, `recurrence_rule` TEXT)');
        await database.execute(
            'CREATE TABLE IF NOT EXISTS `purchase_locations` (`id` INTEGER PRIMARY KEY AUTOINCREMENT, `list_id` INTEGER NOT NULL, `latitude` REAL, `longitude` REAL, `address` TEXT)');
        await database.execute(
            'CREATE TABLE IF NOT EXISTS `recipes` (`id` INTEGER PRIMARY KEY AUTOINCREMENT, `title` TEXT NOT NULL, `instructions` TEXT)');
        await database.execute(
            'CREATE TABLE IF NOT EXISTS `recipe_ingredients` (`id` INTEGER PRIMARY KEY AUTOINCREMENT, `recipe_id` INTEGER NOT NULL, `catalog_id` INTEGER NOT NULL, `quantity` REAL, `unit` TEXT)');

        await callback?.onCreate?.call(database, version);
      },
    );
    return sqfliteDatabaseFactory.openDatabase(path, options: databaseOptions);
  }

  @override
  CategoryDao get categoryDao {
    return _categoryDaoInstance ??= _$CategoryDao(database, changeListener);
  }

  @override
  CatalogItemDao get catalogItemDao {
    return _catalogItemDaoInstance ??=
        _$CatalogItemDao(database, changeListener);
  }

  @override
  PurchaseDao get purchaseDao {
    return _purchaseDaoInstance ??= _$PurchaseDao(database, changeListener);
  }

  @override
  ScheduleDao get scheduleDao {
    return _scheduleDaoInstance ??= _$ScheduleDao(database, changeListener);
  }

  @override
  PriceHistoryDao get priceHistoryDao {
    return _priceHistoryDaoInstance ??=
        _$PriceHistoryDao(database, changeListener);
  }
}

class _$CategoryDao extends CategoryDao {
  _$CategoryDao(
    this.database,
    this.changeListener,
  )   : _queryAdapter = QueryAdapter(database),
        _categoryModelInsertionAdapter = InsertionAdapter(
            database,
            'categories',
            (CategoryModel item) => <String, Object?>{
                  'id': item.id,
                  'name': item.name,
                  'description': item.description,
                  'image_uri': item.imageUri
                }),
        _categoryModelUpdateAdapter = UpdateAdapter(
            database,
            'categories',
            ['id'],
            (CategoryModel item) => <String, Object?>{
                  'id': item.id,
                  'name': item.name,
                  'description': item.description,
                  'image_uri': item.imageUri
                }),
        _categoryModelDeletionAdapter = DeletionAdapter(
            database,
            'categories',
            ['id'],
            (CategoryModel item) => <String, Object?>{
                  'id': item.id,
                  'name': item.name,
                  'description': item.description,
                  'image_uri': item.imageUri
                });

  final sqflite.DatabaseExecutor database;

  final StreamController<String> changeListener;

  final QueryAdapter _queryAdapter;

  final InsertionAdapter<CategoryModel> _categoryModelInsertionAdapter;

  final UpdateAdapter<CategoryModel> _categoryModelUpdateAdapter;

  final DeletionAdapter<CategoryModel> _categoryModelDeletionAdapter;

  @override
  Future<List<CategoryModel>> getAllItems() async {
    return _queryAdapter.queryList('SELECT * FROM categories ORDER BY name ASC',
        mapper: (Map<String, Object?> row) => CategoryModel(
            id: row['id'] as int?,
            name: row['name'] as String?,
            description: row['description'] as String?,
            imageUri: row['image_uri'] as String?));
  }

  @override
  Future<CategoryModel?> getItemById(int id) async {
    return _queryAdapter.query('SELECT * FROM categories WHERE id = ?1',
        mapper: (Map<String, Object?> row) => CategoryModel(
            id: row['id'] as int?,
            name: row['name'] as String?,
            description: row['description'] as String?,
            imageUri: row['image_uri'] as String?),
        arguments: [id]);
  }

  @override
  Future<void> deleteItemById(int id) async {
    await _queryAdapter
        .queryNoReturn('DELETE FROM categories WHERE id = ?1', arguments: [id]);
  }

  @override
  Future<List<CategoryModel>> searchItemsByName(String query) async {
    return _queryAdapter.queryList(
        'SELECT * FROM categories WHERE name LIKE ?1 ORDER BY name ASC',
        mapper: (Map<String, Object?> row) => CategoryModel(
            id: row['id'] as int?,
            name: row['name'] as String?,
            description: row['description'] as String?,
            imageUri: row['image_uri'] as String?),
        arguments: [query]);
  }

  @override
  Future<CategoryModel?> getCategoryByName(String name) async {
    return _queryAdapter.query(
        'SELECT * FROM categories WHERE LOWER(name) = LOWER(?1) LIMIT 1',
        mapper: (Map<String, Object?> row) => CategoryModel(
            id: row['id'] as int?,
            name: row['name'] as String?,
            description: row['description'] as String?,
            imageUri: row['image_uri'] as String?),
        arguments: [name]);
  }

  @override
  Future<int?> getTotalCount() async {
    return _queryAdapter.query('SELECT COUNT(*) FROM categories',
        mapper: (Map<String, Object?> row) => row.values.first as int);
  }

  @override
  Future<int?> checkItemExists(String name) async {
    return _queryAdapter.query(
        'SELECT COUNT(*) FROM categories WHERE name = ?1',
        mapper: (Map<String, Object?> row) => row.values.first as int,
        arguments: [name]);
  }

  @override
  Future<int> insertItem(CategoryModel item) {
    return _categoryModelInsertionAdapter.insertAndReturnId(
        item, OnConflictStrategy.abort);
  }

  @override
  Future<void> updateItem(CategoryModel item) async {
    await _categoryModelUpdateAdapter.update(item, OnConflictStrategy.abort);
  }

  @override
  Future<void> deleteItem(CategoryModel item) async {
    await _categoryModelDeletionAdapter.delete(item);
  }
}

class _$CatalogItemDao extends CatalogItemDao {
  _$CatalogItemDao(
    this.database,
    this.changeListener,
  )   : _queryAdapter = QueryAdapter(database),
        _catalogItemModelInsertionAdapter = InsertionAdapter(
            database,
            'catalog_items',
            (CatalogItemModel item) => <String, Object?>{
                  'id': item.id,
                  'name': item.name,
                  'default_unit': item.defaultUnit,
                  'barcode': item.barcode,
                  'category_id': item.categoryId,
                  'image_uri': item.imageUri
                }),
        _catalogItemModelUpdateAdapter = UpdateAdapter(
            database,
            'catalog_items',
            ['id'],
            (CatalogItemModel item) => <String, Object?>{
                  'id': item.id,
                  'name': item.name,
                  'default_unit': item.defaultUnit,
                  'barcode': item.barcode,
                  'category_id': item.categoryId,
                  'image_uri': item.imageUri
                }),
        _catalogItemModelDeletionAdapter = DeletionAdapter(
            database,
            'catalog_items',
            ['id'],
            (CatalogItemModel item) => <String, Object?>{
                  'id': item.id,
                  'name': item.name,
                  'default_unit': item.defaultUnit,
                  'barcode': item.barcode,
                  'category_id': item.categoryId,
                  'image_uri': item.imageUri
                });

  final sqflite.DatabaseExecutor database;

  final StreamController<String> changeListener;

  final QueryAdapter _queryAdapter;

  final InsertionAdapter<CatalogItemModel> _catalogItemModelInsertionAdapter;

  final UpdateAdapter<CatalogItemModel> _catalogItemModelUpdateAdapter;

  final DeletionAdapter<CatalogItemModel> _catalogItemModelDeletionAdapter;

  @override
  Future<List<CatalogItemModel>> getAllItems() async {
    return _queryAdapter.queryList(
        'SELECT * FROM catalog_items ORDER BY name ASC',
        mapper: (Map<String, Object?> row) => CatalogItemModel(
            id: row['id'] as int?,
            name: row['name'] as String,
            defaultUnit: row['default_unit'] as String?,
            barcode: row['barcode'] as String?,
            categoryId: row['category_id'] as int?,
            imageUri: row['image_uri'] as String?));
  }

  @override
  Future<CatalogItemModel?> getItemById(int id) async {
    return _queryAdapter.query('SELECT * FROM catalog_items WHERE id = ?1',
        mapper: (Map<String, Object?> row) => CatalogItemModel(
            id: row['id'] as int?,
            name: row['name'] as String,
            defaultUnit: row['default_unit'] as String?,
            barcode: row['barcode'] as String?,
            categoryId: row['category_id'] as int?,
            imageUri: row['image_uri'] as String?),
        arguments: [id]);
  }

  @override
  Future<void> deleteItemById(int id) async {
    await _queryAdapter.queryNoReturn('DELETE FROM catalog_items WHERE id = ?1',
        arguments: [id]);
  }

  @override
  Future<List<CatalogItemModel>> searchItemsByName(String query) async {
    return _queryAdapter.queryList(
        'SELECT * FROM catalog_items WHERE name LIKE ?1 ORDER BY name ASC',
        mapper: (Map<String, Object?> row) => CatalogItemModel(
            id: row['id'] as int?,
            name: row['name'] as String,
            defaultUnit: row['default_unit'] as String?,
            barcode: row['barcode'] as String?,
            categoryId: row['category_id'] as int?,
            imageUri: row['image_uri'] as String?),
        arguments: [query]);
  }

  @override
  Future<int?> checkItemExists(String name) async {
    return _queryAdapter.query(
        'SELECT COUNT(*) FROM catalog_items WHERE name = ?1',
        mapper: (Map<String, Object?> row) => row.values.first as int,
        arguments: [name]);
  }

  @override
  Future<List<CatalogItemModel>> getItemsByCategoryId(int categoryId) async {
    return _queryAdapter.queryList(
        'SELECT * FROM catalog_items WHERE category_id = ?1 ORDER BY name ASC',
        mapper: (Map<String, Object?> row) => CatalogItemModel(
            id: row['id'] as int?,
            name: row['name'] as String,
            defaultUnit: row['default_unit'] as String?,
            barcode: row['barcode'] as String?,
            categoryId: row['category_id'] as int?,
            imageUri: row['image_uri'] as String?),
        arguments: [categoryId]);
  }

  @override
  Future<int?> getTotalCount() async {
    return _queryAdapter.query('SELECT COUNT(*) FROM catalog_items',
        mapper: (Map<String, Object?> row) => row.values.first as int);
  }

  @override
  Future<int> insertItem(CatalogItemModel item) {
    return _catalogItemModelInsertionAdapter.insertAndReturnId(
        item, OnConflictStrategy.abort);
  }

  @override
  Future<List<int>> insertItems(List<CatalogItemModel> items) {
    return _catalogItemModelInsertionAdapter.insertListAndReturnIds(
        items, OnConflictStrategy.abort);
  }

  @override
  Future<void> updateItem(CatalogItemModel item) async {
    await _catalogItemModelUpdateAdapter.update(item, OnConflictStrategy.abort);
  }

  @override
  Future<void> deleteItem(CatalogItemModel item) async {
    await _catalogItemModelDeletionAdapter.delete(item);
  }
}

class _$PurchaseDao extends PurchaseDao {
  _$PurchaseDao(
    this.database,
    this.changeListener,
  )   : _queryAdapter = QueryAdapter(database),
        _purchaseListModelInsertionAdapter = InsertionAdapter(
            database,
            'purchase_lists',
            (PurchaseListModel item) => <String, Object?>{
                  'id': item.id,
                  'name': item.name,
                  'is_completed': item.isCompleted == null
                      ? null
                      : (item.isCompleted! ? 1 : 0),
                  'budget': item.budget,
                  'currency_symbol': item.currencySymbol,
                  'note': item.note,
                  'created_at':
                      _nullableDateTimeConverter.encode(item.createdAt)
                }),
        _purchaseItemModelInsertionAdapter = InsertionAdapter(
            database,
            'purchase_list_items',
            (PurchaseItemModel item) => <String, Object?>{
                  'id': item.id,
                  'list_id': item.listId,
                  'catalog_id': item.catalogId,
                  'custom_name': item.customName,
                  'quantity': item.quantity,
                  'unit_price': item.unitPrice,
                  'note': item.note,
                  'is_purchased': item.isPurchased ? 1 : 0,
                  'purchased_at': item.purchasedAt
                }),
        _purchaseListModelUpdateAdapter = UpdateAdapter(
            database,
            'purchase_lists',
            ['id'],
            (PurchaseListModel item) => <String, Object?>{
                  'id': item.id,
                  'name': item.name,
                  'is_completed': item.isCompleted == null
                      ? null
                      : (item.isCompleted! ? 1 : 0),
                  'budget': item.budget,
                  'currency_symbol': item.currencySymbol,
                  'note': item.note,
                  'created_at':
                      _nullableDateTimeConverter.encode(item.createdAt)
                }),
        _purchaseItemModelUpdateAdapter = UpdateAdapter(
            database,
            'purchase_list_items',
            ['id'],
            (PurchaseItemModel item) => <String, Object?>{
                  'id': item.id,
                  'list_id': item.listId,
                  'catalog_id': item.catalogId,
                  'custom_name': item.customName,
                  'quantity': item.quantity,
                  'unit_price': item.unitPrice,
                  'note': item.note,
                  'is_purchased': item.isPurchased ? 1 : 0,
                  'purchased_at': item.purchasedAt
                }),
        _purchaseListModelDeletionAdapter = DeletionAdapter(
            database,
            'purchase_lists',
            ['id'],
            (PurchaseListModel item) => <String, Object?>{
                  'id': item.id,
                  'name': item.name,
                  'is_completed': item.isCompleted == null
                      ? null
                      : (item.isCompleted! ? 1 : 0),
                  'budget': item.budget,
                  'currency_symbol': item.currencySymbol,
                  'note': item.note,
                  'created_at':
                      _nullableDateTimeConverter.encode(item.createdAt)
                }),
        _purchaseItemModelDeletionAdapter = DeletionAdapter(
            database,
            'purchase_list_items',
            ['id'],
            (PurchaseItemModel item) => <String, Object?>{
                  'id': item.id,
                  'list_id': item.listId,
                  'catalog_id': item.catalogId,
                  'custom_name': item.customName,
                  'quantity': item.quantity,
                  'unit_price': item.unitPrice,
                  'note': item.note,
                  'is_purchased': item.isPurchased ? 1 : 0,
                  'purchased_at': item.purchasedAt
                });

  final sqflite.DatabaseExecutor database;

  final StreamController<String> changeListener;

  final QueryAdapter _queryAdapter;

  final InsertionAdapter<PurchaseListModel> _purchaseListModelInsertionAdapter;

  final InsertionAdapter<PurchaseItemModel> _purchaseItemModelInsertionAdapter;

  final UpdateAdapter<PurchaseListModel> _purchaseListModelUpdateAdapter;

  final UpdateAdapter<PurchaseItemModel> _purchaseItemModelUpdateAdapter;

  final DeletionAdapter<PurchaseListModel> _purchaseListModelDeletionAdapter;

  final DeletionAdapter<PurchaseItemModel> _purchaseItemModelDeletionAdapter;

  @override
  Future<List<PurchaseListModel>> getAllLists() async {
    return _queryAdapter.queryList(
        'SELECT * FROM purchase_lists ORDER BY created_at DESC',
        mapper: (Map<String, Object?> row) => PurchaseListModel(
            id: row['id'] as int?,
            name: row['name'] as String?,
            isCompleted: row['is_completed'] == null
                ? null
                : (row['is_completed'] as int) != 0,
            budget: row['budget'] as double?,
            currencySymbol: row['currency_symbol'] as String?,
            note: row['note'] as String?,
            createdAt:
                _nullableDateTimeConverter.decode(row['created_at'] as int?)));
  }

  @override
  Future<PurchaseListModel?> getListById(int id) async {
    return _queryAdapter.query('SELECT * FROM purchase_lists WHERE id = ?1',
        mapper: (Map<String, Object?> row) => PurchaseListModel(
            id: row['id'] as int?,
            name: row['name'] as String?,
            isCompleted: row['is_completed'] == null
                ? null
                : (row['is_completed'] as int) != 0,
            budget: row['budget'] as double?,
            currencySymbol: row['currency_symbol'] as String?,
            note: row['note'] as String?,
            createdAt:
                _nullableDateTimeConverter.decode(row['created_at'] as int?)),
        arguments: [id]);
  }

  @override
  Future<List<PurchaseListModel>> getListsByStatus(bool isCompleted) async {
    return _queryAdapter.queryList(
        'SELECT * FROM purchase_lists WHERE is_completed = ?1 ORDER BY created_at DESC',
        mapper: (Map<String, Object?> row) => PurchaseListModel(id: row['id'] as int?, name: row['name'] as String?, isCompleted: row['is_completed'] == null ? null : (row['is_completed'] as int) != 0, budget: row['budget'] as double?, currencySymbol: row['currency_symbol'] as String?, note: row['note'] as String?, createdAt: _nullableDateTimeConverter.decode(row['created_at'] as int?)),
        arguments: [isCompleted ? 1 : 0]);
  }

  @override
  Future<void> deleteItemsByListId(int listId) async {
    await _queryAdapter.queryNoReturn(
        'DELETE FROM purchase_list_items WHERE list_id = ?1',
        arguments: [listId]);
  }

  @override
  Future<void> deleteListById(int id) async {
    await _queryAdapter.queryNoReturn(
        'DELETE FROM purchase_lists WHERE id = ?1',
        arguments: [id]);
  }

  @override
  Future<List<PurchaseListModel>> getListsByDateRange(
    int startTime,
    int endTime,
  ) async {
    return _queryAdapter.queryList(
        'SELECT * FROM purchase_lists WHERE created_at BETWEEN ?1 AND ?2 ORDER BY created_at DESC',
        mapper: (Map<String, Object?> row) => PurchaseListModel(id: row['id'] as int?, name: row['name'] as String?, isCompleted: row['is_completed'] == null ? null : (row['is_completed'] as int) != 0, budget: row['budget'] as double?, currencySymbol: row['currency_symbol'] as String?, note: row['note'] as String?, createdAt: _nullableDateTimeConverter.decode(row['created_at'] as int?)),
        arguments: [startTime, endTime]);
  }

  @override
  Future<List<PurchaseListModel>> getListsCreatedToday(int todayStart) async {
    return _queryAdapter.queryList(
        'SELECT * FROM purchase_lists WHERE created_at >= ?1 ORDER BY created_at DESC',
        mapper: (Map<String, Object?> row) => PurchaseListModel(id: row['id'] as int?, name: row['name'] as String?, isCompleted: row['is_completed'] == null ? null : (row['is_completed'] as int) != 0, budget: row['budget'] as double?, currencySymbol: row['currency_symbol'] as String?, note: row['note'] as String?, createdAt: _nullableDateTimeConverter.decode(row['created_at'] as int?)),
        arguments: [todayStart]);
  }

  @override
  Future<List<PurchaseListModel>> getListsCreatedThisWeek(int weekStart) async {
    return _queryAdapter.queryList(
        'SELECT * FROM purchase_lists WHERE created_at >= ?1 ORDER BY created_at DESC',
        mapper: (Map<String, Object?> row) => PurchaseListModel(id: row['id'] as int?, name: row['name'] as String?, isCompleted: row['is_completed'] == null ? null : (row['is_completed'] as int) != 0, budget: row['budget'] as double?, currencySymbol: row['currency_symbol'] as String?, note: row['note'] as String?, createdAt: _nullableDateTimeConverter.decode(row['created_at'] as int?)),
        arguments: [weekStart]);
  }

  @override
  Future<List<PurchaseListModel>> getListsCreatedThisMonth(
      int monthStart) async {
    return _queryAdapter.queryList(
        'SELECT * FROM purchase_lists WHERE created_at >= ?1 ORDER BY created_at DESC',
        mapper: (Map<String, Object?> row) => PurchaseListModel(id: row['id'] as int?, name: row['name'] as String?, isCompleted: row['is_completed'] == null ? null : (row['is_completed'] as int) != 0, budget: row['budget'] as double?, currencySymbol: row['currency_symbol'] as String?, note: row['note'] as String?, createdAt: _nullableDateTimeConverter.decode(row['created_at'] as int?)),
        arguments: [monthStart]);
  }

  @override
  Future<List<PurchaseItemModel>> getAllItems() async {
    return _queryAdapter.queryList(
        'SELECT * FROM purchase_list_items ORDER BY id DESC',
        mapper: (Map<String, Object?> row) => PurchaseItemModel(
            id: row['id'] as int?,
            listId: row['list_id'] as int,
            catalogId: row['catalog_id'] as int?,
            customName: row['custom_name'] as String?,
            quantity: row['quantity'] as double,
            unitPrice: row['unit_price'] as double?,
            note: row['note'] as String?,
            isPurchased: (row['is_purchased'] as int) != 0,
            purchasedAt: row['purchased_at'] as String?));
  }

  @override
  Future<List<PurchaseItemModel>> getAllItemsByListId(int listId) async {
    return _queryAdapter.queryList(
        'SELECT * FROM purchase_list_items WHERE list_id = ?1 ORDER BY id DESC',
        mapper: (Map<String, Object?> row) => PurchaseItemModel(
            id: row['id'] as int?,
            listId: row['list_id'] as int,
            catalogId: row['catalog_id'] as int?,
            customName: row['custom_name'] as String?,
            quantity: row['quantity'] as double,
            unitPrice: row['unit_price'] as double?,
            note: row['note'] as String?,
            isPurchased: (row['is_purchased'] as int) != 0,
            purchasedAt: row['purchased_at'] as String?),
        arguments: [listId]);
  }

  @override
  Future<PurchaseItemModel?> getItemById(int id) async {
    return _queryAdapter.query(
        'SELECT * FROM purchase_list_items WHERE id = ?1',
        mapper: (Map<String, Object?> row) => PurchaseItemModel(
            id: row['id'] as int?,
            listId: row['list_id'] as int,
            catalogId: row['catalog_id'] as int?,
            customName: row['custom_name'] as String?,
            quantity: row['quantity'] as double,
            unitPrice: row['unit_price'] as double?,
            note: row['note'] as String?,
            isPurchased: (row['is_purchased'] as int) != 0,
            purchasedAt: row['purchased_at'] as String?),
        arguments: [id]);
  }

  @override
  Future<void> deleteItemById(int id) async {
    await _queryAdapter.queryNoReturn(
        'DELETE FROM purchase_list_items WHERE id = ?1',
        arguments: [id]);
  }

  @override
  Future<int> insertList(PurchaseListModel item) {
    return _purchaseListModelInsertionAdapter.insertAndReturnId(
        item, OnConflictStrategy.abort);
  }

  @override
  Future<int> insertItem(PurchaseItemModel item) {
    return _purchaseItemModelInsertionAdapter.insertAndReturnId(
        item, OnConflictStrategy.abort);
  }

  @override
  Future<List<int>> insertItems(List<PurchaseItemModel> items) {
    return _purchaseItemModelInsertionAdapter.insertListAndReturnIds(
        items, OnConflictStrategy.abort);
  }

  @override
  Future<void> updateList(PurchaseListModel item) async {
    await _purchaseListModelUpdateAdapter.update(
        item, OnConflictStrategy.abort);
  }

  @override
  Future<void> updateItem(PurchaseItemModel item) async {
    await _purchaseItemModelUpdateAdapter.update(
        item, OnConflictStrategy.abort);
  }

  @override
  Future<void> deleteList(PurchaseListModel item) async {
    await _purchaseListModelDeletionAdapter.delete(item);
  }

  @override
  Future<void> deleteItem(PurchaseItemModel item) async {
    await _purchaseItemModelDeletionAdapter.delete(item);
  }
}

class _$ScheduleDao extends ScheduleDao {
  _$ScheduleDao(
    this.database,
    this.changeListener,
  )   : _queryAdapter = QueryAdapter(database),
        _purchaseScheduleModelInsertionAdapter = InsertionAdapter(
            database,
            'purchase_schedules',
            (PurchaseScheduleModel item) => <String, Object?>{
                  'id': item.id,
                  'list_id': item.listId,
                  'market_date': _dateTimeConverter.encode(item.marketDate),
                  'notify_at': _nullableDateTimeConverter.encode(item.notifyAt),
                  'store_address': item.storeAddress,
                  'note': item.note,
                  'is_completed': item.isCompleted ? 1 : 0,
                  'recurrence_rule': item.recurrenceRule
                }),
        _purchaseScheduleModelUpdateAdapter = UpdateAdapter(
            database,
            'purchase_schedules',
            ['id'],
            (PurchaseScheduleModel item) => <String, Object?>{
                  'id': item.id,
                  'list_id': item.listId,
                  'market_date': _dateTimeConverter.encode(item.marketDate),
                  'notify_at': _nullableDateTimeConverter.encode(item.notifyAt),
                  'store_address': item.storeAddress,
                  'note': item.note,
                  'is_completed': item.isCompleted ? 1 : 0,
                  'recurrence_rule': item.recurrenceRule
                });

  final sqflite.DatabaseExecutor database;

  final StreamController<String> changeListener;

  final QueryAdapter _queryAdapter;

  final InsertionAdapter<PurchaseScheduleModel>
      _purchaseScheduleModelInsertionAdapter;

  final UpdateAdapter<PurchaseScheduleModel>
      _purchaseScheduleModelUpdateAdapter;

  @override
  Future<List<PurchaseScheduleModel>> getAllSchedules() async {
    return _queryAdapter.queryList(
        'SELECT * FROM purchase_schedules ORDER BY is_completed ASC, market_date ASC',
        mapper: (Map<String, Object?> row) => PurchaseScheduleModel(
            id: row['id'] as int?,
            listId: row['list_id'] as int,
            marketDate: _dateTimeConverter.decode(row['market_date'] as int),
            notifyAt:
                _nullableDateTimeConverter.decode(row['notify_at'] as int?),
            storeAddress: row['store_address'] as String?,
            note: row['note'] as String?,
            isCompleted: (row['is_completed'] as int) != 0,
            recurrenceRule: row['recurrence_rule'] as String?));
  }

  @override
  Future<PurchaseScheduleModel?> getScheduleById(int id) async {
    return _queryAdapter.query('SELECT * FROM purchase_schedules WHERE id = ?1',
        mapper: (Map<String, Object?> row) => PurchaseScheduleModel(
            id: row['id'] as int?,
            listId: row['list_id'] as int,
            marketDate: _dateTimeConverter.decode(row['market_date'] as int),
            notifyAt:
                _nullableDateTimeConverter.decode(row['notify_at'] as int?),
            storeAddress: row['store_address'] as String?,
            note: row['note'] as String?,
            isCompleted: (row['is_completed'] as int) != 0,
            recurrenceRule: row['recurrence_rule'] as String?),
        arguments: [id]);
  }

  @override
  Future<List<PurchaseScheduleModel>> getSchedulesByListId(int listId) async {
    return _queryAdapter.queryList(
        'SELECT * FROM purchase_schedules WHERE list_id = ?1 ORDER BY market_date ASC',
        mapper: (Map<String, Object?> row) => PurchaseScheduleModel(id: row['id'] as int?, listId: row['list_id'] as int, marketDate: _dateTimeConverter.decode(row['market_date'] as int), notifyAt: _nullableDateTimeConverter.decode(row['notify_at'] as int?), storeAddress: row['store_address'] as String?, note: row['note'] as String?, isCompleted: (row['is_completed'] as int) != 0, recurrenceRule: row['recurrence_rule'] as String?),
        arguments: [listId]);
  }

  @override
  Future<List<PurchaseScheduleModel>> getUpcomingSchedules(
      int fromMillis) async {
    return _queryAdapter.queryList(
        'SELECT * FROM purchase_schedules WHERE is_completed = 0 AND market_date >= ?1 ORDER BY market_date ASC',
        mapper: (Map<String, Object?> row) => PurchaseScheduleModel(id: row['id'] as int?, listId: row['list_id'] as int, marketDate: _dateTimeConverter.decode(row['market_date'] as int), notifyAt: _nullableDateTimeConverter.decode(row['notify_at'] as int?), storeAddress: row['store_address'] as String?, note: row['note'] as String?, isCompleted: (row['is_completed'] as int) != 0, recurrenceRule: row['recurrence_rule'] as String?),
        arguments: [fromMillis]);
  }

  @override
  Future<void> deleteScheduleById(int id) async {
    await _queryAdapter.queryNoReturn(
        'DELETE FROM purchase_schedules WHERE id = ?1',
        arguments: [id]);
  }

  @override
  Future<void> deleteSchedulesByListId(int listId) async {
    await _queryAdapter.queryNoReturn(
        'DELETE FROM purchase_schedules WHERE list_id = ?1',
        arguments: [listId]);
  }

  @override
  Future<int> insertSchedule(PurchaseScheduleModel schedule) {
    return _purchaseScheduleModelInsertionAdapter.insertAndReturnId(
        schedule, OnConflictStrategy.abort);
  }

  @override
  Future<void> updateSchedule(PurchaseScheduleModel schedule) async {
    await _purchaseScheduleModelUpdateAdapter.update(
        schedule, OnConflictStrategy.abort);
  }
}

class _$PriceHistoryDao extends PriceHistoryDao {
  _$PriceHistoryDao(
    this.database,
    this.changeListener,
  )   : _queryAdapter = QueryAdapter(database),
        _priceHistoryInsertionAdapter = InsertionAdapter(
            database,
            'price_history',
            (PriceHistory item) => <String, Object?>{
                  'id': item.id,
                  'catalog_id': item.catalogId,
                  'price': item.price,
                  'recorded_at': item.recordedAt
                }),
        _purchasePriceHistoryModelInsertionAdapter = InsertionAdapter(
            database,
            'purchase_price_history',
            (PurchasePriceHistoryModel item) => <String, Object?>{
                  'id': item.id,
                  'item_id': item.itemId,
                  'price': item.price,
                  'recorded_at': item.recordedAt
                });

  final sqflite.DatabaseExecutor database;

  final StreamController<String> changeListener;

  final QueryAdapter _queryAdapter;

  final InsertionAdapter<PriceHistory> _priceHistoryInsertionAdapter;

  final InsertionAdapter<PurchasePriceHistoryModel>
      _purchasePriceHistoryModelInsertionAdapter;

  @override
  Future<List<PriceHistory>> getHistoryForCatalogItem(int catalogId) async {
    return _queryAdapter.queryList(
        'SELECT * FROM price_history WHERE catalog_id = ?1 ORDER BY recorded_at ASC',
        mapper: (Map<String, Object?> row) => PriceHistory(id: row['id'] as int?, catalogId: row['catalog_id'] as int, price: row['price'] as double, recordedAt: row['recorded_at'] as String),
        arguments: [catalogId]);
  }

  @override
  Future<PriceHistory?> getLatestForCatalogItem(int catalogId) async {
    return _queryAdapter.query(
        'SELECT * FROM price_history WHERE catalog_id = ?1 ORDER BY recorded_at DESC LIMIT 1',
        mapper: (Map<String, Object?> row) => PriceHistory(id: row['id'] as int?, catalogId: row['catalog_id'] as int, price: row['price'] as double, recordedAt: row['recorded_at'] as String),
        arguments: [catalogId]);
  }

  @override
  Future<List<int>> getTrackedCatalogIds() async {
    return _queryAdapter.queryList(
        'SELECT DISTINCT catalog_id FROM price_history',
        mapper: (Map<String, Object?> row) => row.values.first as int);
  }

  @override
  Future<PurchasePriceHistoryModel?> getLatestPurchaseHistoryForItem(
      int itemId) async {
    return _queryAdapter.query(
        'SELECT * FROM purchase_price_history WHERE item_id = ?1 ORDER BY recorded_at DESC LIMIT 1',
        mapper: (Map<String, Object?> row) => PurchasePriceHistoryModel(id: row['id'] as int?, itemId: row['item_id'] as int?, price: row['price'] as double, recordedAt: row['recorded_at'] as String),
        arguments: [itemId]);
  }

  @override
  Future<List<PurchasePriceHistoryModel>> getPurchaseHistoryForItem(
      int itemId) async {
    return _queryAdapter.queryList(
        'SELECT * FROM purchase_price_history WHERE item_id = ?1 ORDER BY recorded_at ASC',
        mapper: (Map<String, Object?> row) => PurchasePriceHistoryModel(id: row['id'] as int?, itemId: row['item_id'] as int?, price: row['price'] as double, recordedAt: row['recorded_at'] as String),
        arguments: [itemId]);
  }

  @override
  Future<void> deletePurchaseHistoryByListId(int listId) async {
    await _queryAdapter.queryNoReturn(
        'DELETE FROM purchase_price_history WHERE item_id IN (SELECT id FROM purchase_list_items WHERE list_id = ?1)',
        arguments: [listId]);
  }

  @override
  Future<int> insertPriceHistory(PriceHistory record) {
    return _priceHistoryInsertionAdapter.insertAndReturnId(
        record, OnConflictStrategy.abort);
  }

  @override
  Future<int> insertPurchasePriceHistory(PurchasePriceHistoryModel record) {
    return _purchasePriceHistoryModelInsertionAdapter.insertAndReturnId(
        record, OnConflictStrategy.abort);
  }
}

// ignore_for_file: unused_element
final _dateTimeConverter = DateTimeConverter();
final _nullableDateTimeConverter = NullableDateTimeConverter();
