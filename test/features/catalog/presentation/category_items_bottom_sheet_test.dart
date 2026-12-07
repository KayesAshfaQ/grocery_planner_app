import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_planner_app/config/theme/app_theme.dart';
import 'package:grocery_planner_app/core/di/service_locator.dart';
import 'package:grocery_planner_app/core/error/exceptions.dart';
import 'package:grocery_planner_app/core/event/app_event_bus.dart';
import 'package:grocery_planner_app/features/catalog/domain/usecases/add_catalog_item_usecase.dart';
import 'package:grocery_planner_app/features/catalog/domain/usecases/get_catalog_items_usecase.dart';
import 'package:grocery_planner_app/features/catalog/domain/usecases/remove_catalog_item_usecase.dart';
import 'package:grocery_planner_app/features/catalog/domain/usecases/update_catalog_item_usecase.dart';
import 'package:grocery_planner_app/features/catalog/presentation/blocs/catalog_bloc.dart';
import 'package:grocery_planner_app/features/catalog/presentation/pages/catalog_page.dart';
import 'package:grocery_planner_app/features/catalog/presentation/widgets/catalog_item_form_bottom_sheet.dart';
import 'package:grocery_planner_app/features/catalog/presentation/widgets/category_items_bottom_sheet.dart';
import 'package:grocery_planner_app/features/catalog/presentation/widgets/quick_add_to_list_bottom_sheet.dart';
import 'package:grocery_planner_app/features/category/domain/usecases/add_category_usecase.dart';
import 'package:grocery_planner_app/features/category/domain/usecases/delete_category_usecase.dart';
import 'package:grocery_planner_app/features/category/domain/usecases/get_categories_usecase.dart';
import 'package:grocery_planner_app/features/category/domain/usecases/update_category_usecase.dart';
import 'package:grocery_planner_app/features/category/presentation/blocs/category_bloc.dart';
import 'package:grocery_planner_app/features/purchase_list/domain/usecases/get_purchase_list_usecase.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/catalog_item.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/category.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/purchase_list.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/app_search_bar.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/category_picker_bottom_sheet.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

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

class MockGetPurchaseListUsecase extends Mock
    implements GetPurchaseListUsecase {}

class MockAppEventBus extends Mock implements AppEventBus {}

class FakeAppEvent extends Fake implements AppEvent {}

class FakeCatalogItem extends Fake implements CatalogItem {}

void main() {
  setUpAll(() {
    registerFallbackValue(FakeAppEvent());
    registerFallbackValue(FakeCatalogItem());
  });

  tearDown(() async {
    await sl.reset();
  });

  Future<({CatalogBloc catalogBloc, CategoryBloc categoryBloc})>
  pumpCatalogPage(WidgetTester tester) async {
    final mockGetCategories = MockGetCategoriesUsecase();
    final mockAddCategory = MockAddCategoryUsecase();
    final mockDeleteCategory = MockDeleteCategoryUsecase();
    final mockUpdateCategory = MockUpdateCategoryUsecase();
    final mockGetCatalogs = MockGetCatalogItemsUsecase();
    final mockAddCatalog = MockAddCatalogItemUsecase();
    final mockUpdateCatalog = MockUpdateCatalogItemUsecase();
    final mockRemoveCatalog = MockRemoveCatalogItemUsecase();
    final mockGetLists = MockGetPurchaseListUsecase();
    final mockEventBus = MockAppEventBus();
    final controller = StreamController<AppEvent>.broadcast();
    addTearDown(controller.close);
    when(() => mockEventBus.stream).thenAnswer((_) => controller.stream);
    when(() => mockEventBus.fire(any())).thenReturn(null);

    sl.registerSingleton<GetPurchaseListUsecase>(mockGetLists);
    when(() => mockGetLists()).thenAnswer(
      (_) async => const Right([PurchaseList(id: 1, name: 'Weekly')]),
    );

    const dairy = Category(id: 1, name: 'Dairy', description: 'Milk & cheese');
    const fruits = Category(id: 2, name: 'Fruits', description: 'Fresh fruit');
    const milk = CatalogItem(
      id: 10,
      name: 'Liquid Milk',
      defaultUnit: 'L',
      category: dairy,
      imageUri: 'emoji:🥛',
    );
    const yogurt = CatalogItem(
      id: 11,
      name: 'Greek Yogurt',
      defaultUnit: 'cup',
      category: dairy,
      imageUri: 'emoji:🥣',
    );
    const apples = CatalogItem(
      id: 12,
      name: 'Apples',
      defaultUnit: 'kg',
      category: fruits,
      imageUri: 'emoji:🍎',
    );

    when(() => mockGetCategories())
        .thenAnswer((_) async => const Right([dairy, fruits]));
    when(() => mockGetCatalogs())
        .thenAnswer((_) async => const Right([milk, yogurt, apples]));
    when(() => mockAddCatalog(any())).thenAnswer(
      (inv) async => Right(
        (inv.positionalArguments.first as CatalogItem).copyWith(id: 99),
      ),
    );
    when(() => mockRemoveCatalog(any()))
        .thenAnswer((_) async => const Right<AppException, void>(null));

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
    'tapping a category opens full-page CategoryItemsBottomSheet with local search, Quick Add, and Add Item pre-selected',
    (tester) async {
      await pumpCatalogPage(tester);

      // Switch to Categories tab and tap Dairy
      await tester.tap(find.text('Categories'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Dairy').last);
      await tester.pumpAndSettle();

      // Full-page modal Scaffold + AppBar with left close button + Add Item FAB
      expect(find.byType(CategoryItemsBottomSheet), findsOneWidget);
      expect(
        find.byKey(const ValueKey('category_items_close_button')),
        findsOneWidget,
      );
      expect(find.text('Liquid Milk'), findsOneWidget);
      expect(find.text('Greek Yogurt'), findsOneWidget);
      expect(find.text('Apples'), findsNothing);

      // Search inside full-page modal
      await tester.enterText(
        find.descendant(
          of: find.byType(CategoryItemsBottomSheet),
          matching: find.byType(TextField),
        ),
        'milk',
      );
      await tester.pumpAndSettle();

      expect(find.text('Liquid Milk'), findsOneWidget);
      expect(find.text('Greek Yogurt'), findsNothing);

      // Clear search inside full-page modal
      await tester.tap(
        find.descendant(
          of: find.descendant(
            of: find.byType(CategoryItemsBottomSheet),
            matching: find.byType(AppSearchBar),
          ),
          matching: find.byIcon(Icons.close_rounded),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Greek Yogurt'), findsOneWidget);

      // Tap Add Item Extended FAB -> pre-selects Dairy in CatalogItemFormBottomSheet
      await tester.tap(
        find.descendant(
          of: find.byType(CategoryItemsBottomSheet),
          matching: find.byType(FloatingActionButton),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(CatalogItemFormBottomSheet), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(CategoryPickerField),
          matching: find.text('Dairy'),
        ),
        findsOneWidget,
      );

      // Dismiss form, tap Quick Add on Liquid Milk, then close page with left close button
      await tester.tap(find.text('CANCEL'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Liquid Milk'));
      await tester.pumpAndSettle();
      expect(find.byType(QuickAddToListBottomSheet), findsOneWidget);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const ValueKey('category_items_close_button')),
      );
      await tester.pumpAndSettle();
      expect(find.byType(CategoryItemsBottomSheet), findsNothing);
    },
  );

  testWidgets(
    'smart search pre-fills CategoryItemsBottomSheet only when items in category match query',
    (tester) async {
      await pumpCatalogPage(tester);

      // Search "milk" -> matches Liquid Milk inside Dairy -> sheet pre-fills "milk"
      await tester.enterText(find.byType(TextField).first, 'milk');
      await tester.pumpAndSettle();

      await tester.tap(find.text('Categories (1)'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Dairy').last);
      await tester.pumpAndSettle();

      expect(find.byType(CategoryItemsBottomSheet), findsOneWidget);
      expect(find.text('Liquid Milk'), findsOneWidget);
      expect(find.text('Greek Yogurt'), findsNothing);

      // Close page using left close button, search "dairy" (category name only) -> page opens unfiltered showing all Dairy items
      await tester.tap(
        find.byKey(const ValueKey('category_items_close_button')),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).first, 'dairy');
      await tester.pumpAndSettle();

      await tester.tap(find.text('Dairy').last);
      await tester.pumpAndSettle();

      expect(find.text('Liquid Milk'), findsOneWidget);
      expect(find.text('Greek Yogurt'), findsOneWidget);
    },
  );
}
