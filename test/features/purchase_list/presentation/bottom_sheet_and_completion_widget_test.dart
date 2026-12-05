import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_planner_app/config/theme/app_theme.dart';
import 'package:grocery_planner_app/core/di/service_locator.dart';
import 'package:grocery_planner_app/core/error/exceptions.dart';
import 'package:grocery_planner_app/core/event/app_event_bus.dart';
import 'package:grocery_planner_app/core/services/user_settings_service.dart';
import 'package:grocery_planner_app/features/catalog/domain/usecases/get_catalog_items_usecase.dart';
import 'package:grocery_planner_app/features/category/domain/usecases/get_categories_usecase.dart';
import 'package:grocery_planner_app/features/purchase_list/domain/usecases/add_purchase_item_usecase.dart';
import 'package:grocery_planner_app/features/purchase_list/domain/usecases/add_purchase_list_usecase.dart';
import 'package:grocery_planner_app/features/purchase_list/domain/usecases/get_purchase_list_usecase.dart';
import 'package:grocery_planner_app/features/purchase_list/domain/usecases/remove_purchase_item_usecase.dart';
import 'package:grocery_planner_app/features/purchase_list/domain/usecases/remove_purchase_list_usecase.dart';
import 'package:grocery_planner_app/features/purchase_list/domain/usecases/update_purchase_item_usecase.dart';
import 'package:grocery_planner_app/features/purchase_list/domain/usecases/update_purchase_list_usecase.dart';
import 'package:grocery_planner_app/features/purchase_list/presentation/blocs/purchase_list/purchase_list_bloc.dart';
import 'package:grocery_planner_app/features/purchase_list/presentation/blocs/purchase_list_editor/purchase_list_editor_bloc.dart';
import 'package:grocery_planner_app/features/purchase_list/presentation/pages/purchase_list_editor_page.dart';
import 'package:grocery_planner_app/features/purchase_list/presentation/pages/purchase_list_page.dart';
import 'package:grocery_planner_app/features/purchase_list/presentation/utils/price_input_utils.dart';
import 'package:grocery_planner_app/features/purchase_list/presentation/utils/quantity_step_utils.dart';
import 'package:grocery_planner_app/features/purchase_list/presentation/widgets/add_item_bottom_sheet.dart';
import 'package:grocery_planner_app/features/purchase_list/presentation/widgets/purchase_list_card.dart';
import 'package:grocery_planner_app/features/purchase_list/presentation/widgets/purchase_list_form_bottom_sheet.dart';
import 'package:grocery_planner_app/features/purchase_list/presentation/widgets/quantity_update_bottom_sheet.dart';
import 'package:grocery_planner_app/features/settings/domain/entities/user_settings.dart';
import 'package:grocery_planner_app/features/settings/domain/usecases/get_user_settings_usecase.dart';
import 'package:grocery_planner_app/features/settings/domain/usecases/update_default_currency_usecase.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/catalog_item.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/category.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/purchase_item.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/purchase_list.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/app_progress_bar.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/bottom_sheets/app_bottom_sheet.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/context_menu.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/unit_selector_chips.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:mocktail/mocktail.dart';

class MockGetPurchaseListUsecase extends Mock
    implements GetPurchaseListUsecase {}

class MockAddPurchaseListUsecase extends Mock
    implements AddPurchaseListUsecase {}

class MockRemovePurchaseListUsecase extends Mock
    implements RemovePurchaseListUsecase {}

class MockUpdatePurchaseListUsecase extends Mock
    implements UpdatePurchaseListUsecase {}

class MockGetCategoriesUsecase extends Mock implements GetCategoriesUsecase {}

class MockGetCatalogItemsUsecase extends Mock
    implements GetCatalogItemsUsecase {}

class MockAddPurchaseItemUsecase extends Mock
    implements AddPurchaseItemUsecase {}

class MockUpdatePurchaseItemUsecase extends Mock
    implements UpdatePurchaseItemUsecase {}

class MockRemovePurchaseItemUsecase extends Mock
    implements RemovePurchaseItemUsecase {}

class MockGetUserSettingsUsecase extends Mock
    implements GetUserSettingsUsecase {}

class MockUpdateDefaultCurrencyUsecase extends Mock
    implements UpdateDefaultCurrencyUsecase {}

class MockAppEventBus extends Mock implements AppEventBus {}

class FakePurchaseList extends Fake implements PurchaseList {}

class FakePurchaseItem extends Fake implements PurchaseItem {}

class FakeAppEvent extends Fake implements AppEvent {}

void main() {
  setUpAll(() {
    registerFallbackValue(FakePurchaseList());
    registerFallbackValue(FakePurchaseItem());
    registerFallbackValue(FakeAppEvent());
  });

  tearDown(() async {
    await sl.reset();
  });

  group('Bottom sheet drag handles & viewport clipping', () {
    testWidgets(
      'AppBottomSheet.show uses single M3 drag handle without manual duplicate handle',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: Builder(
                builder: (context) => ElevatedButton(
                  onPressed: () {
                    AppBottomSheet.show(
                      context: context,
                      child: const AppBottomSheet(
                        title: 'Test Sheet',
                        content: Text('Body'),
                      ),
                    );
                  },
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();

        final bottomSheet = tester.widget<BottomSheet>(
          find.byType(BottomSheet),
        );
        expect(bottomSheet.showDragHandle, isTrue);

        // Ensure the old manual 40x4 drag handle Container is gone.
        final manualHandleFinder = find.descendant(
          of: find.byType(AppBottomSheet),
          matching: find.byWidgetPredicate(
            (w) =>
                w is Container &&
                w.constraints?.maxWidth == 40 &&
                w.constraints?.maxHeight == 4,
          ),
        );
        expect(manualHandleFinder, findsNothing);

        final innerSafeArea = tester.widget<SafeArea>(
          find.descendant(
            of: find.byType(AppBottomSheet),
            matching: find.byType(SafeArea),
          ),
        );
        expect(innerSafeArea.top, isFalse);
      },
    );

    testWidgets('ContextMenu.show suppresses drag handle', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  ContextMenu.show(context, [
                    ContextMenuItem(
                      label: 'Edit',
                      icon: Icons.edit,
                      onTap: () {},
                    ),
                  ]);
                },
                child: const Text('Open Menu'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Menu'));
      await tester.pumpAndSettle();

      final bottomSheet = tester.widget<BottomSheet>(find.byType(BottomSheet));
      expect(bottomSheet.showDragHandle, isFalse);
      expect(find.text('Edit'), findsOneWidget);
    });

    testWidgets(
      'AddItemBottomSheet clips list viewport and wraps each row in clipped Material',
      (tester) async {
        final mockGetList = MockGetPurchaseListUsecase();
        final mockGetCategories = MockGetCategoriesUsecase();
        final mockGetCatalogs = MockGetCatalogItemsUsecase();
        final mockAddItem = MockAddPurchaseItemUsecase();
        final mockUpdateItem = MockUpdatePurchaseItemUsecase();
        final mockUpdateList = MockUpdatePurchaseListUsecase();
        final mockRemoveItem = MockRemovePurchaseItemUsecase();
        final mockEventBus = MockAppEventBus();
        final controller = StreamController<AppEvent>.broadcast();
        addTearDown(controller.close);
        when(() => mockEventBus.stream).thenAnswer((_) => controller.stream);

        const list = PurchaseList(id: 1, name: 'Weekly', purchaseItems: []);
        const categories = [Category(id: 1, name: 'Bakery')];
        const catalogs = [
          CatalogItem(
            id: 10,
            name: 'Biscuits',
            defaultUnit: 'pack',
            category: Category(id: 1, name: 'Bakery'),
          ),
          CatalogItem(
            id: 11,
            name: 'Bread',
            defaultUnit: 'loaf',
            category: Category(id: 1, name: 'Bakery'),
          ),
        ];

        when(() => mockGetList.byId(1))
            .thenAnswer((_) async => const Right(list));
        when(() => mockGetCategories())
            .thenAnswer((_) async => const Right(categories));
        when(() => mockGetCatalogs())
            .thenAnswer((_) async => const Right(catalogs));

        final editorBloc = PurchaseListEditorBloc(
          getPurchaseListUsecase: mockGetList,
          getCategoriesUsecase: mockGetCategories,
          getCatalogItemsUsecase: mockGetCatalogs,
          addPurchaseItemUsecase: mockAddItem,
          updatePurchaseItemUsecase: mockUpdateItem,
          updatePurchaseListUsecase: mockUpdateList,
          removePurchaseItemUsecase: mockRemoveItem,
          eventBus: mockEventBus,
        )..add(const LoadInitialDataEvent(id: 1));
        addTearDown(editorBloc.close);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: BlocProvider<PurchaseListEditorBloc>.value(
              value: editorBloc,
              child: Scaffold(
                body: Builder(
                  builder: (context) => ElevatedButton(
                    onPressed: () =>
                        AddItemBottomSheet.show(context, listId: 1),
                    child: const Text('Add Items'),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Add Items'));
        await tester.pumpAndSettle();

        final listViewFinder = find.descendant(
          of: find.byType(AddItemBottomSheet),
          matching: find.byWidgetPredicate(
            (w) => w is ListView && w.scrollDirection == Axis.vertical,
          ),
        );
        expect(listViewFinder, findsOneWidget);

        // ListView must be clipped inside a ClipRect + transparent Material.
        expect(
          find.ancestor(of: listViewFinder, matching: find.byType(ClipRect)),
          findsAtLeastNWidgets(1),
        );

        final tileFinders = find.descendant(
          of: listViewFinder,
          matching: find.byType(ListTile),
        );
        expect(tileFinders, findsNWidgets(2));

        for (final element in tileFinders.evaluate()) {
          final tile = element.widget as ListTile;
          expect(tile.shape, isNull);
          expect(tile.tileColor, isNull);

          final rowMaterialFinder = find.ancestor(
            of: find.byWidget(tile),
            matching: find.byWidgetPredicate(
              (w) =>
                  w is Material &&
                  w.clipBehavior == Clip.antiAlias &&
                  w.shape is RoundedRectangleBorder,
            ),
          );
          expect(rowMaterialFinder, findsOneWidget);
        }
      },
    );
  });

  group('Purchase list completion & custom SnackBar integration', () {
    testWidgets(
      'PurchaseListEditorPage shows Cancel SnackBar on auto-complete and Cancel reverts only list completion',
      (tester) async {
        final mockGetList = MockGetPurchaseListUsecase();
        final mockGetCategories = MockGetCategoriesUsecase();
        final mockGetCatalogs = MockGetCatalogItemsUsecase();
        final mockAddItem = MockAddPurchaseItemUsecase();
        final mockUpdateItem = MockUpdatePurchaseItemUsecase();
        final mockUpdateList = MockUpdatePurchaseListUsecase();
        final mockRemoveItem = MockRemovePurchaseItemUsecase();
        final mockEventBus = MockAppEventBus();
        final controller = StreamController<AppEvent>.broadcast();
        addTearDown(controller.close);
        when(() => mockEventBus.stream).thenAnswer((_) => controller.stream);
        when(() => mockEventBus.fire(any())).thenReturn(null);

        final mockGetSettings = MockGetUserSettingsUsecase();
        final mockUpdateCurrency = MockUpdateDefaultCurrencyUsecase();
        when(() => mockGetSettings())
            .thenAnswer((_) async => Right(UserSettings.defaults()));
        final settingsService = UserSettingsService(
          getUserSettingsUsecase: mockGetSettings,
          updateDefaultCurrencyUsecase: mockUpdateCurrency,
        );
        await settingsService.initialize();
        sl.registerSingleton<UserSettingsService>(settingsService);

        const item1 = PurchaseItem(
          id: 1,
          listId: 10,
          customName: 'Rice',
          quantity: 1,
          isPurchased: false,
        );
        const list = PurchaseList(
          id: 10,
          name: 'Weekly',
          isCompleted: false,
          purchaseItems: [item1],
        );

        when(() => mockGetList.byId(10))
            .thenAnswer((_) async => const Right(list));
        when(() => mockGetCategories())
            .thenAnswer((_) async => const Right(<Category>[]));
        when(() => mockGetCatalogs())
            .thenAnswer((_) async => const Right(<CatalogItem>[]));
        when(() => mockUpdateItem(any())).thenAnswer(
          (invocation) async =>
              Right(invocation.positionalArguments.first as PurchaseItem),
        );
        when(() => mockUpdateList(any())).thenAnswer(
          (invocation) async =>
              Right(invocation.positionalArguments.first as PurchaseList),
        );

        final editorBloc = PurchaseListEditorBloc(
          getPurchaseListUsecase: mockGetList,
          getCategoriesUsecase: mockGetCategories,
          getCatalogItemsUsecase: mockGetCatalogs,
          addPurchaseItemUsecase: mockAddItem,
          updatePurchaseItemUsecase: mockUpdateItem,
          updatePurchaseListUsecase: mockUpdateList,
          removePurchaseItemUsecase: mockRemoveItem,
          eventBus: mockEventBus,
        )..add(const LoadInitialDataEvent(id: 10));
        addTearDown(editorBloc.close);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: BlocProvider<PurchaseListEditorBloc>.value(
              value: editorBloc,
              child: const PurchaseListEditorPage(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Swipe start-to-end on the item tile to mark it purchased.
        await tester.drag(find.text('Rice'), const Offset(400, 0));
        await tester.pumpAndSettle();

        expect(
          find.text('All items purchased — list marked as Purchased'),
          findsOneWidget,
        );
        expect(find.text('Cancel'), findsOneWidget);
        expect(tester.widget<SnackBar>(find.byType(SnackBar)).persist, isFalse);

        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();

        final loadedState = editorBloc.state as PurchaseListEditorLoadedState;
        expect(loadedState.purchaseList?.isCompleted, isFalse);
        expect(
          loadedState.purchaseList?.purchaseItems.first.isPurchased,
          isTrue,
        );
        verify(
          () => mockEventBus.fire(
            const SetPurchaseListCompletionEvent(isCompleted: false),
          ),
        ).called(1);
      },
    );

    testWidgets(
      'PurchaseListPage marks an empty list as purchased and shows custom SnackBar with Undo',
      (tester) async {
        final mockGetLists = MockGetPurchaseListUsecase();
        final mockAddList = MockAddPurchaseListUsecase();
        final mockRemoveList = MockRemovePurchaseListUsecase();
        final mockUpdateList = MockUpdatePurchaseListUsecase();
        final mockEventBus = MockAppEventBus();
        final controller = StreamController<AppEvent>.broadcast();
        addTearDown(controller.close);
        when(() => mockEventBus.stream).thenAnswer((_) => controller.stream);
        when(() => mockEventBus.fire(any())).thenReturn(null);

        final mockGetSettings = MockGetUserSettingsUsecase();
        final mockUpdateCurrency = MockUpdateDefaultCurrencyUsecase();
        when(() => mockGetSettings())
            .thenAnswer((_) async => Right(UserSettings.defaults()));
        final settingsService = UserSettingsService(
          getUserSettingsUsecase: mockGetSettings,
          updateDefaultCurrencyUsecase: mockUpdateCurrency,
        );
        await settingsService.initialize();
        sl.registerSingleton<UserSettingsService>(settingsService);

        const emptyList = PurchaseList(
          id: 1,
          name: 'Empty List',
          isCompleted: false,
          purchaseItems: [],
        );

        when(() => mockGetLists())
            .thenAnswer((_) async => const Right([emptyList]));
        when(() => mockUpdateList(any())).thenAnswer(
          (invocation) async =>
              Right(invocation.positionalArguments.first as PurchaseList),
        );

        final listBloc = PurchaseListBloc(
          getAllPurchaseListUseCase: mockGetLists,
          addPurchaseListUsecase: mockAddList,
          removePurchaseListUsecase: mockRemoveList,
          updatePurchaseListUsecase: mockUpdateList,
          eventBus: mockEventBus,
        )..add(GetAllPurchaseItemsEvent());
        addTearDown(listBloc.close);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: BlocProvider<PurchaseListBloc>.value(
              value: listBloc,
              child: const PurchaseListPage(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byIcon(Icons.more_vert_rounded));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Mark Purchased'));
        await tester.pumpAndSettle();

        expect(
          find.text('Marked as purchased (no items added yet)'),
          findsOneWidget,
        );
        expect(find.text('Undo'), findsOneWidget);

        final captured =
            verify(() => mockUpdateList(captureAny())).captured.single
                as PurchaseList;
        expect(captured.isCompleted, isTrue);
        expect(captured.purchaseItems, isEmpty);
      },
    );

    testWidgets(
      'PurchaseListEditorPage auto-complete Cancel SnackBar auto-dismisses after duration',
      (tester) async {
        final mockGetList = MockGetPurchaseListUsecase();
        final mockGetCategories = MockGetCategoriesUsecase();
        final mockGetCatalogs = MockGetCatalogItemsUsecase();
        final mockAddItem = MockAddPurchaseItemUsecase();
        final mockUpdateItem = MockUpdatePurchaseItemUsecase();
        final mockUpdateList = MockUpdatePurchaseListUsecase();
        final mockRemoveItem = MockRemovePurchaseItemUsecase();
        final mockEventBus = MockAppEventBus();
        final controller = StreamController<AppEvent>.broadcast();
        addTearDown(controller.close);
        when(() => mockEventBus.stream).thenAnswer((_) => controller.stream);
        when(() => mockEventBus.fire(any())).thenReturn(null);

        final mockGetSettings = MockGetUserSettingsUsecase();
        final mockUpdateCurrency = MockUpdateDefaultCurrencyUsecase();
        when(() => mockGetSettings())
            .thenAnswer((_) async => Right(UserSettings.defaults()));
        final settingsService = UserSettingsService(
          getUserSettingsUsecase: mockGetSettings,
          updateDefaultCurrencyUsecase: mockUpdateCurrency,
        );
        await settingsService.initialize();
        sl.registerSingleton<UserSettingsService>(settingsService);

        const item1 = PurchaseItem(
          id: 1,
          listId: 10,
          customName: 'Rice',
          quantity: 1,
          isPurchased: false,
        );
        const list = PurchaseList(
          id: 10,
          name: 'Weekly',
          isCompleted: false,
          purchaseItems: [item1],
        );

        when(() => mockGetList.byId(10))
            .thenAnswer((_) async => const Right(list));
        when(() => mockGetCategories())
            .thenAnswer((_) async => const Right(<Category>[]));
        when(() => mockGetCatalogs())
            .thenAnswer((_) async => const Right(<CatalogItem>[]));
        when(() => mockUpdateItem(any())).thenAnswer(
          (invocation) async =>
              Right(invocation.positionalArguments.first as PurchaseItem),
        );
        when(() => mockUpdateList(any())).thenAnswer(
          (invocation) async =>
              Right(invocation.positionalArguments.first as PurchaseList),
        );

        final editorBloc = PurchaseListEditorBloc(
          getPurchaseListUsecase: mockGetList,
          getCategoriesUsecase: mockGetCategories,
          getCatalogItemsUsecase: mockGetCatalogs,
          addPurchaseItemUsecase: mockAddItem,
          updatePurchaseItemUsecase: mockUpdateItem,
          updatePurchaseListUsecase: mockUpdateList,
          removePurchaseItemUsecase: mockRemoveItem,
          eventBus: mockEventBus,
        )..add(const LoadInitialDataEvent(id: 10));
        addTearDown(editorBloc.close);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: BlocProvider<PurchaseListEditorBloc>.value(
              value: editorBloc,
              child: const PurchaseListEditorPage(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.drag(find.text('Rice'), const Offset(400, 0));
        await tester.pumpAndSettle();

        expect(
          find.text('All items purchased — list marked as Purchased'),
          findsOneWidget,
        );

        // Advance past the 4s SnackBar duration and verify it auto-dismisses.
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();

        expect(
          find.text('All items purchased — list marked as Purchased'),
          findsNothing,
        );
      },
    );

    testWidgets(
      'PurchaseListEditorPage Cancel falls back cleanly via sl when editorBloc is already closed',
      (tester) async {
        final mockGetList = MockGetPurchaseListUsecase();
        final mockGetCategories = MockGetCategoriesUsecase();
        final mockGetCatalogs = MockGetCatalogItemsUsecase();
        final mockAddItem = MockAddPurchaseItemUsecase();
        final mockUpdateItem = MockUpdatePurchaseItemUsecase();
        final mockUpdateList = MockUpdatePurchaseListUsecase();
        final mockRemoveItem = MockRemovePurchaseItemUsecase();
        final mockEventBus = MockAppEventBus();
        final controller = StreamController<AppEvent>.broadcast();
        addTearDown(controller.close);
        when(() => mockEventBus.stream).thenAnswer((_) => controller.stream);
        when(() => mockEventBus.fire(any())).thenReturn(null);

        final mockGetSettings = MockGetUserSettingsUsecase();
        final mockUpdateCurrency = MockUpdateDefaultCurrencyUsecase();
        when(() => mockGetSettings())
            .thenAnswer((_) async => Right(UserSettings.defaults()));
        final settingsService = UserSettingsService(
          getUserSettingsUsecase: mockGetSettings,
          updateDefaultCurrencyUsecase: mockUpdateCurrency,
        );
        await settingsService.initialize();
        sl.registerSingleton<UserSettingsService>(settingsService);
        sl.registerSingleton<UpdatePurchaseListUsecase>(mockUpdateList);
        sl.registerSingleton<AppEventBus>(mockEventBus);

        const item1 = PurchaseItem(
          id: 1,
          listId: 10,
          customName: 'Rice',
          quantity: 1,
          isPurchased: false,
        );
        const list = PurchaseList(
          id: 10,
          name: 'Weekly',
          isCompleted: false,
          purchaseItems: [item1],
        );

        when(() => mockGetList.byId(10))
            .thenAnswer((_) async => const Right(list));
        when(() => mockGetCategories())
            .thenAnswer((_) async => const Right(<Category>[]));
        when(() => mockGetCatalogs())
            .thenAnswer((_) async => const Right(<CatalogItem>[]));
        when(() => mockUpdateItem(any())).thenAnswer(
          (invocation) async =>
              Right(invocation.positionalArguments.first as PurchaseItem),
        );
        when(() => mockUpdateList(any())).thenAnswer(
          (invocation) async =>
              Right(invocation.positionalArguments.first as PurchaseList),
        );

        final editorBloc = PurchaseListEditorBloc(
          getPurchaseListUsecase: mockGetList,
          getCategoriesUsecase: mockGetCategories,
          getCatalogItemsUsecase: mockGetCatalogs,
          addPurchaseItemUsecase: mockAddItem,
          updatePurchaseItemUsecase: mockUpdateItem,
          updatePurchaseListUsecase: mockUpdateList,
          removePurchaseItemUsecase: mockRemoveItem,
          eventBus: mockEventBus,
        )..add(const LoadInitialDataEvent(id: 10));

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: Builder(
                builder: (context) => ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => BlocProvider<PurchaseListEditorBloc>(
                          create: (_) => editorBloc,
                          child: const PurchaseListEditorPage(),
                        ),
                      ),
                    );
                  },
                  child: const Text('Open Editor'),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Open Editor'));
        await tester.pumpAndSettle();

        await tester.drag(find.text('Rice'), const Offset(400, 0));
        await tester.pumpAndSettle();

        // Pop PurchaseListEditorPage so BlocProvider closes editorBloc while
        // the SnackBar remains visible on the root ScaffoldMessenger.
        Navigator.of(tester.element(find.byType(PurchaseListEditorPage))).pop();
        await tester.pumpAndSettle();
        expect(
          find.byType(PurchaseListEditorPage, skipOffstage: false),
          findsNothing,
        );
        expect(editorBloc.isClosed, isTrue);

        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();

        expect(
          find.text('All items purchased — list marked as Purchased'),
          findsNothing,
        );
        final captured = verify(() => mockUpdateList(captureAny())).captured
            .cast<PurchaseList>();
        expect(captured.last.isCompleted, isFalse);
        verify(
          () => mockEventBus.fire(
            const SetPurchaseListCompletionEvent(isCompleted: false),
          ),
        ).called(1);
      },
    );
  });

  group(
    'Form clipping, list detail status actions, and purchased-only budget',
    () {
      testWidgets(
        'AppBottomSheet.form adds top clearance inside ClipRect so floating labels are not clipped',
        (tester) async {
          final formKey = GlobalKey<FormState>();
          await tester.pumpWidget(
            MaterialApp(
              theme: AppTheme.lightTheme,
              home: Scaffold(
                body: Builder(
                  builder: (context) => ElevatedButton(
                    onPressed: () {
                      AppBottomSheet.show(
                        context: context,
                        child: AppBottomSheet.form(
                          title: 'Add New Purchase List',
                          formKey: formKey,
                          onSubmit: () {},
                          formFields: [
                            TextFormField(
                              autofocus: true,
                              decoration: const InputDecoration(
                                labelText: 'List Name',
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                    child: const Text('Open Form'),
                  ),
                ),
              ),
            ),
          );

          await tester.tap(find.text('Open Form'));
          await tester.pumpAndSettle();

          final scrollView = tester.widget<SingleChildScrollView>(
            find.descendant(
              of: find.byType(AppBottomSheet),
              matching: find.byType(SingleChildScrollView),
            ),
          );
          expect(scrollView.padding, isNotNull);
          final resolvedPadding = scrollView.padding!.resolve(
            TextDirection.ltr,
          );
          expect(resolvedPadding.top, greaterThanOrEqualTo(10.0));
        },
      );

      testWidgets(
        'PurchaseListEditorPage shows live status badge and toggles Mark Purchased / Move to To Buy',
        (tester) async {
          final mockGetList = MockGetPurchaseListUsecase();
          final mockGetCategories = MockGetCategoriesUsecase();
          final mockGetCatalogs = MockGetCatalogItemsUsecase();
          final mockAddItem = MockAddPurchaseItemUsecase();
          final mockUpdateItem = MockUpdatePurchaseItemUsecase();
          final mockUpdateList = MockUpdatePurchaseListUsecase();
          final mockRemoveItem = MockRemovePurchaseItemUsecase();
          final mockEventBus = MockAppEventBus();
          final controller = StreamController<AppEvent>.broadcast();
          addTearDown(controller.close);
          when(() => mockEventBus.stream).thenAnswer((_) => controller.stream);
          when(() => mockEventBus.fire(any())).thenReturn(null);

          final mockGetSettings = MockGetUserSettingsUsecase();
          final mockUpdateCurrency = MockUpdateDefaultCurrencyUsecase();
          when(() => mockGetSettings())
              .thenAnswer((_) async => Right(UserSettings.defaults()));
          final settingsService = UserSettingsService(
            getUserSettingsUsecase: mockGetSettings,
            updateDefaultCurrencyUsecase: mockUpdateCurrency,
          );
          await settingsService.initialize();
          sl.registerSingleton<UserSettingsService>(settingsService);

          const item1 = PurchaseItem(
            id: 1,
            listId: 10,
            customName: 'Rice',
            quantity: 1,
            isPurchased: false,
          );
          const list = PurchaseList(
            id: 10,
            name: 'Weekly',
            isCompleted: false,
            purchaseItems: [item1],
          );

          when(() => mockGetList.byId(10))
              .thenAnswer((_) async => const Right(list));
          when(() => mockGetCategories())
              .thenAnswer((_) async => const Right(<Category>[]));
          when(() => mockGetCatalogs())
              .thenAnswer((_) async => const Right(<CatalogItem>[]));
          when(() => mockUpdateList(any())).thenAnswer(
            (invocation) async =>
                Right(invocation.positionalArguments.first as PurchaseList),
          );

          final editorBloc = PurchaseListEditorBloc(
            getPurchaseListUsecase: mockGetList,
            getCategoriesUsecase: mockGetCategories,
            getCatalogItemsUsecase: mockGetCatalogs,
            addPurchaseItemUsecase: mockAddItem,
            updatePurchaseItemUsecase: mockUpdateItem,
            updatePurchaseListUsecase: mockUpdateList,
            removePurchaseItemUsecase: mockRemoveItem,
            eventBus: mockEventBus,
          )..add(const LoadInitialDataEvent(id: 10));
          addTearDown(editorBloc.close);

          await tester.pumpWidget(
            MaterialApp(
              theme: AppTheme.lightTheme,
              home: BlocProvider<PurchaseListEditorBloc>.value(
                value: editorBloc,
                child: const PurchaseListEditorPage(),
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(find.text('To Buy'), findsOneWidget);

          await tester.tap(find.byIcon(Icons.more_vert_rounded));
          await tester.pumpAndSettle();
          expect(find.text('Mark Purchased'), findsOneWidget);

          await tester.tap(find.text('Mark Purchased'));
          await tester.pumpAndSettle();

          expect(find.text('Purchased'), findsOneWidget);
          verify(
            () => mockEventBus.fire(
              const SetPurchaseListCompletionEvent(isCompleted: true),
            ),
          ).called(1);

          await tester.tap(find.byIcon(Icons.more_vert_rounded));
          await tester.pumpAndSettle();
          expect(find.text('Move to To Buy'), findsOneWidget);

          await tester.tap(find.text('Move to To Buy'));
          await tester.pumpAndSettle();

          expect(find.text('To Buy'), findsOneWidget);
          verify(
            () => mockEventBus.fire(
              const SetPurchaseListCompletionEvent(isCompleted: false),
            ),
          ).called(1);
        },
      );

      testWidgets(
        'PurchaseListEditorPage counts only purchased items toward Spent and budget progress',
        (tester) async {
          final mockGetList = MockGetPurchaseListUsecase();
          final mockGetCategories = MockGetCategoriesUsecase();
          final mockGetCatalogs = MockGetCatalogItemsUsecase();
          final mockAddItem = MockAddPurchaseItemUsecase();
          final mockUpdateItem = MockUpdatePurchaseItemUsecase();
          final mockUpdateList = MockUpdatePurchaseListUsecase();
          final mockRemoveItem = MockRemovePurchaseItemUsecase();
          final mockEventBus = MockAppEventBus();
          final controller = StreamController<AppEvent>.broadcast();
          addTearDown(controller.close);
          when(() => mockEventBus.stream).thenAnswer((_) => controller.stream);
          when(() => mockEventBus.fire(any())).thenReturn(null);

          final mockGetSettings = MockGetUserSettingsUsecase();
          final mockUpdateCurrency = MockUpdateDefaultCurrencyUsecase();
          when(() => mockGetSettings())
              .thenAnswer((_) async => Right(UserSettings.defaults()));
          final settingsService = UserSettingsService(
            getUserSettingsUsecase: mockGetSettings,
            updateDefaultCurrencyUsecase: mockUpdateCurrency,
          );
          await settingsService.initialize();
          sl.registerSingleton<UserSettingsService>(settingsService);

          const unpurchasedPricedItem = PurchaseItem(
            id: 1,
            listId: 10,
            customName: 'Olive Oil',
            quantity: 1,
            unitPrice: 40.0,
            isPurchased: false,
          );
          const list = PurchaseList(
            id: 10,
            name: 'Weekly',
            budget: 100.0,
            currencySymbol: '\$',
            isCompleted: false,
            purchaseItems: [unpurchasedPricedItem],
          );

          when(() => mockGetList.byId(10))
              .thenAnswer((_) async => const Right(list));
          when(() => mockGetCategories())
              .thenAnswer((_) async => const Right(<Category>[]));
          when(() => mockGetCatalogs())
              .thenAnswer((_) async => const Right(<CatalogItem>[]));
          when(() => mockUpdateItem(any())).thenAnswer(
            (invocation) async =>
                Right(invocation.positionalArguments.first as PurchaseItem),
          );
          when(() => mockUpdateList(any())).thenAnswer(
            (invocation) async =>
                Right(invocation.positionalArguments.first as PurchaseList),
          );

          final editorBloc = PurchaseListEditorBloc(
            getPurchaseListUsecase: mockGetList,
            getCategoriesUsecase: mockGetCategories,
            getCatalogItemsUsecase: mockGetCatalogs,
            addPurchaseItemUsecase: mockAddItem,
            updatePurchaseItemUsecase: mockUpdateItem,
            updatePurchaseListUsecase: mockUpdateList,
            removePurchaseItemUsecase: mockRemoveItem,
            eventBus: mockEventBus,
          )..add(const LoadInitialDataEvent(id: 10));
          addTearDown(editorBloc.close);

          await tester.pumpWidget(
            MaterialApp(
              theme: AppTheme.lightTheme,
              home: BlocProvider<PurchaseListEditorBloc>.value(
                value: editorBloc,
                child: const PurchaseListEditorPage(),
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(find.text('Est. \$40.00'), findsOneWidget);
          expect(find.text('of \$100.00'), findsOneWidget);
          expect(find.text('0% used'), findsOneWidget);
          expect(find.text('0 of 1 item bought'), findsOneWidget);

          // Mark item as purchased and verify Spent & budget progress update.
          await tester.drag(find.text('Olive Oil'), const Offset(400, 0));
          await tester.pumpAndSettle();

          expect(find.text('\$40.00'), findsOneWidget);
          expect(find.text('of \$100.00'), findsOneWidget);
          expect(find.text('40% used'), findsOneWidget);
          expect(find.text('Est. \$40.00'), findsNothing);
          expect(find.text('1 of 1 item bought'), findsOneWidget);
        },
      );

      testWidgets(
        'PurchaseListCard counts only purchased items toward budget progress and shows Est. separately',
        (tester) async {
          final mockGetSettings = MockGetUserSettingsUsecase();
          final mockUpdateCurrency = MockUpdateDefaultCurrencyUsecase();
          when(() => mockGetSettings())
              .thenAnswer((_) async => Right(UserSettings.defaults()));
          final settingsService = UserSettingsService(
            getUserSettingsUsecase: mockGetSettings,
            updateDefaultCurrencyUsecase: mockUpdateCurrency,
          );
          await settingsService.initialize();
          sl.registerSingleton<UserSettingsService>(settingsService);

          const unpurchasedItem = PurchaseItem(
            id: 1,
            listId: 10,
            customName: 'Olive Oil',
            quantity: 1,
            unitPrice: 40.0,
            isPurchased: false,
          );
          const listWithUnpurchased = PurchaseList(
            id: 10,
            name: 'Weekly',
            budget: 100.0,
            currencySymbol: '\$',
            isCompleted: false,
            purchaseItems: [unpurchasedItem],
          );

          await tester.pumpWidget(
            MaterialApp(
              theme: AppTheme.lightTheme,
              home: const Scaffold(
                body: PurchaseListCard(purchaseList: listWithUnpurchased),
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(find.text('0% used'), findsOneWidget);
          expect(find.text('Est. \$40.00'), findsOneWidget);

          final listWithPurchased = listWithUnpurchased.copyWith(
            purchaseItems: [unpurchasedItem.copyWith(isPurchased: true)],
          );

          await tester.pumpWidget(
            MaterialApp(
              theme: AppTheme.lightTheme,
              home: Scaffold(
                body: PurchaseListCard(purchaseList: listWithPurchased),
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(find.text('40% used'), findsOneWidget);
          expect(find.text('\$40.00'), findsOneWidget);
          expect(find.text('Est. \$40.00'), findsNothing);
        },
      );
    },
  );

  group('Phase 1 UX fixes: QuantityStepUtils, QuantityUpdateBottomSheet, Editor', () {
    test('PurchaseItem.copyWith clears unitPrice and note when flags set', () {
      const item = PurchaseItem(
        id: 1,
        listId: 10,
        customName: 'Rice',
        quantity: 2,
        unitPrice: 120.0,
        note: 'Basmati',
        isPurchased: false,
      );

      final cleared = item.copyWith(clearUnitPrice: true, clearNote: true);
      expect(cleared.unitPrice, isNull);
      expect(cleared.note, isNull);
    });

    test('QuantityStepUtils steps cleanly for fractional and countable units and parses fractions', () {
      expect(QuantityStepUtils.isFractionalUnit('kg'), isTrue);
      expect(QuantityStepUtils.isFractionalUnit('L'), isTrue);
      expect(QuantityStepUtils.isFractionalUnit('pcs'), isFalse);
      expect(QuantityStepUtils.stepperMinForUnit('kg'), 0.25);
      expect(QuantityStepUtils.stepperMinForUnit('pcs'), 1.0);

      expect(QuantityStepUtils.stepForUnit('kg'), 0.5);
      expect(QuantityStepUtils.stepForUnit('L'), 0.5);
      expect(QuantityStepUtils.stepForUnit('pcs'), 1.0);
      expect(QuantityStepUtils.stepForUnit(null), 1.0);

      expect(QuantityStepUtils.increment(1.0, 'kg'), 1.5);
      expect(QuantityStepUtils.increment(0.25, 'kg'), 0.5);
      expect(QuantityStepUtils.decrement(1.0, 'kg'), 0.5);
      expect(QuantityStepUtils.decrement(0.5, 'kg'), 0.25);
      expect(QuantityStepUtils.decrement(0.25, 'kg'), 0.25);
      expect(QuantityStepUtils.decrement(1.0, 'pcs'), 1.0);

      expect(QuantityStepUtils.formatQuantity(2.0), '2');
      expect(QuantityStepUtils.formatQuantity(1.5), '1.5');
      expect(QuantityStepUtils.formatQuantity(0.25), '0.25');
      expect(QuantityStepUtils.formatQuantity(0.125), '0.125');

      expect(QuantityStepUtils.tryParseQuantity('0.1'), 0.1);
      expect(QuantityStepUtils.tryParseQuantity('0.125'), 0.125);
      expect(QuantityStepUtils.tryParseQuantity('.5'), 0.5);
      expect(QuantityStepUtils.tryParseQuantity('1/2'), 0.5);
      expect(QuantityStepUtils.tryParseQuantity('3/4'), 0.75);
      expect(QuantityStepUtils.tryParseQuantity('1 1/2'), 1.5);
      expect(QuantityStepUtils.tryParseQuantity('0'), isNull);
      expect(QuantityStepUtils.tryParseQuantity('1/0'), isNull);
      expect(QuantityStepUtils.tryParseQuantity(''), isNull);
    });

    testWidgets(
      'QuantityUpdateBottomSheet supports dynamic currency, unit stepping, decimal input, notes, and clearing price',
      (tester) async {
        PurchaseItem? updated;
        const item = PurchaseItem(
          id: 1,
          listId: 10,
          customName: 'Basmati Rice',
          quantity: 1.0,
          unitPrice: 120.0,
          note: 'Old note',
          isPurchased: false,
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: Builder(
                builder: (context) => ElevatedButton(
                  onPressed: () {
                    QuantityUpdateBottomSheet.show(
                      context,
                      item: item,
                      currencySymbol: '৳',
                      unit: 'kg',
                      onUpdate: (next) => updated = next,
                    );
                  },
                  child: const Text('Edit Item'),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Edit Item'));
        await tester.pumpAndSettle();

        expect(find.text('Current: 1 kg'), findsOneWidget);
        expect(find.text('Unit Price (৳ / kg)'), findsOneWidget);
        expect(find.text('Previous Unit Price: ৳120.00'), findsOneWidget);
        expect(find.text('Total'), findsOneWidget);
        expect(find.text('৳120.00'), findsOneWidget);
        expect(find.text('1 kg × ৳120.00 / kg'), findsOneWidget);

        // Tap + to step by 0.5 kg -> 1.5
        await tester.tap(find.byIcon(Icons.add_rounded));
        await tester.pumpAndSettle();
        expect(find.text('৳180.00'), findsOneWidget);
        expect(find.text('1.5 kg × ৳120.00 / kg'), findsOneWidget);

        // Clear price and note
        await tester.tap(find.byTooltip('Clear price'));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.byTooltip('Clear note'));
        await tester.tap(find.byTooltip('Clear note'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Update'));
        await tester.pumpAndSettle();

        expect(updated, isNotNull);
        expect(updated!.quantity, 1.5);
        expect(updated!.unitPrice, isNull);
        expect(updated!.note, isNull);
      },
    );

    testWidgets(
      'PurchaseListEditorPage allows tapping purchased items, renders notes, has 48px checkbox hit area, and shows Retry on load error',
      (tester) async {
        final mockGetList = MockGetPurchaseListUsecase();
        final mockGetCategories = MockGetCategoriesUsecase();
        final mockGetCatalogs = MockGetCatalogItemsUsecase();
        final mockAddItem = MockAddPurchaseItemUsecase();
        final mockUpdateItem = MockUpdatePurchaseItemUsecase();
        final mockUpdateList = MockUpdatePurchaseListUsecase();
        final mockRemoveItem = MockRemovePurchaseItemUsecase();
        final mockEventBus = MockAppEventBus();
        final controller = StreamController<AppEvent>.broadcast();
        addTearDown(controller.close);
        when(() => mockEventBus.stream).thenAnswer((_) => controller.stream);
        when(() => mockEventBus.fire(any())).thenReturn(null);

        final mockGetSettings = MockGetUserSettingsUsecase();
        final mockUpdateCurrency = MockUpdateDefaultCurrencyUsecase();
        when(() => mockGetSettings())
            .thenAnswer((_) async => Right(UserSettings.defaults()));
        final settingsService = UserSettingsService(
          getUserSettingsUsecase: mockGetSettings,
          updateDefaultCurrencyUsecase: mockUpdateCurrency,
        );
        await settingsService.initialize();
        sl.registerSingleton<UserSettingsService>(settingsService);

        const purchasedItem = PurchaseItem(
          id: 1,
          listId: 10,
          catalogId: 50,
          customName: 'Milk',
          quantity: 1.5,
          unitPrice: 90.0,
          note: 'Full cream',
          isPurchased: true,
        );
        const list = PurchaseList(
          id: 10,
          name: 'Daily',
          currencySymbol: '৳',
          isCompleted: true,
          purchaseItems: [purchasedItem],
        );

        var loadCount = 0;
        when(() => mockGetList.byId(10)).thenAnswer((_) async {
          loadCount++;
          if (loadCount == 1) {
            return const Left(CacheException(message: 'DB busy'));
          }
          return const Right(list);
        });
        when(() => mockGetCategories())
            .thenAnswer((_) async => const Right(<Category>[]));
        when(() => mockGetCatalogs()).thenAnswer(
          (_) async => const Right([
            CatalogItem(id: 50, name: 'Milk', defaultUnit: 'L'),
          ]),
        );

        final editorBloc = PurchaseListEditorBloc(
          getPurchaseListUsecase: mockGetList,
          getCategoriesUsecase: mockGetCategories,
          getCatalogItemsUsecase: mockGetCatalogs,
          addPurchaseItemUsecase: mockAddItem,
          updatePurchaseItemUsecase: mockUpdateItem,
          updatePurchaseListUsecase: mockUpdateList,
          removePurchaseItemUsecase: mockRemoveItem,
          eventBus: mockEventBus,
        )..add(const LoadInitialDataEvent(id: 10));
        addTearDown(editorBloc.close);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: BlocProvider<PurchaseListEditorBloc>.value(
              value: editorBloc,
              child: const PurchaseListEditorPage(listId: 10),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Retry button shown on initial load failure
        expect(find.text('Retry'), findsOneWidget);
        await tester.tap(find.text('Retry'));
        await tester.pumpAndSettle();

        expect(find.text('Milk'), findsOneWidget);
        expect(find.text('Full cream'), findsOneWidget);
        expect(find.text('1.5 L'), findsOneWidget);

        // Verify 48x48 checkbox semantics hit target
        final checkboxSemantics = find.bySemanticsLabel(
          'Mark Milk as unpurchased',
        );
        expect(checkboxSemantics, findsOneWidget);
        expect(
          tester.getSize(checkboxSemantics).width,
          greaterThanOrEqualTo(48),
        );
        expect(
          tester.getSize(checkboxSemantics).height,
          greaterThanOrEqualTo(48),
        );

        // Tapping a purchased item opens QuantityUpdateBottomSheet with list currency & unit
        await tester.tap(find.text('Milk'));
        await tester.pumpAndSettle();
        expect(find.text('Update Item'), findsOneWidget);
        expect(find.text('Unit Price (৳ / L)'), findsOneWidget);
      },
    );

    test('PriceInputUtils derives unit price cleanly, parses fractions, rounds totals, and calculates discounts', () {
      expect(PriceInputUtils.unitPriceFromTotal(500, 5), 100.0);
      expect(PriceInputUtils.unitPriceFromTotal(100, 3), 33.3333);
      expect(PriceInputUtils.unitPriceFromTotal(150, 0.5), 300.0);
      expect(PriceInputUtils.unitPriceFromTotal(50, 0.125), 400.0);
      expect(PriceInputUtils.unitPriceFromTotal(0, 5), isNull);
      expect(PriceInputUtils.unitPriceFromTotal(500, 0), isNull);
      expect(PriceInputUtils.unitPriceFromTotal(-10, 2), isNull);
      expect(PriceInputUtils.totalPriceFromUnit(100, 5), 500.0);
      expect(PriceInputUtils.totalPriceFromUnit(33.3333, 3), 100.0);
      expect(PriceInputUtils.tryParsePrice('12.50'), 12.5);
      expect(PriceInputUtils.tryParsePrice('100/3'), 33.3333);
      expect(PriceInputUtils.tryParsePrice('0'), isNull);
      expect(PriceInputUtils.formatDisplayInput(120.0), '120');
      expect(PriceInputUtils.formatDisplayInput(12.5), '12.5');
      expect(PriceInputUtils.formatDisplayInput(33.3333), '33.33');

      final unitHalf = PriceInputUtils.calculateBreakdown(
        mode: PriceInputMode.unit,
        inputPrice: 1000,
        quantity: 0.5,
        discountType: DiscountType.percent,
        discountValue: 10,
      )!;
      expect(unitHalf.subtotal, 500.0);
      expect(unitHalf.discountAmount, 50.0);
      expect(unitHalf.finalTotal, 450.0);
      expect(unitHalf.effectiveUnitPrice, 900.0);

      final totalHalf = PriceInputUtils.calculateBreakdown(
        mode: PriceInputMode.total,
        inputPrice: 500,
        quantity: 0.5,
        discountType: DiscountType.flat,
        discountValue: 50,
      )!;
      expect(totalHalf.rawUnitPrice, 1000.0);
      expect(totalHalf.finalTotal, 450.0);
      expect(totalHalf.effectiveUnitPrice, 900.0);

      final total1000Half = PriceInputUtils.calculateBreakdown(
        mode: PriceInputMode.total,
        inputPrice: 1000,
        quantity: 0.5,
      )!;
      expect(total1000Half.effectiveUnitPrice, 2000.0);

      final repeating = PriceInputUtils.calculateBreakdown(
        mode: PriceInputMode.unit,
        inputPrice: 33.3333,
        quantity: 3,
      )!;
      expect(repeating.finalTotal, 100.0);
      expect(repeating.effectiveUnitPrice, 33.3333);
    });

    testWidgets(
      'PurchaseListEditorPage shows CircularProgressIndicator (not error) on initial state and displays line total + unit rate on tiles',
      (tester) async {
        final mockGetList = MockGetPurchaseListUsecase();
        final mockGetCategories = MockGetCategoriesUsecase();
        final mockGetCatalogs = MockGetCatalogItemsUsecase();
        final mockAddItem = MockAddPurchaseItemUsecase();
        final mockUpdateItem = MockUpdatePurchaseItemUsecase();
        final mockUpdateList = MockUpdatePurchaseListUsecase();
        final mockRemoveItem = MockRemovePurchaseItemUsecase();
        final mockEventBus = MockAppEventBus();
        final controller = StreamController<AppEvent>.broadcast();
        addTearDown(controller.close);
        when(() => mockEventBus.stream).thenAnswer((_) => controller.stream);
        when(() => mockEventBus.fire(any())).thenReturn(null);

        final editorBloc = PurchaseListEditorBloc(
          getPurchaseListUsecase: mockGetList,
          getCategoriesUsecase: mockGetCategories,
          getCatalogItemsUsecase: mockGetCatalogs,
          addPurchaseItemUsecase: mockAddItem,
          updatePurchaseItemUsecase: mockUpdateItem,
          updatePurchaseListUsecase: mockUpdateList,
          removePurchaseItemUsecase: mockRemoveItem,
          eventBus: mockEventBus,
        );
        addTearDown(editorBloc.close);

        // Initial state before LoadInitialDataEvent must show loader, NOT error.
        expect(editorBloc.state, isA<PurchaseListEditorInitialState>());
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: BlocProvider<PurchaseListEditorBloc>.value(
              value: editorBloc,
              child: const PurchaseListEditorPage(listId: 10),
            ),
          ),
        );
        await tester.pump();

        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        expect(find.byIcon(Icons.error_outline_rounded), findsNothing);
        expect(
          find.text('Failed to load shopping list. Please try again.'),
          findsNothing,
        );

        // Now load a multi-qty priced item and verify line total + unit rate render.
        const item = PurchaseItem(
          id: 1,
          listId: 10,
          catalogId: 50,
          customName: 'Mustard Oil',
          quantity: 5,
          unitPrice: 100.0,
          isPurchased: false,
        );
        const list = PurchaseList(
          id: 10,
          name: 'Dec',
          currencySymbol: '৳',
          isCompleted: false,
          purchaseItems: [item],
        );

        when(() => mockGetList.byId(10))
            .thenAnswer((_) async => const Right(list));
        when(() => mockGetCategories())
            .thenAnswer((_) async => const Right(<Category>[]));
        when(() => mockGetCatalogs()).thenAnswer(
          (_) async => const Right([
            CatalogItem(id: 50, name: 'Mustard Oil', defaultUnit: 'L'),
          ]),
        );

        editorBloc.add(const LoadInitialDataEvent(id: 10));
        await tester.pumpAndSettle();

        expect(find.text('৳500.00'), findsOneWidget);
        expect(find.text('• ৳100.00 / L'), findsOneWidget);
      },
    );

    testWidgets(
      'QuantityUpdateBottomSheet supports single-input Unit/Total toggle, fractional inputs, and collapsible discount without fraction chip row',
      (tester) async {
        PurchaseItem? updated;
        const item = PurchaseItem(
          id: 1,
          listId: 10,
          customName: 'Mustard Oil',
          quantity: 1.0,
          isPurchased: false,
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: Builder(
                builder: (context) => ElevatedButton(
                  onPressed: () {
                    QuantityUpdateBottomSheet.show(
                      context,
                      item: item,
                      currencySymbol: '৳',
                      unit: 'L',
                      onUpdate: (next) => updated = next,
                    );
                  },
                  child: const Text('Edit Oil'),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Edit Oil'));
        await tester.pumpAndSettle();

        // Fraction chips (¼, ½, ¾) are not shown
        expect(find.text('¼'), findsNothing);
        expect(find.text('½'), findsNothing);
        expect(find.text('¾'), findsNothing);

        // Type fractional quantity 0.5 into Quantity (L)
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Quantity (L)'),
          '0.5',
        );
        await tester.pumpAndSettle();

        // In Unit Price mode, enter 1000 -> Total multiplies to ৳500.00
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Unit Price (৳ / L)'),
          '1000',
        );
        await tester.pumpAndSettle();
        expect(find.text('Total'), findsOneWidget);
        expect(find.text('৳500.00'), findsOneWidget);
        expect(find.text('0.5 L × ৳1,000.00 / L'), findsOneWidget);

        // Switch to Total Price mode -> converts to 500 and displays Per L ৳1,000.00 / L
        await tester.tap(find.text('Total Price'));
        await tester.pumpAndSettle();
        final totalField = tester.widget<TextFormField>(
          find.widgetWithText(TextFormField, 'Total Price (৳)'),
        );
        expect(totalField.controller?.text, '500');
        expect(find.text('Per L'), findsOneWidget);
        expect(find.text('৳1,000.00 / L'), findsOneWidget);

        // Enter 1000 in Total Price for 0.5 L -> Per L = ৳2,000.00 / L
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Total Price (৳)'),
          '1000',
        );
        await tester.pumpAndSettle();
        expect(find.text('৳2,000.00 / L'), findsOneWidget);

        // Expand discount, switch to %, and enter 10% -> final 900, Per L = ৳1,800.00 / L
        await tester.tap(find.text('Add Discount'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('%'));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Discount (%)'),
          '10',
        );
        await tester.pumpAndSettle();
        expect(find.text('৳1,800.00 / L'), findsOneWidget);
        expect(
          find.text('Total: ৳900.00 for 0.5 L (after −৳100.00 off)'),
          findsOneWidget,
        );

        await tester.tap(find.text('Update'));
        await tester.pumpAndSettle();

        expect(updated, isNotNull);
        expect(updated!.quantity, 0.5);
        expect(updated!.unitPrice, 1800.0);
      },
    );

    testWidgets(
      'QuantityUpdateBottomSheet preserves 4-decimal repeating precision on reopen and supports sub-0.25 & slash-fraction quantities',
      (tester) async {
        PurchaseItem? updated;
        const repeatingItem = PurchaseItem(
          id: 2,
          listId: 10,
          customName: 'Saffron',
          quantity: 3.0,
          unitPrice: 33.3333,
          isPurchased: false,
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: Builder(
                builder: (context) => ElevatedButton(
                  onPressed: () {
                    QuantityUpdateBottomSheet.show(
                      context,
                      item: repeatingItem,
                      currencySymbol: '৳',
                      unit: 'pcs',
                      onUpdate: (next) => updated = next,
                    );
                  },
                  child: const Text('Edit Saffron'),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Edit Saffron'));
        await tester.pumpAndSettle();

        final unitField = tester.widget<TextFormField>(
          find.widgetWithText(TextFormField, 'Unit Price (৳ / pcs)'),
        );
        expect(unitField.controller?.text, '33.33');
        expect(find.text('৳100.00'), findsOneWidget);

        // Edit only note and save -> exact 33.3333 unitPrice preserved
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Note (Optional)'),
          'Premium grade',
        );
        await tester.tap(find.text('Update'));
        await tester.pumpAndSettle();

        expect(updated, isNotNull);
        expect(updated!.unitPrice, 33.3333);
        expect(updated!.note, 'Premium grade');

        // Reopen, enter sub-0.25 quantity (0.125), switch to Total Price, enter 50 -> unitPrice 400
        await tester.tap(find.text('Edit Saffron'));
        await tester.pumpAndSettle();

        await tester.enterText(
          find.widgetWithText(TextFormField, 'Quantity (pcs)'),
          '0.125',
        );
        await tester.tap(find.text('Total Price'));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Total Price (৳)'),
          '50',
        );
        await tester.tap(find.text('Update'));
        await tester.pumpAndSettle();

        expect(updated!.quantity, 0.125);
        expect(updated!.unitPrice, 400.0);
      },
    );

    testWidgets(
      'PurchaseListCard uses single-surface layout without nested bordered tiles and fits 360px viewport cleanly',
      (tester) async {
        tester.view.physicalSize = const Size(360, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final mockGetSettings = MockGetUserSettingsUsecase();
        final mockUpdateCurrency = MockUpdateDefaultCurrencyUsecase();
        when(() => mockGetSettings())
            .thenAnswer((_) async => Right(UserSettings.defaults()));
        final settingsService = UserSettingsService(
          getUserSettingsUsecase: mockGetSettings,
          updateDefaultCurrencyUsecase: mockUpdateCurrency,
        );
        await settingsService.initialize();
        sl.registerSingleton<UserSettingsService>(settingsService);

        const budgetedList = PurchaseList(
          id: 1,
          name: 'dec',
          budget: 5500.0,
          currencySymbol: '৳',
          isCompleted: false,
          note: 'Buy fresh mustard oil and lentils',
          purchaseItems: [
            PurchaseItem(
              id: 1,
              listId: 1,
              customName: 'Mustard Oil',
              quantity: 5,
              unitPrice: 530,
              isPurchased: true,
            ),
            PurchaseItem(
              id: 2,
              listId: 1,
              customName: 'Lentils',
              quantity: 2,
              unitPrice: 150,
              isPurchased: false,
            ),
          ],
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: const Scaffold(
              body: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  children: [
                    PurchaseListCard(purchaseList: budgetedList),
                    SizedBox(height: 12),
                    PurchaseListCard(
                      purchaseList: PurchaseList(
                        id: 2,
                        name: 'Quick Run',
                        currencySymbol: '৳',
                        isCompleted: false,
                        purchaseItems: [],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        // 2 bars on budgeted card + 1 items bar on non-budgeted card
        expect(find.byType(AppProgressBar), findsNWidgets(3));
        expect(find.text('৳2,650.00'), findsOneWidget);
        expect(find.text('of ৳5,500.00'), findsOneWidget);
        expect(find.text('48% used'), findsOneWidget);
        expect(find.text('1/2'), findsOneWidget);
        expect(find.text('No budget set'), findsOneWidget);
      },
    );

    testWidgets(
      'AddItemBottomSheet highlights search-matched category beside selected chip without auto-selecting it',
      (tester) async {
        final mockGetList = MockGetPurchaseListUsecase();
        final mockGetCategories = MockGetCategoriesUsecase();
        final mockGetCatalogs = MockGetCatalogItemsUsecase();
        final mockAddItem = MockAddPurchaseItemUsecase();
        final mockUpdateItem = MockUpdatePurchaseItemUsecase();
        final mockUpdateList = MockUpdatePurchaseListUsecase();
        final mockRemoveItem = MockRemovePurchaseItemUsecase();
        final mockEventBus = MockAppEventBus();
        final controller = StreamController<AppEvent>.broadcast();
        addTearDown(controller.close);
        when(() => mockEventBus.stream).thenAnswer((_) => controller.stream);

        const list = PurchaseList(id: 1, name: 'Dec', purchaseItems: []);
        const dairy = Category(id: 1, name: 'Dairy');
        const bakery = Category(id: 2, name: 'Bakery');
        const oils = Category(id: 3, name: 'Lentils & Oil');
        const catalogs = [
          CatalogItem(id: 10, name: 'Milk', defaultUnit: 'L', category: dairy),
          CatalogItem(
            id: 11,
            name: 'Bread',
            defaultUnit: 'loaf',
            category: bakery,
          ),
          CatalogItem(
            id: 12,
            name: 'Mustard Oil',
            defaultUnit: 'L',
            category: oils,
          ),
        ];

        when(() => mockGetList.byId(1))
            .thenAnswer((_) async => const Right(list));
        when(() => mockGetCategories())
            .thenAnswer((_) async => const Right([dairy, bakery, oils]));
        when(() => mockGetCatalogs())
            .thenAnswer((_) async => const Right(catalogs));

        final editorBloc = PurchaseListEditorBloc(
          getPurchaseListUsecase: mockGetList,
          getCategoriesUsecase: mockGetCategories,
          getCatalogItemsUsecase: mockGetCatalogs,
          addPurchaseItemUsecase: mockAddItem,
          updatePurchaseItemUsecase: mockUpdateItem,
          updatePurchaseListUsecase: mockUpdateList,
          removePurchaseItemUsecase: mockRemoveItem,
          eventBus: mockEventBus,
        )..add(const LoadInitialDataEvent(id: 1));
        addTearDown(editorBloc.close);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: BlocProvider<PurchaseListEditorBloc>.value(
              value: editorBloc,
              child: Scaffold(
                body: Builder(
                  builder: (context) => ElevatedButton(
                    onPressed: () =>
                        AddItemBottomSheet.show(context, listId: 1),
                    child: const Text('Add Items'),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Add Items'));
        await tester.pumpAndSettle();

        // Select 'Dairy' first
        await tester.tap(find.widgetWithText(FilterChip, 'Dairy'));
        await tester.pumpAndSettle();

        // Now search for 'mustard' — 'Dairy' must stay selected, 'Lentils & Oil' must be highlighted right beside it
        await tester.enterText(
          find.descendant(
            of: find.byType(AddItemBottomSheet),
            matching: find.byType(TextField),
          ),
          'mustard',
        );
        await tester.pumpAndSettle();

        final chips = tester
            .widgetList<FilterChip>(
              find.descendant(
                of: find.byType(AddItemBottomSheet),
                matching: find.byType(FilterChip),
              ),
            )
            .toList();
        expect((chips[0].label as Text).data, 'All');
        expect((chips[1].label as Text).data, 'Dairy');
        expect(chips[1].selected, isTrue);
        expect((chips[2].label as Text).data, 'Lentils & Oil');
        expect(chips[2].selected, isFalse);
        expect(chips[2].side?.width, 1.75);

        // User sees empty guidance because Dairy has no mustard, then taps highlighted Lentils & Oil
        expect(
          find.textContaining('Tap a highlighted category above or All'),
          findsOneWidget,
        );
        await tester.tap(find.widgetWithText(FilterChip, 'Lentils & Oil'));
        await tester.pumpAndSettle();

        expect(find.text('Mustard Oil'), findsOneWidget);
      },
    );

    testWidgets(
      'PurchaseListFormBottomSheet preserves existing currency symbol on edit',
      (tester) async {
        final mockGetList = MockGetPurchaseListUsecase();
        final mockAddList = MockAddPurchaseListUsecase();
        final mockRemoveList = MockRemovePurchaseListUsecase();
        final mockUpdateList = MockUpdatePurchaseListUsecase();
        final mockEventBus = MockAppEventBus();
        final controller = StreamController<AppEvent>.broadcast();
        addTearDown(controller.close);
        when(() => mockEventBus.stream).thenAnswer((_) => controller.stream);
        when(() => mockEventBus.fire(any())).thenReturn(null);

        final mockGetSettings = MockGetUserSettingsUsecase();
        final mockUpdateCurrency = MockUpdateDefaultCurrencyUsecase();
        when(() => mockGetSettings()).thenAnswer(
          (_) async =>
              Right(UserSettings.defaults().copyWith(defaultCurrency: '€')),
        );
        final settingsService = UserSettingsService(
          getUserSettingsUsecase: mockGetSettings,
          updateDefaultCurrencyUsecase: mockUpdateCurrency,
        );
        await settingsService.initialize();
        sl.registerSingleton<UserSettingsService>(settingsService);

        when(() => mockGetList()).thenAnswer((_) async => const Right([]));
        when(() => mockUpdateList(any())).thenAnswer(
          (inv) async => Right(inv.positionalArguments.first as PurchaseList),
        );

        final bloc = PurchaseListBloc(
          getAllPurchaseListUseCase: mockGetList,
          addPurchaseListUsecase: mockAddList,
          removePurchaseListUsecase: mockRemoveList,
          updatePurchaseListUsecase: mockUpdateList,
          eventBus: mockEventBus,
        );
        addTearDown(bloc.close);

        const existing = PurchaseList(
          id: 5,
          name: 'Dhaka Trip',
          currencySymbol: '৳',
          budget: 500,
          isCompleted: false,
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: BlocProvider<PurchaseListBloc>.value(
              value: bloc,
              child: Scaffold(
                body: Builder(
                  builder: (context) => ElevatedButton(
                    onPressed: () =>
                        PurchaseListFormBottomSheet.showEdit(context, existing),
                    child: const Text('Edit List'),
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Edit List'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('SAVE'));
        await tester.pumpAndSettle();

        final captured =
            verify(() => mockUpdateList(captureAny())).captured.single
                as PurchaseList;
        expect(captured.currencySymbol, '৳');
      },
    );
  });

  group('Unit conversion in QuantityUpdateBottomSheet & Editor', () {
    test('PurchaseItem.copyWith sets and clears unit flag cleanly', () {
      const item = PurchaseItem(
        id: 1,
        listId: 10,
        customName: 'Sugar',
        quantity: 500,
        unit: 'g',
        isPurchased: false,
      );
      final updated = item.copyWith(unit: 'kg');
      expect(updated.unit, 'kg');
      final cleared = updated.copyWith(clearUnit: true);
      expect(cleared.unit, isNull);
    });

    test('QuantityStepUtils handles g/ml 100-stepping, oz 1-stepping, and 0.001..999999 bounds', () {
      expect(QuantityStepUtils.minQuantity, 0.001);
      expect(QuantityStepUtils.maxQuantity, 999999.0);
      expect(QuantityStepUtils.isSmallBulkUnit('g'), isTrue);
      expect(QuantityStepUtils.isSmallBulkUnit('ml'), isTrue);
      expect(QuantityStepUtils.isSmallBulkUnit('gram'), isTrue);
      expect(QuantityStepUtils.isSmallBulkUnit('kg'), isFalse);

      expect(QuantityStepUtils.stepForUnit('g'), 100.0);
      expect(QuantityStepUtils.stepperMinForUnit('g'), 50.0);
      expect(QuantityStepUtils.increment(50, 'g'), 100.0);
      expect(QuantityStepUtils.increment(100, 'g'), 200.0);
      expect(QuantityStepUtils.decrement(200, 'g'), 100.0);
      expect(QuantityStepUtils.decrement(100, 'g'), 50.0);
      expect(QuantityStepUtils.decrement(50, 'g'), 50.0);

      expect(QuantityStepUtils.stepForUnit('oz'), 1.0);
      expect(QuantityStepUtils.stepperMinForUnit('oz'), 1.0);
      expect(QuantityStepUtils.increment(2, 'oz'), 3.0);
    });

    test('PriceInputUtils preserves 6-decimal sub-cent precision and formats cleanly', () {
      expect(PriceInputUtils.unitPriceFromTotal(5, 1000), 0.005);
      expect(PriceInputUtils.formatDisplayInput(0.005), '0.005');
      expect(PriceInputUtils.formatDisplayInput(0.12), '0.12');

      final fmt = NumberFormat.currency(symbol: '৳', decimalDigits: 2);
      expect(PriceInputUtils.formatUnitPrice(0.005, '৳', fmt), '৳0.005');
      expect(PriceInputUtils.formatUnitPrice(120.0, '৳', fmt), '৳120.00');
    });

    testWidgets(
      'QuantityUpdateBottomSheet converts 1 kg @ 120/kg -> 1000 g @ 0.12/g and saves unit',
      (tester) async {
        PurchaseItem? updated;
        const item = PurchaseItem(
          id: 1,
          listId: 10,
          catalogId: 4,
          customName: 'Miniket Rice',
          quantity: 1.0,
          unitPrice: 120.0,
          isPurchased: false,
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: Builder(
                builder: (context) => ElevatedButton(
                  onPressed: () {
                    QuantityUpdateBottomSheet.show(
                      context,
                      item: item,
                      currencySymbol: '৳',
                      unit: 'kg',
                      onUpdate: (next) => updated = next,
                    );
                  },
                  child: const Text('Open Sheet'),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Open Sheet'));
        await tester.pumpAndSettle();

        expect(find.byType(UnitSelectorChips), findsOneWidget);
        expect(find.widgetWithText(ChoiceChip, 'kg'), findsOneWidget);
        expect(find.widgetWithText(ChoiceChip, 'g'), findsOneWidget);
        expect(find.widgetWithText(ChoiceChip, 'lb'), findsOneWidget);
        expect(find.widgetWithText(ChoiceChip, 'oz'), findsOneWidget);

        // Tap 'g' chip
        await tester.tap(find.widgetWithText(ChoiceChip, 'g'));
        await tester.pumpAndSettle();

        expect(
          find.widgetWithText(TextFormField, 'Quantity (g)'),
          findsOneWidget,
        );
        final qtyField = tester.widget<TextFormField>(
          find.widgetWithText(TextFormField, 'Quantity (g)'),
        );
        expect(qtyField.controller?.text, '1000');

        final priceField = tester.widget<TextFormField>(
          find.widgetWithText(TextFormField, 'Unit Price (৳ / g)'),
        );
        expect(priceField.controller?.text, '0.12');
        expect(find.text('Converted from 1 kg'), findsOneWidget);
        expect(find.text('৳120.00'), findsOneWidget);
        expect(find.text('Previous Unit Price: ৳0.12'), findsOneWidget);

        // Stepper + increments by 100 g -> 1100 g
        await tester.tap(find.byTooltip('Increase by 100 g'));
        await tester.pumpAndSettle();
        expect(qtyField.controller?.text, '1100');

        await tester.tap(find.text('Update'));
        await tester.pumpAndSettle();

        expect(updated, isNotNull);
        expect(updated!.quantity, 1100.0);
        expect(updated!.unit, 'g');
        expect(updated!.unitPrice, 0.12);
      },
    );

    testWidgets(
      'QuantityUpdateBottomSheet keeps total fixed in Total Price mode and preserves exact values on kg -> lb -> kg round-trip',
      (tester) async {
        PurchaseItem? updated;
        const item = PurchaseItem(
          id: 2,
          listId: 10,
          customName: 'Sugar',
          quantity: 1.0,
          unitPrice: 120.0,
          isPurchased: false,
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: Builder(
                builder: (context) => ElevatedButton(
                  onPressed: () {
                    QuantityUpdateBottomSheet.show(
                      context,
                      item: item,
                      currencySymbol: '৳',
                      unit: 'kg',
                      onUpdate: (next) => updated = next,
                    );
                  },
                  child: const Text('Open Sheet'),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Open Sheet'));
        await tester.pumpAndSettle();

        // Round-trip kg -> lb -> kg preserves exact 1 and 120
        await tester.tap(find.widgetWithText(ChoiceChip, 'lb'));
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(ChoiceChip, 'kg'));
        await tester.pumpAndSettle();

        final qtyField = tester.widget<TextFormField>(
          find.widgetWithText(TextFormField, 'Quantity (kg)'),
        );
        final unitPriceField = tester.widget<TextFormField>(
          find.widgetWithText(TextFormField, 'Unit Price (৳ / kg)'),
        );
        expect(qtyField.controller?.text, '1');
        expect(unitPriceField.controller?.text, '120');

        // Switch to Total Price mode, enter 60, then switch kg -> g
        await tester.tap(find.text('Total Price'));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Total Price (৳)'),
          '60',
        );
        await tester.pumpAndSettle();

        await tester.tap(find.widgetWithText(ChoiceChip, 'g'));
        await tester.pumpAndSettle();

        final totalField = tester.widget<TextFormField>(
          find.widgetWithText(TextFormField, 'Total Price (৳)'),
        );
        expect(totalField.controller?.text, '60');
        expect(find.text('Per g'), findsOneWidget);
        expect(find.text('৳0.06 / g'), findsOneWidget);

        await tester.tap(find.text('Update'));
        await tester.pumpAndSettle();

        expect(updated, isNotNull);
        expect(updated!.quantity, 1000.0);
        expect(updated!.unit, 'g');
        expect(updated!.unitPrice, 0.06);
      },
    );

    testWidgets(
      'QuantityUpdateBottomSheet hides unit chips for non-convertible and unitless items',
      (tester) async {
        const packItem = PurchaseItem(
          id: 3,
          listId: 10,
          customName: 'Oats',
          quantity: 2.0,
          isPurchased: false,
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: Column(
                children: [
                  Builder(
                    builder: (context) => ElevatedButton(
                      onPressed: () {
                        QuantityUpdateBottomSheet.show(
                          context,
                          item: packItem,
                          currencySymbol: '৳',
                          unit: 'pack',
                          onUpdate: (_) {},
                        );
                      },
                      child: const Text('Open Pack'),
                    ),
                  ),
                  Builder(
                    builder: (context) => ElevatedButton(
                      onPressed: () {
                        QuantityUpdateBottomSheet.show(
                          context,
                          item: packItem,
                          currencySymbol: '৳',
                          unit: null,
                          onUpdate: (_) {},
                        );
                      },
                      child: const Text('Open Unitless'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );

        await tester.tap(find.text('Open Pack'));
        await tester.pumpAndSettle();
        expect(find.byType(UnitSelectorChips), findsNothing);
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Open Unitless'));
        await tester.pumpAndSettle();
        expect(find.byType(UnitSelectorChips), findsNothing);
      },
    );

    testWidgets(
      'PurchaseListEditorPage displays saved item.unit instead of catalog defaultUnit and preserves unit on undo',
      (tester) async {
        final mockGetList = MockGetPurchaseListUsecase();
        final mockUpdateList = MockUpdatePurchaseListUsecase();
        final mockAddItem = MockAddPurchaseItemUsecase();
        final mockUpdateItem = MockUpdatePurchaseItemUsecase();
        final mockRemoveItem = MockRemovePurchaseItemUsecase();
        final mockGetCatalog = MockGetCatalogItemsUsecase();
        final mockGetCategories = MockGetCategoriesUsecase();
        final mockEventBus = MockAppEventBus();
        final controller = StreamController<AppEvent>.broadcast();
        addTearDown(controller.close);
        when(() => mockEventBus.stream).thenAnswer((_) => controller.stream);
        when(() => mockEventBus.fire(any())).thenReturn(null);

        const catalogRice = CatalogItem(
          id: 9,
          name: 'Miniket Rice',
          defaultUnit: 'kg',
        );
        const item = PurchaseItem(
          id: 1,
          listId: 1,
          catalogId: 9,
          customName: 'Miniket Rice',
          quantity: 500,
          unit: 'g',
          unitPrice: 0.12,
          isPurchased: false,
        );
        const list = PurchaseList(
          id: 1,
          name: 'Weekly',
          currencySymbol: '৳',
          isCompleted: false,
          purchaseItems: [item],
        );

        when(() => mockGetList.byId(1))
            .thenAnswer((_) async => const Right(list));
        when(() => mockGetCatalog())
            .thenAnswer((_) async => const Right([catalogRice]));
        when(() => mockGetCategories())
            .thenAnswer((_) async => const Right([]));
        when(() => mockRemoveItem(1))
            .thenAnswer((_) async => const Right(null));
        when(() => mockAddItem(any())).thenAnswer(
          (inv) async => Right(inv.positionalArguments.first as PurchaseItem),
        );

        final editorBloc = PurchaseListEditorBloc(
          getPurchaseListUsecase: mockGetList,
          getCategoriesUsecase: mockGetCategories,
          getCatalogItemsUsecase: mockGetCatalog,
          addPurchaseItemUsecase: mockAddItem,
          updatePurchaseItemUsecase: mockUpdateItem,
          updatePurchaseListUsecase: mockUpdateList,
          removePurchaseItemUsecase: mockRemoveItem,
          eventBus: mockEventBus,
        )..add(const LoadInitialDataEvent(id: 1));
        addTearDown(editorBloc.close);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: BlocProvider<PurchaseListEditorBloc>.value(
              value: editorBloc,
              child: const PurchaseListEditorPage(listId: 1),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('500 g'), findsOneWidget);
        expect(find.text('• ৳0.12 / g'), findsOneWidget);

        // Swipe left to delete and tap UNDO -> verifies unit 'g' is preserved
        await tester.drag(find.text('Miniket Rice'), const Offset(-500, 0));
        await tester.pumpAndSettle();
        await tester.tap(find.text('UNDO'));
        await tester.pumpAndSettle();

        final reAdded =
            verify(() => mockAddItem(captureAny())).captured.single
                as PurchaseItem;
        expect(reAdded.unit, 'g');
        expect(reAdded.quantity, 500);
      },
    );
  });
}
