import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_planner_app/core/error/exceptions.dart';
import 'package:grocery_planner_app/core/event/app_event_bus.dart';
import 'package:grocery_planner_app/features/catalog/domain/usecases/get_catalog_items_usecase.dart';
import 'package:grocery_planner_app/features/category/domain/usecases/get_categories_usecase.dart';
import 'package:grocery_planner_app/features/purchase_list/domain/usecases/add_purchase_item_usecase.dart';
import 'package:grocery_planner_app/features/purchase_list/domain/usecases/get_purchase_list_usecase.dart';
import 'package:grocery_planner_app/features/purchase_list/domain/usecases/remove_purchase_item_usecase.dart';
import 'package:grocery_planner_app/features/purchase_list/domain/usecases/remove_purchase_list_usecase.dart';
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

class MockRemovePurchaseListUsecase extends Mock
    implements RemovePurchaseListUsecase {}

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
  late MockRemovePurchaseListUsecase mockRemoveList;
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
    registerFallbackValue(
      const AddItemToPurchaseListEvent(
        item: PurchaseItem(listId: 1, quantity: 1, isPurchased: false),
      ),
    );
    registerFallbackValue(const AddMultipleItemsToPurchaseListEvent(items: []));
    registerFallbackValue(
      const UpdatePurchaseListMetadataEvent(list: PurchaseList()),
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
    mockRemoveList = MockRemovePurchaseListUsecase();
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
    removePurchaseListUsecase: mockRemoveList,
    eventBus: mockEventBus,
  );

  group('PurchaseListEditorBloc', () {
    blocTest<PurchaseListEditorBloc, PurchaseListEditorState>(
      'loads initial list, categories, and catalog items',
      build: () {
        when(() => mockGetList.byId(10))
            .thenAnswer((_) async => const Right(purchaseList));
        when(() => mockGetCategories()).thenAnswer(
          (_) async => const Right([Category(id: 1, name: 'Grains')]),
        );
        when(() => mockGetCatalogs()).thenAnswer(
          (_) async => const Right([CatalogItem(id: 100, name: 'Rice')]),
        );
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
          justAutoCompleted: true,
        ),
      ],
      verify: (_) {
        verify(() => mockUpdateList(any())).called(1);
        verify(() => mockEventBus.fire(any<UpdatePurchaseItemEvent>()))
            .called(1);
      },
    );

    const item2 = PurchaseItem(
      id: 2,
      listId: 10,
      catalogId: 101,
      customName: 'Milk',
      quantity: 1,
      isPurchased: false,
    );
    final twoItemList = purchaseList.copyWith(purchaseItems: [item1, item2]);

    blocTest<PurchaseListEditorBloc, PurchaseListEditorState>(
      'marking 1 of 2 items purchased keeps isCompleted false and justAutoCompleted false',
      seed: () => PurchaseListEditorLoadedState(
        purchaseList: twoItemList,
        categories: const [],
        catalogItems: const [],
      ),
      build: () {
        final purchasedItem1 = item1.copyWith(isPurchased: true);
        when(() => mockUpdateItem(purchasedItem1))
            .thenAnswer((_) async => Right(purchasedItem1));
        return buildBloc();
      },
      act: (bloc) => bloc.add(
        UpdatePurchaseItemEvent(item: item1.copyWith(isPurchased: true)),
      ),
      expect: () => [
        PurchaseListEditorLoadedState(
          purchaseList: twoItemList.copyWith(
            isCompleted: false,
            purchaseItems: [item1.copyWith(isPurchased: true), item2],
          ),
          categories: const [],
          catalogItems: const [],
          justAutoCompleted: false,
        ),
      ],
      verify: (_) {
        verifyNever(() => mockUpdateList(any()));
      },
    );

    blocTest<PurchaseListEditorBloc, PurchaseListEditorState>(
      'marking the last remaining item purchased auto-completes with justAutoCompleted true',
      seed: () => PurchaseListEditorLoadedState(
        purchaseList: twoItemList.copyWith(
          purchaseItems: [item1.copyWith(isPurchased: true), item2],
        ),
        categories: const [],
        catalogItems: const [],
      ),
      build: () {
        final purchasedItem2 = item2.copyWith(isPurchased: true);
        when(() => mockUpdateItem(purchasedItem2))
            .thenAnswer((_) async => Right(purchasedItem2));
        when(() => mockUpdateList(any())).thenAnswer(
          (_) async => Right(twoItemList.copyWith(isCompleted: true)),
        );
        return buildBloc();
      },
      act: (bloc) => bloc.add(
        UpdatePurchaseItemEvent(item: item2.copyWith(isPurchased: true)),
      ),
      expect: () => [
        PurchaseListEditorLoadedState(
          purchaseList: twoItemList.copyWith(
            isCompleted: true,
            purchaseItems: [
              item1.copyWith(isPurchased: true),
              item2.copyWith(isPurchased: true),
            ],
          ),
          categories: const [],
          catalogItems: const [],
          justAutoCompleted: true,
        ),
      ],
      verify: (_) {
        verify(() => mockUpdateList(any())).called(1);
      },
    );

    blocTest<PurchaseListEditorBloc, PurchaseListEditorState>(
      'SetPurchaseListCompletionEvent(false) reverts only list isCompleted while keeping items purchased',
      seed: () => PurchaseListEditorLoadedState(
        purchaseList: twoItemList.copyWith(
          isCompleted: true,
          purchaseItems: [
            item1.copyWith(isPurchased: true),
            item2.copyWith(isPurchased: true),
          ],
        ),
        categories: const [],
        catalogItems: const [],
        justAutoCompleted: true,
      ),
      build: () {
        when(() => mockUpdateList(any())).thenAnswer(
          (_) async => Right(
            twoItemList.copyWith(
              isCompleted: false,
              purchaseItems: [
                item1.copyWith(isPurchased: true),
                item2.copyWith(isPurchased: true),
              ],
            ),
          ),
        );
        return buildBloc();
      },
      act: (bloc) =>
          bloc.add(const SetPurchaseListCompletionEvent(isCompleted: false)),
      expect: () => [
        PurchaseListEditorLoadedState(
          purchaseList: twoItemList.copyWith(
            isCompleted: false,
            purchaseItems: [
              item1.copyWith(isPurchased: true),
              item2.copyWith(isPurchased: true),
            ],
          ),
          categories: const [],
          catalogItems: const [],
          justAutoCompleted: false,
        ),
      ],
      verify: (_) {
        verify(
          () => mockEventBus.fire(
            const SetPurchaseListCompletionEvent(isCompleted: false),
          ),
        ).called(1);
      },
    );

    blocTest<PurchaseListEditorBloc, PurchaseListEditorState>(
      'editing price after cancelling auto-complete keeps isCompleted false without re-triggering',
      seed: () => PurchaseListEditorLoadedState(
        purchaseList: purchaseList.copyWith(
          isCompleted: false,
          purchaseItems: [item1.copyWith(isPurchased: true)],
        ),
        categories: const [],
        catalogItems: const [],
      ),
      build: () {
        final repriced = item1.copyWith(isPurchased: true, unitPrice: 55.0);
        when(() => mockUpdateItem(repriced))
            .thenAnswer((_) async => Right(repriced));
        return buildBloc();
      },
      act: (bloc) => bloc.add(
        UpdatePurchaseItemEvent(
          item: item1.copyWith(isPurchased: true, unitPrice: 55.0),
        ),
      ),
      expect: () => [
        PurchaseListEditorLoadedState(
          purchaseList: purchaseList.copyWith(
            isCompleted: false,
            purchaseItems: [item1.copyWith(isPurchased: true, unitPrice: 55.0)],
          ),
          categories: const [],
          catalogItems: const [],
          justAutoCompleted: false,
        ),
      ],
      verify: (_) {
        verifyNever(() => mockUpdateList(any()));
      },
    );

    blocTest<PurchaseListEditorBloc, PurchaseListEditorState>(
      'adding an unpurchased item to a completed list resets isCompleted to false',
      seed: () => PurchaseListEditorLoadedState(
        purchaseList: purchaseList.copyWith(
          isCompleted: true,
          purchaseItems: [item1.copyWith(isPurchased: true)],
        ),
        categories: const [],
        catalogItems: const [],
      ),
      build: () {
        when(() => mockAddItem(item2))
            .thenAnswer((_) async => const Right(item2));
        when(() => mockUpdateList(any())).thenAnswer(
          (_) async => Right(
            purchaseList.copyWith(
              isCompleted: false,
              purchaseItems: [item1.copyWith(isPurchased: true), item2],
            ),
          ),
        );
        return buildBloc();
      },
      act: (bloc) => bloc.add(const AddItemToPurchaseListEvent(item: item2)),
      expect: () => [
        PurchaseListEditorLoadedState(
          purchaseList: purchaseList.copyWith(
            isCompleted: false,
            purchaseItems: [item1.copyWith(isPurchased: true), item2],
          ),
          categories: const [],
          catalogItems: const [],
          justAutoCompleted: false,
        ),
      ],
      verify: (_) {
        verify(() => mockUpdateList(any())).called(1);
        verify(() => mockEventBus.fire(any<AddItemToPurchaseListEvent>()))
            .called(1);
      },
    );

    blocTest<PurchaseListEditorBloc, PurchaseListEditorState>(
      'adding multiple unpurchased items to a completed list resets isCompleted to false',
      seed: () => PurchaseListEditorLoadedState(
        purchaseList: purchaseList.copyWith(
          isCompleted: true,
          purchaseItems: [item1.copyWith(isPurchased: true)],
        ),
        categories: const [],
        catalogItems: const [],
      ),
      build: () {
        when(() => mockAddItem.addMultiple([item2]))
            .thenAnswer((_) async => const Right([item2]));
        when(() => mockUpdateList(any())).thenAnswer(
          (_) async => Right(
            purchaseList.copyWith(
              isCompleted: false,
              purchaseItems: [item1.copyWith(isPurchased: true), item2],
            ),
          ),
        );
        return buildBloc();
      },
      act: (bloc) =>
          bloc.add(const AddMultipleItemsToPurchaseListEvent(items: [item2])),
      expect: () => [
        PurchaseListEditorLoadedState(
          purchaseList: purchaseList.copyWith(
            isCompleted: false,
            purchaseItems: [item1.copyWith(isPurchased: true), item2],
          ),
          categories: const [],
          catalogItems: const [],
          justAutoCompleted: false,
        ),
      ],
      verify: (_) {
        verify(() => mockUpdateList(any())).called(1);
        verify(
          () => mockEventBus.fire(any<AddMultipleItemsToPurchaseListEvent>()),
        ).called(1);
      },
    );

    blocTest<PurchaseListEditorBloc, PurchaseListEditorState>(
      'removing the last unpurchased item auto-completes list with justAutoCompleted true',
      seed: () => PurchaseListEditorLoadedState(
        purchaseList: twoItemList.copyWith(
          isCompleted: false,
          purchaseItems: [item1.copyWith(isPurchased: true), item2],
        ),
        categories: const [],
        catalogItems: const [],
      ),
      build: () {
        when(() => mockRemoveItem(2))
            .thenAnswer((_) async => const Right(null));
        when(() => mockUpdateList(any())).thenAnswer(
          (_) async => Right(
            purchaseList.copyWith(
              isCompleted: true,
              purchaseItems: [item1.copyWith(isPurchased: true)],
            ),
          ),
        );
        return buildBloc();
      },
      act: (bloc) => bloc.add(const RemoveItemFromPurchaseListEvent(id: 2)),
      expect: () => [
        PurchaseListEditorLoadedState(
          purchaseList: purchaseList.copyWith(
            isCompleted: true,
            purchaseItems: [item1.copyWith(isPurchased: true)],
          ),
          categories: const [],
          catalogItems: const [],
          justAutoCompleted: true,
        ),
      ],
      verify: (_) {
        verify(() => mockUpdateList(any())).called(1);
      },
    );

    blocTest<PurchaseListEditorBloc, PurchaseListEditorState>(
      'removing the last purchased item leaving 0 items resets isCompleted to false',
      seed: () => PurchaseListEditorLoadedState(
        purchaseList: purchaseList.copyWith(
          isCompleted: true,
          purchaseItems: [item1.copyWith(isPurchased: true)],
        ),
        categories: const [],
        catalogItems: const [],
      ),
      build: () {
        when(() => mockRemoveItem(1))
            .thenAnswer((_) async => const Right(null));
        when(() => mockUpdateList(any())).thenAnswer(
          (_) async => Right(
            purchaseList.copyWith(isCompleted: false, purchaseItems: const []),
          ),
        );
        return buildBloc();
      },
      act: (bloc) => bloc.add(const RemoveItemFromPurchaseListEvent(id: 1)),
      expect: () => [
        PurchaseListEditorLoadedState(
          purchaseList: purchaseList.copyWith(
            isCompleted: false,
            purchaseItems: const [],
          ),
          categories: const [],
          catalogItems: const [],
          justAutoCompleted: false,
        ),
      ],
      verify: (_) {
        verify(() => mockUpdateList(any())).called(1);
      },
    );

    blocTest<PurchaseListEditorBloc, PurchaseListEditorState>(
      'inline update failure emits feedbackMessage without leaving loaded state',
      seed: () => const PurchaseListEditorLoadedState(
        purchaseList: purchaseList,
        categories: [Category(id: 1, name: 'Grains')],
        catalogItems: [CatalogItem(id: 100, name: 'Rice')],
      ),
      build: () {
        when(() => mockUpdateItem(any())).thenAnswer(
          (_) async => const Left(CacheException(message: 'Disk write error')),
        );
        return buildBloc();
      },
      act: (bloc) =>
          bloc.add(UpdatePurchaseItemEvent(item: item1.copyWith(quantity: 3))),
      expect: () => [
        const PurchaseListEditorLoadedState(
          purchaseList: purchaseList,
          categories: [Category(id: 1, name: 'Grains')],
          catalogItems: [CatalogItem(id: 100, name: 'Rice')],
          feedbackMessage: 'Disk write error',
          isErrorFeedback: true,
        ),
      ],
    );

    blocTest<PurchaseListEditorBloc, PurchaseListEditorState>(
      'inline remove failure emits feedbackMessage without leaving loaded state',
      seed: () => const PurchaseListEditorLoadedState(
        purchaseList: purchaseList,
        categories: [],
        catalogItems: [],
      ),
      build: () {
        when(() => mockRemoveItem(1)).thenAnswer(
          (_) async => const Left(CacheException(message: 'Delete blocked')),
        );
        return buildBloc();
      },
      act: (bloc) => bloc.add(const RemoveItemFromPurchaseListEvent(id: 1)),
      expect: () => [
        const PurchaseListEditorLoadedState(
          purchaseList: purchaseList,
          categories: [],
          catalogItems: [],
          feedbackMessage: 'Delete blocked',
          isErrorFeedback: true,
        ),
      ],
    );

    blocTest<PurchaseListEditorBloc, PurchaseListEditorState>(
      'UpdatePurchaseListMetadataEvent preserves items and updates metadata',
      seed: () => const PurchaseListEditorLoadedState(
        purchaseList: purchaseList,
        categories: [],
        catalogItems: [],
      ),
      build: () {
        const updatedMetadata = PurchaseList(
          id: 10,
          name: 'Weekend Groceries',
          budget: 150.0,
          note: 'Party prep',
          isCompleted: false,
        );
        when(() => mockUpdateList(any())).thenAnswer(
          (_) async => Right(updatedMetadata.copyWith(purchaseItems: [item1])),
        );
        return buildBloc();
      },
      act: (bloc) => bloc.add(
        const UpdatePurchaseListMetadataEvent(
          list: PurchaseList(
            id: 10,
            name: 'Weekend Groceries',
            budget: 150.0,
            note: 'Party prep',
            isCompleted: false,
          ),
        ),
      ),
      expect: () => [
        const PurchaseListEditorLoadedState(
          purchaseList: PurchaseList(
            id: 10,
            name: 'Weekend Groceries',
            budget: 150.0,
            note: 'Party prep',
            isCompleted: false,
            purchaseItems: [item1],
          ),
          categories: [],
          catalogItems: [],
        ),
      ],
      verify: (_) {
        verify(() => mockUpdateList(any())).called(1);
        verify(() => mockEventBus.fire(any<UpdatePurchaseListMetadataEvent>()))
            .called(1);
      },
    );

    blocTest<PurchaseListEditorBloc, PurchaseListEditorState>(
      'DeletePurchaseListFromEditorEvent emits PurchaseListDeletedState and fires event',
      seed: () => const PurchaseListEditorLoadedState(
        purchaseList: purchaseList,
        categories: [],
        catalogItems: [],
      ),
      build: () {
        when(() => mockRemoveList(10))
            .thenAnswer((_) async => const Right<AppException, void>(null));
        return buildBloc();
      },
      act: (bloc) => bloc.add(const DeletePurchaseListFromEditorEvent(id: 10)),
      expect: () => [PurchaseListDeletedState()],
      verify: (_) {
        verify(() => mockRemoveList(10)).called(1);
        verify(
          () => mockEventBus.fire(
            const DeletePurchaseListFromEditorEvent(id: 10),
          ),
        ).called(1);
      },
    );
  });
}
