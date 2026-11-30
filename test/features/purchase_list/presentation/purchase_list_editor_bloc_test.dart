import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_planner_app/core/event/app_event_bus.dart';
import 'package:grocery_planner_app/features/catalog/domain/usecases/get_catalog_items_usecase.dart';
import 'package:grocery_planner_app/features/category/domain/usecases/get_categories_usecase.dart';
import 'package:grocery_planner_app/features/purchase_list/domain/usecases/add_purchase_item_usecase.dart';
import 'package:grocery_planner_app/features/purchase_list/domain/usecases/get_purchase_list_usecase.dart';
import 'package:grocery_planner_app/features/purchase_list/domain/usecases/remove_purchase_item_usecase.dart';
import 'package:grocery_planner_app/features/purchase_list/domain/usecases/update_purchase_item_usecase.dart';
import 'package:grocery_planner_app/features/purchase_list/domain/usecases/update_purchase_list_usecase.dart';
import 'package:grocery_planner_app/features/purchase_list/presentation/blocs/purchase_list_editor/purchase_list_editor_bloc.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/catalog_item.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/category.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/purchase_item.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/purchase_list.dart';
import 'package:mocktail/mocktail.dart';

class MockGetPurchaseListUsecase extends Mock
    implements GetPurchaseListUsecase {}

class MockGetCategoriesUsecase extends Mock implements GetCategoriesUsecase {}

class MockGetCatalogItemsUsecase extends Mock
    implements GetCatalogItemsUsecase {}

class MockAddPurchaseItemUsecase extends Mock
    implements AddPurchaseItemUsecase {}

class MockUpdatePurchaseItemUsecase extends Mock
    implements UpdatePurchaseItemUsecase {}

class MockUpdatePurchaseListUsecase extends Mock
    implements UpdatePurchaseListUsecase {}

class MockRemovePurchaseItemUsecase extends Mock
    implements RemovePurchaseItemUsecase {}

class MockAppEventBus extends Mock implements AppEventBus {}

class FakePurchaseItem extends Fake implements PurchaseItem {}

class FakePurchaseList extends Fake implements PurchaseList {}

class FakeAppEvent extends Fake implements AppEvent {}

void main() {
  late MockGetPurchaseListUsecase mockGetList;
  late MockGetCategoriesUsecase mockGetCategories;
  late MockGetCatalogItemsUsecase mockGetCatalogs;
  late MockAddPurchaseItemUsecase mockAddItem;
  late MockUpdatePurchaseItemUsecase mockUpdateItem;
  late MockUpdatePurchaseListUsecase mockUpdateList;
  late MockRemovePurchaseItemUsecase mockRemoveItem;
  late MockAppEventBus mockEventBus;
  late StreamController<AppEvent> streamController;

  const item1 = PurchaseItem(
    id: 1,
    listId: 10,
    catalogId: 100,
    customName: 'Rice',
    quantity: 2,
    isPurchased: false,
  );
  const purchaseList = PurchaseList(
    id: 10,
    name: 'Weekly',
    isCompleted: false,
    purchaseItems: [item1],
  );

  setUpAll(() {
    registerFallbackValue(FakePurchaseItem());
    registerFallbackValue(FakePurchaseList());
    registerFallbackValue(FakeAppEvent());
    registerFallbackValue(
      const UpdatePurchaseItemEvent(
        item: PurchaseItem(listId: 1, quantity: 1, isPurchased: false),
      ),
    );
  });

  setUp(() {
    mockGetList = MockGetPurchaseListUsecase();
    mockGetCategories = MockGetCategoriesUsecase();
    mockGetCatalogs = MockGetCatalogItemsUsecase();
    mockAddItem = MockAddPurchaseItemUsecase();
    mockUpdateItem = MockUpdatePurchaseItemUsecase();
    mockUpdateList = MockUpdatePurchaseListUsecase();
    mockRemoveItem = MockRemovePurchaseItemUsecase();
    mockEventBus = MockAppEventBus();
    streamController = StreamController<AppEvent>.broadcast();

    when(() => mockEventBus.stream).thenAnswer((_) => streamController.stream);
    when(() => mockEventBus.fire(any())).thenReturn(null);
  });

  tearDown(() async {
    await streamController.close();
  });

  PurchaseListEditorBloc buildBloc() => PurchaseListEditorBloc(
        getPurchaseListUsecase: mockGetList,
        getCategoriesUsecase: mockGetCategories,
        getCatalogItemsUsecase: mockGetCatalogs,
        addPurchaseItemUsecase: mockAddItem,
        updatePurchaseItemUsecase: mockUpdateItem,
        updatePurchaseListUsecase: mockUpdateList,
        removePurchaseItemUsecase: mockRemoveItem,
        eventBus: mockEventBus,
      );

  group('PurchaseListEditorBloc', () {
    blocTest<PurchaseListEditorBloc, PurchaseListEditorState>(
      'loads initial list, categories, and catalog items',
      build: () {
        when(() => mockGetList.byId(10))
            .thenAnswer((_) async => const Right(purchaseList));
        when(() => mockGetCategories())
            .thenAnswer((_) async => const Right([Category(id: 1, name: 'Grains')]));
        when(() => mockGetCatalogs())
            .thenAnswer((_) async => const Right([CatalogItem(id: 100, name: 'Rice')]));
        return buildBloc();
      },
      act: (bloc) => bloc.add(const LoadInitialDataEvent(id: 10)),
      expect: () => [
        PurchaseListEditorLoadingState(),
        const PurchaseListEditorLoadedState(
          purchaseList: purchaseList,
          categories: [Category(id: 1, name: 'Grains')],
          catalogItems: [CatalogItem(id: 100, name: 'Rice')],
        ),
      ],
    );

    blocTest<PurchaseListEditorBloc, PurchaseListEditorState>(
      'marks list completed when last item is marked purchased and awaits list update',
      seed: () => const PurchaseListEditorLoadedState(
        purchaseList: purchaseList,
        categories: [],
        catalogItems: [],
      ),
      build: () {
        final purchasedItem = item1.copyWith(isPurchased: true);
        when(() => mockUpdateItem(purchasedItem))
            .thenAnswer((_) async => Right(purchasedItem));
        when(() => mockUpdateList(any())).thenAnswer(
          (_) async => Right(purchaseList.copyWith(isCompleted: true)),
        );
        return buildBloc();
      },
      act: (bloc) => bloc.add(
        UpdatePurchaseItemEvent(item: item1.copyWith(isPurchased: true)),
      ),
      expect: () => [
        PurchaseListEditorLoadedState(
          purchaseList: purchaseList.copyWith(
            isCompleted: true,
            purchaseItems: [item1.copyWith(isPurchased: true)],
          ),
          categories: const [],
          catalogItems: const [],
        ),
      ],
      verify: (_) {
        verify(() => mockUpdateList(any())).called(1);
        verify(() => mockEventBus.fire(any<UpdatePurchaseItemEvent>()))
            .called(1);
      },
    );
  });
}
