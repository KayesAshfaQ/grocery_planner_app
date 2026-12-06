import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_planner_app/config/theme/app_spacing.dart';
import 'package:grocery_planner_app/config/theme/app_theme.dart';
import 'package:grocery_planner_app/core/event/app_event_bus.dart';
import 'package:grocery_planner_app/features/catalog/domain/usecases/add_catalog_item_usecase.dart';
import 'package:grocery_planner_app/features/catalog/domain/usecases/get_catalog_items_usecase.dart';
import 'package:grocery_planner_app/features/catalog/domain/usecases/remove_catalog_item_usecase.dart';
import 'package:grocery_planner_app/features/catalog/domain/usecases/update_catalog_item_usecase.dart';
import 'package:grocery_planner_app/features/catalog/presentation/blocs/catalog_bloc.dart';
import 'package:grocery_planner_app/features/catalog/presentation/widgets/catalog_item_form_bottom_sheet.dart';
import 'package:grocery_planner_app/features/category/domain/usecases/add_category_usecase.dart';
import 'package:grocery_planner_app/features/category/domain/usecases/delete_category_usecase.dart';
import 'package:grocery_planner_app/features/category/domain/usecases/get_categories_usecase.dart';
import 'package:grocery_planner_app/features/category/domain/usecases/update_category_usecase.dart';
import 'package:grocery_planner_app/features/category/presentation/blocs/category_bloc.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/catalog_item.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/category.dart';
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

class MockAppEventBus extends Mock implements AppEventBus {}

class FakeCatalogItem extends Fake implements CatalogItem {}

class FakeAppEvent extends Fake implements AppEvent {}

void main() {
  setUpAll(() {
    registerFallbackValue(FakeCatalogItem());
    registerFallbackValue(FakeAppEvent());
  });

  testWidgets(
    'CatalogItemFormBottomSheet uses allCategories even when searchQuery filters categories and trims name validation',
    (tester) async {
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

      const veg = Category(id: 1, name: 'Vegetables');
      const dairy = Category(id: 2, name: 'Dairy');

      when(() => mockGetCategories())
          .thenAnswer((_) async => const Right([veg, dairy]));
      when(() => mockGetCatalogs()).thenAnswer((_) async => const Right([]));
      when(() => mockAddCatalog(any())).thenAnswer(
        (inv) async => Right(inv.positionalArguments.first as CatalogItem),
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
      await tester.pump();
      // Filter categories to something non-matching so state.categories is empty
      categoryBloc.add(SearchCategoriesEvent('zzzz-no-match'));
      await tester.pump();
      expect((categoryBloc.state as CategoryLoaded).categories, isEmpty);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: MultiBlocProvider(
            providers: [
              BlocProvider<CategoryBloc>.value(value: categoryBloc),
              BlocProvider<CatalogBloc>.value(value: catalogBloc),
            ],
            child: Scaffold(
              body: Builder(
                builder: (context) => ElevatedButton(
                  onPressed: () => CatalogItemFormBottomSheet.showAdd(context),
                  child: const Text('Open Form'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Form'));
      await tester.pumpAndSettle();

      // Whitespace-only name must fail validation
      await tester.enterText(find.widgetWithText(TextFormField, 'Name'), '   ');
      await tester.tap(find.text('SAVE'));
      await tester.pumpAndSettle();
      expect(find.text('Please enter an item name'), findsOneWidget);

      // Typing a product name auto-suggests a visual emoji preview
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Name'),
        'Banana',
      );
      await tester.pumpAndSettle();
      expect(find.text('🍌'), findsOneWidget);

      // Verify compact spacing between Category label and selector box
      final categoryLabelRect = tester.getRect(find.text('Category'));
      final selectorFinder = find.descendant(
        of: find.byType(CategoryPickerField),
        matching: find.byType(Material),
      );
      final selectorRect = tester.getRect(selectorFinder.first);
      expect(
        selectorRect.top - categoryLabelRect.bottom,
        lessThanOrEqualTo(AppSpacing.md),
      );

      // CategoryPickerField exposes allCategories via modern CategoryPickerBottomSheet
      await tester.tap(find.byType(CategoryPickerField));
      await tester.pumpAndSettle();
      expect(find.text('Choose Category'), findsOneWidget);
      expect(find.text('Vegetables'), findsWidgets);
      expect(find.text('Dairy'), findsWidgets);

      // Search & select Dairy
      await tester.enterText(find.byType(TextField).last, 'dairy');
      await tester.pumpAndSettle();
      expect(find.text('Dairy'), findsOneWidget);
      await tester.tap(find.text('Dairy'));
      await tester.pumpAndSettle();

      // Selected category now displays inside CategoryPickerField
      expect(
        find.descendant(
          of: find.byType(CategoryPickerField),
          matching: find.text('Dairy'),
        ),
        findsOneWidget,
      );
    },
  );
}
