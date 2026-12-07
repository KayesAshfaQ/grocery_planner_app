import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_planner_app/config/theme/app_spacing.dart';
import 'package:grocery_planner_app/config/theme/app_theme.dart';
import 'package:grocery_planner_app/core/di/service_locator.dart';
import 'package:grocery_planner_app/core/event/app_event_bus.dart';
import 'package:grocery_planner_app/features/catalog/presentation/widgets/quick_add_to_list_bottom_sheet.dart';
import 'package:grocery_planner_app/features/purchase_list/domain/usecases/add_purchase_item_usecase.dart';
import 'package:grocery_planner_app/features/purchase_list/domain/usecases/add_purchase_list_usecase.dart';
import 'package:grocery_planner_app/features/purchase_list/domain/usecases/get_purchase_list_usecase.dart';
import 'package:grocery_planner_app/features/purchase_list/domain/usecases/update_purchase_item_usecase.dart';
import 'package:grocery_planner_app/features/purchase_list/domain/usecases/update_purchase_list_usecase.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/catalog_item.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/purchase_item.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/purchase_list.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/shopping_list_picker_bottom_sheet.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class MockGetPurchaseListUsecase extends Mock
    implements GetPurchaseListUsecase {}

class MockAddPurchaseItemUsecase extends Mock
    implements AddPurchaseItemUsecase {}

class MockUpdatePurchaseItemUsecase extends Mock
    implements UpdatePurchaseItemUsecase {}

class MockAddPurchaseListUsecase extends Mock
    implements AddPurchaseListUsecase {}

class MockUpdatePurchaseListUsecase extends Mock
    implements UpdatePurchaseListUsecase {}

class MockAppEventBus extends Mock implements AppEventBus {}

class FakePurchaseItem extends Fake implements PurchaseItem {}

class FakePurchaseList extends Fake implements PurchaseList {}

class FakeAppEvent extends Fake implements AppEvent {}

void main() {
  setUpAll(() {
    registerFallbackValue(FakePurchaseItem());
    registerFallbackValue(FakePurchaseList());
    registerFallbackValue(FakeAppEvent());
  });

  tearDown(() async {
    await sl.reset();
  });

  testWidgets(
    'QuickAddToListBottomSheet merges duplicate catalog item instead of creating duplicate row',
    (tester) async {
      final mockGetLists = MockGetPurchaseListUsecase();
      final mockAddItem = MockAddPurchaseItemUsecase();
      final mockUpdateItem = MockUpdatePurchaseItemUsecase();
      final mockUpdateList = MockUpdatePurchaseListUsecase();
      final mockEventBus = MockAppEventBus();
      when(() => mockEventBus.fire(any())).thenReturn(null);

      sl.registerSingleton<GetPurchaseListUsecase>(mockGetLists);
      sl.registerSingleton<AddPurchaseItemUsecase>(mockAddItem);
      sl.registerSingleton<UpdatePurchaseItemUsecase>(mockUpdateItem);
      sl.registerSingleton<UpdatePurchaseListUsecase>(mockUpdateList);
      sl.registerSingleton<AppEventBus>(mockEventBus);

      const catalogItem = CatalogItem(id: 7, name: 'Rice', defaultUnit: 'kg');
      const existingPurchaseItem = PurchaseItem(
        id: 21,
        listId: 10,
        catalogId: 7,
        customName: 'Rice',
        quantity: 2.0,
        unitPrice: 80.0,
        isPurchased: false,
      );
      const list = PurchaseList(
        id: 10,
        name: 'Weekly',
        currencySymbol: '৳',
        isCompleted: false,
        purchaseItems: [existingPurchaseItem],
      );

      when(() => mockGetLists()).thenAnswer((_) async => const Right([list]));
      when(() => mockUpdateItem(any())).thenAnswer(
        (inv) async => Right(inv.positionalArguments.first as PurchaseItem),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () =>
                    QuickAddToListBottomSheet.show(context, catalogItem),
                child: const Text('Quick Add'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Quick Add'));
      await tester.pumpAndSettle();

      expect(
        find.text('Already in list (qty: 2 kg) — will increase to 3 kg'),
        findsOneWidget,
      );
      expect(find.text('Update Quantity'), findsOneWidget);

      await tester.tap(find.text('Update Quantity'));
      await tester.pumpAndSettle();

      final updated =
          verify(() => mockUpdateItem(captureAny())).captured.single
              as PurchaseItem;
      expect(updated.id, 21);
      expect(updated.quantity, 3.0);
      verifyNever(() => mockAddItem(any()));
    },
  );

  testWidgets(
    'QuickAddToListBottomSheet shows inline Create List & Add when no lists exist',
    (tester) async {
      final mockGetLists = MockGetPurchaseListUsecase();
      final mockAddList = MockAddPurchaseListUsecase();
      final mockAddItem = MockAddPurchaseItemUsecase();
      final mockEventBus = MockAppEventBus();
      when(() => mockEventBus.fire(any())).thenReturn(null);

      sl.registerSingleton<GetPurchaseListUsecase>(mockGetLists);
      sl.registerSingleton<AddPurchaseListUsecase>(mockAddList);
      sl.registerSingleton<AddPurchaseItemUsecase>(mockAddItem);
      sl.registerSingleton<AppEventBus>(mockEventBus);

      const catalogItem = CatalogItem(id: 9, name: 'Milk', defaultUnit: 'L');

      when(() => mockGetLists()).thenAnswer((_) async => const Right([]));
      when(() => mockAddList(any())).thenAnswer(
        (inv) async => Right(
          (inv.positionalArguments.first as PurchaseList).copyWith(id: 99),
        ),
      );
      when(() => mockAddItem(any())).thenAnswer(
        (inv) async => Right(
          (inv.positionalArguments.first as PurchaseItem).copyWith(id: 101),
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () =>
                    QuickAddToListBottomSheet.show(context, catalogItem),
                child: const Text('Quick Add'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Quick Add'));
      await tester.pumpAndSettle();

      expect(find.text('Create List & Add'), findsOneWidget);
      await tester.enterText(
        find.widgetWithText(TextField, 'New List Name'),
        'Friday Market',
      );
      await tester.tap(find.text('Create List & Add'));
      await tester.pumpAndSettle();

      final createdList =
          verify(() => mockAddList(captureAny())).captured.single
              as PurchaseList;
      expect(createdList.name, 'Friday Market');

      final addedItem =
          verify(() => mockAddItem(captureAny())).captured.single
              as PurchaseItem;
      expect(addedItem.listId, 99);
      expect(addedItem.catalogId, 9);
    },
  );

  testWidgets(
    'QuickAddToListBottomSheet supports editable fractional quantity, Total Price toggle, and discount on 360px viewport',
    (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final mockGetLists = MockGetPurchaseListUsecase();
      final mockAddItem = MockAddPurchaseItemUsecase();
      final mockEventBus = MockAppEventBus();
      when(() => mockEventBus.fire(any())).thenReturn(null);

      sl.registerSingleton<GetPurchaseListUsecase>(mockGetLists);
      sl.registerSingleton<AddPurchaseItemUsecase>(mockAddItem);
      sl.registerSingleton<AppEventBus>(mockEventBus);

      const catalogItem = CatalogItem(
        id: 15,
        name: 'Mustard Oil',
        defaultUnit: 'L',
      );
      const list = PurchaseList(
        id: 10,
        name: 'Weekly',
        currencySymbol: '৳',
        isCompleted: false,
        purchaseItems: [],
      );

      when(() => mockGetLists()).thenAnswer((_) async => const Right([list]));
      when(() => mockAddItem(any())).thenAnswer(
        (inv) async => Right(
          (inv.positionalArguments.first as PurchaseItem).copyWith(id: 55),
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () =>
                    QuickAddToListBottomSheet.show(context, catalogItem),
                child: const Text('Quick Add'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Quick Add'));
      await tester.pumpAndSettle();

      expect(find.text('½'), findsNothing);

      // Type fractional quantity 0.5 into Quantity (L)
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Quantity (L)'),
        '0.5',
      );
      await tester.pumpAndSettle();

      // Switch to Total Price mode and enter 150
      await tester.tap(find.text('Total Price'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Total Price (৳)'),
        '150',
      );
      await tester.pumpAndSettle();

      expect(find.text('Per L'), findsOneWidget);
      expect(find.text('৳300.00 / L'), findsOneWidget);

      // Expand discount and enter flat ৳15 -> final 135, Per L = ৳270.00 / L
      await tester.tap(find.text('Add Discount'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Discount (৳)'),
        '15',
      );
      await tester.pumpAndSettle();

      expect(find.text('৳270.00 / L'), findsOneWidget);
      expect(
        find.text('Total: ৳135.00 for 0.5 L (after −৳15.00 off)'),
        findsOneWidget,
      );

      await tester.tap(find.text('Add to List'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      final added =
          verify(() => mockAddItem(captureAny())).captured.single
              as PurchaseItem;
      expect(added.quantity, 0.5);
      expect(added.unitPrice, 270.0);
    },
  );

  testWidgets(
    'QuickAddToListBottomSheet converts unit chips and merges cross-unit duplicates accurately',
    (tester) async {
      tester.view.physicalSize = const Size(1200, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final mockGetLists = MockGetPurchaseListUsecase();
      final mockUpdateItem = MockUpdatePurchaseItemUsecase();
      final mockUpdateList = MockUpdatePurchaseListUsecase();
      final mockEventBus = MockAppEventBus();
      when(() => mockEventBus.fire(any())).thenReturn(null);

      sl.registerSingleton<GetPurchaseListUsecase>(mockGetLists);
      sl.registerSingleton<UpdatePurchaseItemUsecase>(mockUpdateItem);
      sl.registerSingleton<UpdatePurchaseListUsecase>(mockUpdateList);
      sl.registerSingleton<AppEventBus>(mockEventBus);

      const catalogItem = CatalogItem(id: 7, name: 'Rice', defaultUnit: 'kg');
      const existingPurchaseItem = PurchaseItem(
        id: 21,
        listId: 10,
        catalogId: 7,
        customName: 'Rice',
        quantity: 1.0,
        unitPrice: 120.0,
        isPurchased: false,
      );
      const list = PurchaseList(
        id: 10,
        name: 'Weekly',
        currencySymbol: '৳',
        isCompleted: false,
        purchaseItems: [existingPurchaseItem],
      );

      when(() => mockGetLists()).thenAnswer((_) async => const Right([list]));
      when(() => mockUpdateItem(any())).thenAnswer(
        (inv) async => Right(inv.positionalArguments.first as PurchaseItem),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () =>
                    QuickAddToListBottomSheet.show(context, catalogItem),
                child: const Text('Quick Add'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Quick Add'));
      await tester.pumpAndSettle();

      // Switch QuickAdd unit from kg -> g (1 kg -> 1000 g) and enter 500 g
      await tester.tap(find.widgetWithText(ChoiceChip, 'g'));
      await tester.pumpAndSettle();

      final qtyField = tester.widget<TextFormField>(
        find.widgetWithText(TextFormField, 'Quantity (g)'),
      );
      expect(qtyField.controller?.text, '1000');

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Quantity (g)'),
        '500',
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Already in list (qty: 1 kg) — will increase to 1500 g'),
        findsOneWidget,
      );

      await tester.tap(find.text('Update Quantity'));
      await tester.pumpAndSettle();

      final updated =
          verify(() => mockUpdateItem(captureAny())).captured.single
              as PurchaseItem;
      expect(updated.quantity, 1500.0);
      expect(updated.unit, 'g');
      expect(updated.unitPrice, 0.12);
    },
  );

  testWidgets(
    'QuickAddToListBottomSheet applies top scroll clearance so Target Shopping List floating label is not clipped',
    (tester) async {
      final mockGetLists = MockGetPurchaseListUsecase();
      sl.registerSingleton<GetPurchaseListUsecase>(mockGetLists);

      const catalogItem = CatalogItem(id: 1, name: 'Apples', defaultUnit: 'kg');
      const list = PurchaseList(
        id: 1,
        name: 'Dec',
        currencySymbol: '\$',
        isCompleted: true,
        purchaseItems: [],
      );
      when(() => mockGetLists()).thenAnswer((_) async => const Right([list]));

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () =>
                    QuickAddToListBottomSheet.show(context, catalogItem),
                child: const Text('Quick Add'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Quick Add'));
      await tester.pumpAndSettle();

      final scrollViewFinder = find.descendant(
        of: find.byType(QuickAddToListBottomSheet),
        matching: find.byType(SingleChildScrollView),
      );
      expect(scrollViewFinder, findsOneWidget);
      final scrollView = tester.widget<SingleChildScrollView>(scrollViewFinder);
      final resolvedPadding = (scrollView.padding ?? EdgeInsets.zero).resolve(
        TextDirection.ltr,
      );
      expect(
        resolvedPadding.top,
        greaterThanOrEqualTo(AppSpacing.sheetTopClearance),
      );

      final pickerRect = tester.getRect(find.byType(ShoppingListPickerField));
      final clipRect = tester.getRect(
        find
            .ancestor(
              of: find.byType(ShoppingListPickerField),
              matching: find.byType(ClipRect),
            )
            .first,
      );
      expect(
        pickerRect.top - clipRect.top,
        greaterThanOrEqualTo(AppSpacing.sheetTopClearance),
      );
    },
  );

  testWidgets(
    'QuickAddToListBottomSheet switches target list and creates a new list inline via ShoppingListPickerBottomSheet',
    (tester) async {
      final mockGetLists = MockGetPurchaseListUsecase();
      final mockAddList = MockAddPurchaseListUsecase();
      final mockAddItem = MockAddPurchaseItemUsecase();
      final mockEventBus = MockAppEventBus();
      when(() => mockEventBus.fire(any())).thenReturn(null);

      sl.registerSingleton<GetPurchaseListUsecase>(mockGetLists);
      sl.registerSingleton<AddPurchaseListUsecase>(mockAddList);
      sl.registerSingleton<AddPurchaseItemUsecase>(mockAddItem);
      sl.registerSingleton<AppEventBus>(mockEventBus);

      const catalogItem = CatalogItem(id: 8, name: 'Bread', defaultUnit: 'pcs');
      const existingList = PurchaseList(
        id: 10,
        name: 'Weekly',
        currencySymbol: '\$',
        isCompleted: false,
        purchaseItems: [],
      );
      const secondList = PurchaseList(
        id: 11,
        name: 'Weekend',
        currencySymbol: '\$',
        isCompleted: false,
        purchaseItems: [],
      );

      when(() => mockGetLists())
          .thenAnswer((_) async => const Right([existingList, secondList]));
      when(() => mockAddList(any())).thenAnswer(
        (inv) async => Right(
          (inv.positionalArguments.first as PurchaseList).copyWith(id: 77),
        ),
      );
      when(() => mockAddItem(any())).thenAnswer(
        (inv) async => Right(
          (inv.positionalArguments.first as PurchaseItem).copyWith(id: 202),
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () =>
                    QuickAddToListBottomSheet.show(context, catalogItem),
                child: const Text('Quick Add'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Quick Add'));
      await tester.pumpAndSettle();

      // Open modern ShoppingListPickerBottomSheet and switch to Weekend
      await tester.tap(find.byType(ShoppingListPickerField));
      await tester.pumpAndSettle();
      expect(find.byType(ShoppingListPickerBottomSheet), findsOneWidget);

      await tester.tap(find.text('Weekend'));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(ShoppingListPickerField),
          matching: find.text('Weekend'),
        ),
        findsOneWidget,
      );

      // Reopen and create a new list inline
      await tester.tap(find.byType(ShoppingListPickerField));
      await tester.pumpAndSettle();
      await tester.tap(find.text('+ Create New List'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'New List Name'),
        'Bakery',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Create'));
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: find.byType(ShoppingListPickerField),
          matching: find.text('Bakery'),
        ),
        findsOneWidget,
      );

      await tester.tap(find.text('Add to List'));
      await tester.pumpAndSettle();

      final added =
          verify(() => mockAddItem(captureAny())).captured.single
              as PurchaseItem;
      expect(added.listId, 77);
    },
  );
}
