import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_planner_app/config/theme/app_theme.dart';
import 'package:grocery_planner_app/core/di/service_locator.dart';
import 'package:grocery_planner_app/core/event/app_event_bus.dart';
import 'package:grocery_planner_app/features/catalog/domain/usecases/add_catalog_item_usecase.dart';
import 'package:grocery_planner_app/features/catalog/domain/usecases/get_catalog_items_usecase.dart';
import 'package:grocery_planner_app/features/catalog/domain/usecases/remove_catalog_item_usecase.dart';
import 'package:grocery_planner_app/features/catalog/domain/usecases/update_catalog_item_usecase.dart';
import 'package:grocery_planner_app/features/catalog/presentation/blocs/catalog_bloc.dart';
import 'package:grocery_planner_app/features/catalog/presentation/pages/catalog_page.dart';
import 'package:grocery_planner_app/features/category/domain/usecases/add_category_usecase.dart';
import 'package:grocery_planner_app/features/category/domain/usecases/delete_category_usecase.dart';
import 'package:grocery_planner_app/features/category/domain/usecases/get_categories_usecase.dart';
import 'package:grocery_planner_app/features/category/domain/usecases/update_category_usecase.dart';
import 'package:grocery_planner_app/features/category/presentation/blocs/category_bloc.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/catalog_item.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/category.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/app_search_bar.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockGetCategoriesUsecase extends Mock implements GetCategoriesUsecase {}

class MockAddCategoryUsecase extends Mock implements AddCategoryUsecase {}

class MockDeleteCategoryUsecase extends Mock implements DeleteCategoryUsecase {}

class MockUpdateCategoryUsecase extends Mock implements UpdateCategoryUsecase {}

class MockGetCatalogItemsUsecase extends Mock
    implements GetCatalogItemsUsecase {}

class MockAddCatalogItemUsecase extends Mock implements AddCatalogItemUsecase {}

class MockUpdateCatalogItemUsecase extends Mock
    implements UpdateCatalogItemUsecase {}

class MockRemoveCatalogItemUsecase extends Mock
    implements RemoveCatalogItemUsecase {}

class MockAppEventBus extends Mock implements AppEventBus {}

class FakeAppEvent extends Fake implements AppEvent {}

void main() {
  setUpAll(() {
    registerFallbackValue(FakeAppEvent());
  });

  tearDown(() async {
    await sl.reset();
  });

  Future<({CatalogBloc catalogBloc, CategoryBloc categoryBloc})>
  pumpCatalogPage(
    WidgetTester tester, {
    List<CatalogItem>? overrideCatalogs,
    List<Category>? overrideCategories,
  }) async {
    final mockGetCategories = MockGetCategoriesUsecase();
    final mockAddCategory = MockAddCategoryUsecase();
    final mockDeleteCategory = MockDeleteCategoryUsecase();
    final mockUpdateCategory = MockUpdateCategoryUsecase();
    final mockGetCatalogs = MockGetCatalogItemsUsecase();
    final mockAddCatalog = MockAddCatalogItemUsecase();
    final mockUpdateCatalog = MockUpdateCatalogItemUsecase();
    final mockRemoveCatalog = MockRemoveCatalogItemUsecase();
    final mockEventBus = MockAppEventBus();
    final controller = StreamController<AppEvent>.broadcast();
    addTearDown(controller.close);
    when(() => mockEventBus.stream).thenAnswer((_) => controller.stream);
    when(() => mockEventBus.fire(any())).thenReturn(null);

    const fruits = Category(id: 1, name: 'Fruits', description: 'Fresh fruit');
    const veg = Category(id: 2, name: 'Vegetables', description: 'Leafy');
    const dairy = Category(id: 3, name: 'Dairy', description: 'Milk & eggs');
    const oils = Category(id: 4, name: 'Lentils & Oil', description: 'Pantry');
    const meat = Category(id: 5, name: 'Meat & Fish', description: 'Protein');

    const apples = CatalogItem(
      id: 10,
      name: 'Apples',
      defaultUnit: 'kg',
      category: fruits,
      imageUri: 'emoji:🍎',
    );
    const bananas = CatalogItem(
      id: 11,
      name: 'Bananas',
      defaultUnit: 'dozen',
      category: fruits,
      imageUri: 'emoji:🍌',
    );
    const spinach = CatalogItem(
      id: 12,
      name: 'Spinach',
      defaultUnit: 'bunch',
      category: veg,
      imageUri: 'emoji:🥬',
    );
    const milk = CatalogItem(
      id: 13,
      name: 'Liquid Milk',
      defaultUnit: 'L',
      category: dairy,
      imageUri: 'emoji:🥛',
    );
    const broiler = CatalogItem(
      id: 14,
      name: 'Broiler Chicken',
      defaultUnit: 'kg',
      category: meat,
      imageUri: 'emoji:🍗',
    );
    const masoorDal = CatalogItem(
      id: 15,
      name: 'Masoor Dal',
      defaultUnit: 'kg',
      category: oils,
      imageUri: 'emoji:🫘',
    );
    const mustardOil = CatalogItem(
      id: 16,
      name: 'Mustard Oil',
      defaultUnit: 'L',
      category: oils,
      imageUri: 'emoji:🫗',
    );
    const soybeanOil = CatalogItem(
      id: 17,
      name: 'Soybean Oil',
      defaultUnit: 'L',
      category: oils,
      imageUri: 'emoji:🫗',
    );

    when(() => mockGetCategories()).thenAnswer(
      (_) async =>
          Right(overrideCategories ?? [fruits, veg, dairy, oils, meat]),
    );
    when(() => mockGetCatalogs()).thenAnswer(
      (_) async => Right(
        overrideCatalogs ??
            [
              apples,
              bananas,
              spinach,
              milk,
              broiler,
              masoorDal,
              mustardOil,
              soybeanOil,
            ],
      ),
    );

    final categoryBloc = CategoryBloc(
      getCategoriesUsecase: mockGetCategories,
      addCategoryUsecase: mockAddCategory,
      deleteCategoryUsecase: mockDeleteCategory,
      updateCategoryUsecase: mockUpdateCategory,
      eventBus: mockEventBus,
    );
    final catalogBloc = CatalogBloc(
      getCatalogItemsUsecase: mockGetCatalogs,
      addCatalogItemUsecase: mockAddCatalog,
      updateCatalogItemUsecase: mockUpdateCatalog,
      removeCatalogItemUsecase: mockRemoveCatalog,
      eventBus: mockEventBus,
    );
    addTearDown(() async {
      await categoryBloc.close();
      await catalogBloc.close();
    });

    categoryBloc.add(LoadCategoriesEvent());
    catalogBloc.add(LoadCatalogsEvent());

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: MultiBlocProvider(
          providers: [
            BlocProvider<CatalogBloc>.value(value: catalogBloc),
            BlocProvider<CategoryBloc>.value(value: categoryBloc),
          ],
          child: const CatalogPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    return (catalogBloc: catalogBloc, categoryBloc: categoryBloc);
  }

  testWidgets(
    'syncs default TabBar and TabBarView swipe with FAB label and keeps shared top AppSearchBar',
    (tester) async {
      await pumpCatalogPage(tester);

      expect(find.byType(TabBar), findsOneWidget);
      expect(find.byType(TabBarView), findsOneWidget);
      expect(find.byType(AppSearchBar), findsOneWidget);
      expect(find.text('Add Item'), findsOneWidget);

      // Tap Categories tab -> switches TabBarView and updates FAB
      await tester.tap(find.text('Categories'));
      await tester.pumpAndSettle();
      expect(find.text('Add Category'), findsOneWidget);
      expect(find.byType(AppSearchBar), findsOneWidget);

      // Swipe back right to Items tab -> updates TabBar and FAB
      await tester.fling(find.byType(TabBarView), const Offset(500, 0), 1000);
      await tester.pumpAndSettle();
      expect(find.text('Add Item'), findsOneWidget);
    },
  );

  testWidgets(
    'smart search keeps selected chip intact, highlights top suggested category beside All, and surfaces matches on Categories tab',
    (tester) async {
      final blocs = await pumpCatalogPage(tester);

      // Enter "apple" -> keeps "All" selected (no auto-selection), highlights Fruits beside All
      await tester.enterText(find.byType(TextField), 'apple');
      await tester.pumpAndSettle();

      final afterApple = blocs.catalogBloc.state as CatalogLoaded;
      expect(afterApple.selectedCategoryId, isNull);
      expect(find.text('Items (1)'), findsOneWidget);
      expect(find.text('Categories (1)'), findsOneWidget);
      expect(find.text('Apples'), findsOneWidget);

      final chips = tester
          .widgetList<FilterChip>(find.byType(FilterChip))
          .toList();
      expect((chips[0].label as Text).data, 'All');
      expect(chips[0].selected, isTrue);
      expect((chips[1].label as Text).data, 'Fruits');
      expect(chips[1].selected, isFalse);
      expect(chips[1].side?.width, 1.75);

      // Switch to Categories tab -> Fruits is shown with "1 match" badge
      await tester.tap(find.text('Categories (1)'));
      await tester.pumpAndSettle();
      expect(find.text('Fruits'), findsWidgets);
      expect(find.text('1 match'), findsOneWidget);
      expect(find.text('Vegetables'), findsNothing);

      // Category-only query ("fruits") falls back to showing Fruits items
      await tester.tap(find.text('Items (1)'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'fruits');
      await tester.pumpAndSettle();
      expect(find.text('Items (2)'), findsOneWidget);
      expect(find.text('Apples'), findsOneWidget);
      expect(find.text('Bananas'), findsOneWidget);

      // Clear search resets cleanly
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();
      final afterClear = blocs.catalogBloc.state as CatalogLoaded;
      expect(afterClear.searchQuery, isEmpty);
      expect(afterClear.selectedCategoryId, isNull);
    },
  );

  testWidgets(
    'searching "oil" excludes mid-word Broiler Chicken and unrelated Masoor Dal, and deduplicates items',
    (tester) async {
      const oils = Category(
        id: 4,
        name: 'Lentils & Oil',
        description: 'Pantry',
      );
      const meat = Category(id: 5, name: 'Meat & Fish', description: 'Protein');

      const broiler = CatalogItem(
        id: 14,
        name: 'Broiler Chicken',
        defaultUnit: 'kg',
        category: meat,
      );
      const masoorDal = CatalogItem(
        id: 15,
        name: 'Masoor Dal',
        defaultUnit: 'kg',
        category: oils,
      );
      const mustardOil = CatalogItem(
        id: 16,
        name: 'Mustard Oil',
        defaultUnit: 'L',
        category: oils,
      );
      const duplicateMustardOil = CatalogItem(
        id: 16,
        name: 'Mustard Oil',
        defaultUnit: 'L',
        category: oils,
      );
      const soybeanOil = CatalogItem(
        id: 17,
        name: 'Soybean Oil',
        defaultUnit: 'L',
        category: oils,
      );

      await pumpCatalogPage(
        tester,
        overrideCategories: const [oils, meat],
        overrideCatalogs: const [
          broiler,
          masoorDal,
          mustardOil,
          duplicateMustardOil,
          soybeanOil,
        ],
      );

      await tester.enterText(find.byType(TextField), 'oil');
      await tester.pumpAndSettle();

      expect(find.text('Items (2)'), findsOneWidget);
      expect(find.text('Categories (1)'), findsOneWidget);
      expect(find.text('Mustard Oil'), findsOneWidget);
      expect(find.text('Soybean Oil'), findsOneWidget);
      expect(find.text('Broiler Chicken'), findsNothing);
      expect(find.text('Masoor Dal'), findsNothing);
    },
  );

  testWidgets(
    'CatalogPage uses NestedScrollView with floating/snap SliverAppBar and persists Categories Grid/List toggle',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      sl.registerSingleton<SharedPreferences>(prefs);

      await pumpCatalogPage(tester);

      // SafeArea + NestedScrollView + SliverAppBar (floating, snap, primary: false)
      final safeArea = tester.widget<SafeArea>(
        find
            .ancestor(
              of: find.byType(NestedScrollView),
              matching: find.byType(SafeArea),
            )
            .first,
      );
      expect(safeArea.top, isTrue);
      expect(safeArea.bottom, isFalse);

      expect(find.byType(NestedScrollView), findsOneWidget);
      final sliverAppBar = tester.widget<SliverAppBar>(
        find.byType(SliverAppBar),
      );
      expect(sliverAppBar.floating, isTrue);
      expect(sliverAppBar.snap, isTrue);
      expect(sliverAppBar.pinned, isFalse);
      expect(sliverAppBar.primary, isFalse);

      // Toggle is hidden on Items tab
      expect(find.byKey(const ValueKey('category_view_toggle')), findsNothing);

      // Switch to Categories tab -> toggle appears, defaulting to Grid
      await tester.tap(find.text('Categories'));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('category_view_toggle')),
        findsOneWidget,
      );
      expect(find.byType(SliverGrid), findsOneWidget);

      // Tap toggle -> switches to List and persists in SharedPreferences
      await tester.tap(find.byKey(const ValueKey('category_view_toggle')));
      await tester.pumpAndSettle();
      expect(find.byType(SliverGrid), findsNothing);
      expect(prefs.getString('category_view_mode'), 'list');

      // Switch back to Items tab -> toggle hides again
      await tester.tap(find.text('Items'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('category_view_toggle')), findsNothing);
    },
  );
}
