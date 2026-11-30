import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:grocery_planner_app/core/api/api_client.dart';
import 'package:grocery_planner_app/core/db/app_database.dart';
import 'package:grocery_planner_app/core/event/app_event_bus.dart';
import 'package:grocery_planner_app/core/network/network_info.dart';
import 'package:grocery_planner_app/core/services/calendar_export_service.dart';
import 'package:grocery_planner_app/core/services/catalog_seed_service.dart';
import 'package:grocery_planner_app/core/services/notification_service.dart';
import 'package:grocery_planner_app/core/services/user_settings_service.dart';
import 'package:grocery_planner_app/features/catalog/data/datasources/catalog_data_source.dart';
import 'package:grocery_planner_app/features/catalog/data/repositories/catalog_repository_impl.dart';
import 'package:grocery_planner_app/features/catalog/domain/repositories/catalog_repository.dart';
import 'package:grocery_planner_app/features/catalog/domain/usecases/add_catalog_item_usecase.dart';
import 'package:grocery_planner_app/features/catalog/domain/usecases/get_catalog_items_usecase.dart';
import 'package:grocery_planner_app/features/catalog/domain/usecases/remove_catalog_item_usecase.dart';
import 'package:grocery_planner_app/features/catalog/domain/usecases/update_catalog_item_usecase.dart';
import 'package:grocery_planner_app/features/catalog/presentation/blocs/catalog_bloc.dart';
import 'package:grocery_planner_app/features/category/data/datasources/category_data_source.dart';
import 'package:grocery_planner_app/features/category/data/repositories/category_repository_impl.dart';
import 'package:grocery_planner_app/features/category/domain/repositories/category_repository.dart';
import 'package:grocery_planner_app/features/category/domain/usecases/add_category_usecase.dart';
import 'package:grocery_planner_app/features/category/domain/usecases/delete_category_usecase.dart';
import 'package:grocery_planner_app/features/category/domain/usecases/get_categories_usecase.dart';
import 'package:grocery_planner_app/features/category/domain/usecases/update_category_usecase.dart';
import 'package:grocery_planner_app/features/category/presentation/blocs/category_bloc.dart';
import 'package:grocery_planner_app/features/purchase_list/data/datasources/purchase_data_source.dart';
import 'package:grocery_planner_app/features/purchase_list/data/repositories/purchase_repository_impl.dart';
import 'package:grocery_planner_app/features/purchase_list/domain/repositories/purchase_repository.dart';
import 'package:grocery_planner_app/features/purchase_list/domain/usecases/add_purchase_item_usecase.dart';
import 'package:grocery_planner_app/features/purchase_list/domain/usecases/add_purchase_list_usecase.dart';
import 'package:grocery_planner_app/features/purchase_list/domain/usecases/get_purchase_list_usecase.dart';
import 'package:grocery_planner_app/features/purchase_list/domain/usecases/mark_item_as_purchased_usecase.dart';
import 'package:grocery_planner_app/features/purchase_list/domain/usecases/remove_purchase_item_usecase.dart';
import 'package:grocery_planner_app/features/purchase_list/domain/usecases/remove_purchase_list_usecase.dart';
import 'package:grocery_planner_app/features/purchase_list/domain/usecases/update_purchase_item_usecase.dart';
import 'package:grocery_planner_app/features/purchase_list/domain/usecases/update_purchase_list_usecase.dart';
import 'package:grocery_planner_app/features/purchase_list/presentation/blocs/purchase_list/purchase_list_bloc.dart';
import 'package:grocery_planner_app/features/purchase_list/presentation/blocs/purchase_list_editor/purchase_list_editor_bloc.dart';
import 'package:grocery_planner_app/features/reports/data/datasources/reports_data_source.dart';
import 'package:grocery_planner_app/features/reports/data/repositories/reports_repository_impl.dart';
import 'package:grocery_planner_app/features/reports/domain/repositories/reports_repository.dart';
import 'package:grocery_planner_app/features/reports/domain/usecases/get_price_trend_usecase.dart';
import 'package:grocery_planner_app/features/reports/domain/usecases/get_spending_report_usecase.dart';
import 'package:grocery_planner_app/features/reports/presentation/blocs/reports_bloc.dart';
import 'package:grocery_planner_app/features/schedule/data/datasources/schedule_data_source.dart';
import 'package:grocery_planner_app/features/schedule/data/repositories/schedule_repository_impl.dart';
import 'package:grocery_planner_app/features/schedule/domain/repositories/schedule_repository.dart';
import 'package:grocery_planner_app/features/schedule/domain/usecases/get_schedules_usecase.dart';
import 'package:grocery_planner_app/features/schedule/domain/usecases/manage_schedule_usecase.dart';
import 'package:grocery_planner_app/features/schedule/presentation/blocs/schedule_bloc.dart';
import 'package:grocery_planner_app/features/settings/data/datasources/local/settings_local_data_source.dart';
import 'package:grocery_planner_app/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:grocery_planner_app/features/settings/domain/repositories/settings_repository.dart';
import 'package:grocery_planner_app/features/settings/domain/usecases/get_user_settings_usecase.dart';
import 'package:grocery_planner_app/features/settings/domain/usecases/update_default_currency_usecase.dart';
import 'package:grocery_planner_app/features/settings/domain/usecases/update_user_settings_usecase.dart';
import 'package:grocery_planner_app/features/settings/presentation/blocs/settings_bloc.dart';

final sl = GetIt.instance;

/// Registers all dependencies for the app
Future<void> initServiceLocator(AppDatabase database) async {
  // Core
  sl.registerLazySingleton<NetworkInfo>(() => NetworkInfoImpl(sl()));
  sl.registerLazySingleton(() => AppEventBus());

  // API client with Dio
  final dio = Dio();
  // You can add interceptors here
  // dio.interceptors.add(LogInterceptor(responseBody: true));

  sl.registerLazySingleton<Dio>(() => dio);
  sl.registerLazySingleton<ApiClient>(
      () => ApiClient(dio: sl(), baseUrl: 'https://yourapi.com/api'));

  // External
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => sharedPreferences);
  sl.registerLazySingleton(() => Connectivity());

  // Data sources
  sl.registerLazySingleton<PurchaseDataSource>(
    () => PurchaseLocalDataSourceImpl(
      purchaseDao: database.purchaseDao,
      scheduleDao: database.scheduleDao,
      catalogItemDao: database.catalogItemDao,
      categoryDao: database.categoryDao,
      priceHistoryDao: database.priceHistoryDao,
    ),
  );
  sl.registerLazySingleton<CatalogDataSource>(
    () => CatalogLocalDataSourceImpl(
        catalogItemDao: database.catalogItemDao,
        categoryDao: database.categoryDao),
  );
  sl.registerLazySingleton<CategoryDataSource>(
    () => CategoryLocalDataSourceImpl(categoryItemDao: database.categoryDao),
  );
  sl.registerLazySingleton<SettingsLocalDataSource>(
    () => SettingsLocalDataSourceImpl(sharedPreferences: sl()),
  );
  sl.registerLazySingleton<ScheduleDataSource>(
    () => ScheduleLocalDataSourceImpl(
      scheduleDao: database.scheduleDao,
      purchaseDao: database.purchaseDao,
    ),
  );
  sl.registerLazySingleton<ReportsDataSource>(
    () => ReportsLocalDataSourceImpl(
      purchaseDao: database.purchaseDao,
      catalogItemDao: database.catalogItemDao,
      categoryDao: database.categoryDao,
      priceHistoryDao: database.priceHistoryDao,
    ),
  );

  // Repositories
  sl.registerLazySingleton<PurchaseRepository>(
    () => PurchaseRepositoryImpl(
      dataSource: sl(),
      notificationService: sl(),
    ),
  );
  sl.registerLazySingleton<CatalogRepository>(
    () => CatalogRepositoryImpl(dataSource: sl()),
  );
  sl.registerLazySingleton<CategoryRepository>(
    () => CategoryRepositoryImpl(dataSource: sl()),
  );
  sl.registerLazySingleton<SettingsRepository>(
    () => SettingsRepositoryImpl(localDataSource: sl()),
  );
  sl.registerLazySingleton<ScheduleRepository>(
    () => ScheduleRepositoryImpl(
      dataSource: sl(),
      notificationService: sl(),
    ),
  );
  sl.registerLazySingleton<ReportsRepository>(
    () => ReportsRepositoryImpl(dataSource: sl()),
  );

  // Use cases
  sl.registerLazySingleton(() => GetPurchaseListUsecase(sl()));
  sl.registerLazySingleton(() => AddPurchaseListUsecase(sl()));
  sl.registerLazySingleton(() => UpdatePurchaseListUsecase(sl()));
  sl.registerLazySingleton(() => RemovePurchaseListUsecase(sl()));

  sl.registerLazySingleton(() => AddPurchaseItemUsecase(sl()));
  sl.registerLazySingleton(() => UpdatePurchaseItemUsecase(sl()));
  sl.registerLazySingleton(() => MarkItemAsPurchasedUsecase(sl()));
  sl.registerLazySingleton(() => RemovePurchaseItemUsecase(sl()));

  sl.registerLazySingleton(() => GetCatalogItemsUsecase(sl()));
  sl.registerLazySingleton(() => AddCatalogItemUsecase(sl()));
  sl.registerLazySingleton(() => UpdateCatalogItemUsecase(sl()));
  sl.registerLazySingleton(() => RemoveCatalogItemUsecase(sl()));

  sl.registerLazySingleton(() => GetCategoriesUsecase(sl()));
  sl.registerLazySingleton(() => AddCategoryUsecase(sl()));
  sl.registerLazySingleton(() => DeleteCategoryUsecase(sl()));
  sl.registerLazySingleton(() => UpdateCategoryUsecase(sl()));

  sl.registerLazySingleton(() => GetUserSettingsUsecase(repository: sl()));
  sl.registerLazySingleton(() => UpdateUserSettingsUsecase(repository: sl()));
  sl.registerLazySingleton(
      () => UpdateDefaultCurrencyUsecase(repository: sl()));

  sl.registerLazySingleton(() => GetSchedulesUsecase(sl()));
  sl.registerLazySingleton(() => ManageScheduleUsecase(sl()));

  sl.registerLazySingleton(() => GetSpendingReportUsecase(sl()));
  sl.registerLazySingleton(() => GetPriceTrendUsecase(sl()));

  // Services (for easy access across the app)
  sl.registerLazySingleton(() => UserSettingsService(
        getUserSettingsUsecase: sl(),
        updateDefaultCurrencyUsecase: sl(),
      ));
  sl.registerLazySingleton(() => CatalogSeedService(
        categoryDao: database.categoryDao,
        catalogItemDao: database.catalogItemDao,
        prefs: sl(),
      ));
  sl.registerLazySingleton<NotificationService>(
    () => LocalNotificationService(userSettingsService: sl()),
  );
  sl.registerLazySingleton<CalendarExportService>(
    () => DeviceCalendarExportService(),
  );

  // Blocs/Cubits
  sl.registerFactory(() => PurchaseListBloc(
        getAllPurchaseListUseCase: sl(),
        addPurchaseListUsecase: sl(),
        removePurchaseListUsecase: sl(),
        updatePurchaseListUsecase: sl(),
        eventBus: sl(),
      ));

  sl.registerFactory(() => PurchaseListEditorBloc(
        getPurchaseListUsecase: sl(),
        getCategoriesUsecase: sl(),
        getCatalogItemsUsecase: sl(),
        addPurchaseItemUsecase: sl(),
        updatePurchaseItemUsecase: sl(),
        updatePurchaseListUsecase: sl(),
        removePurchaseItemUsecase: sl(),
        eventBus: sl(),
      ));

  sl.registerFactory(() => CategoryBloc(
        getCategoriesUsecase: sl(),
        addCategoryUsecase: sl(),
        deleteCategoryUsecase: sl(),
        updateCategoryUsecase: sl(),
        eventBus: sl(),
      ));

  sl.registerFactory(() => CatalogBloc(
        getCatalogItemsUsecase: sl(),
        addCatalogItemUsecase: sl(),
        updateCatalogItemUsecase: sl(),
        removeCatalogItemUsecase: sl(),
        eventBus: sl(),
      ));

  sl.registerFactory(() => SettingsBloc(
        getUserSettingsUsecase: sl(),
        updateUserSettingsUsecase: sl(),
        updateDefaultCurrencyUsecase: sl(),
        settingsRepository: sl(),
        userSettingsService: sl(),
        notificationService: sl(),
        scheduleRepository: sl(),
      ));

  sl.registerFactory(() => ScheduleBloc(
        getSchedulesUsecase: sl(),
        manageScheduleUsecase: sl(),
        getPurchaseListUsecase: sl(),
        calendarExportService: sl(),
        eventBus: sl(),
      ));

  sl.registerFactory(() => ReportsBloc(
        getSpendingReportUsecase: sl(),
        getPriceTrendUsecase: sl(),
        eventBus: sl(),
      ));
}
