import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_planner_app/core/error/exceptions.dart';
import 'package:grocery_planner_app/core/event/app_event_bus.dart';
import 'package:grocery_planner_app/features/purchase_list/domain/usecases/add_purchase_list_usecase.dart';
import 'package:grocery_planner_app/features/purchase_list/domain/usecases/get_purchase_list_usecase.dart';
import 'package:grocery_planner_app/features/purchase_list/domain/usecases/remove_purchase_list_usecase.dart';
import 'package:grocery_planner_app/features/purchase_list/domain/usecases/update_purchase_list_usecase.dart';
import 'package:grocery_planner_app/features/purchase_list/presentation/blocs/purchase_list/purchase_list_bloc.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/purchase_list.dart';
import 'package:mocktail/mocktail.dart';

class MockGetPurchaseListUsecase extends Mock
    implements GetPurchaseListUsecase {}

class MockAddPurchaseListUsecase extends Mock
    implements AddPurchaseListUsecase {}

class MockRemovePurchaseListUsecase extends Mock
    implements RemovePurchaseListUsecase {}

class MockUpdatePurchaseListUsecase extends Mock
    implements UpdatePurchaseListUsecase {}

class MockAppEventBus extends Mock implements AppEventBus {}

class FakePurchaseList extends Fake implements PurchaseList {}

class FakeAppEvent extends Fake implements AppEvent {}

void main() {
  late MockGetPurchaseListUsecase mockGetLists;
  late MockAddPurchaseListUsecase mockAddList;
  late MockRemovePurchaseListUsecase mockRemoveList;
  late MockUpdatePurchaseListUsecase mockUpdateList;
  late MockAppEventBus mockEventBus;
  late StreamController<AppEvent> streamController;

  const list1 = PurchaseList(id: 1, name: 'Weekly', isCompleted: false);
  const list2 = PurchaseList(id: 2, name: 'Done', isCompleted: true);

  setUpAll(() {
    registerFallbackValue(FakePurchaseList());
    registerFallbackValue(FakeAppEvent());
    registerFallbackValue(const AddPurchaseListEvent(item: PurchaseList()));
    registerFallbackValue(const RemovePurchaseListEvent(id: 0));
  });

  setUp(() {
    mockGetLists = MockGetPurchaseListUsecase();
    mockAddList = MockAddPurchaseListUsecase();
    mockRemoveList = MockRemovePurchaseListUsecase();
    mockUpdateList = MockUpdatePurchaseListUsecase();
    mockEventBus = MockAppEventBus();
    streamController = StreamController<AppEvent>.broadcast();

    when(() => mockEventBus.stream).thenAnswer((_) => streamController.stream);
    when(() => mockEventBus.fire(any())).thenReturn(null);
  });

  tearDown(() async {
    await streamController.close();
  });

  PurchaseListBloc buildBloc() => PurchaseListBloc(
        getAllPurchaseListUseCase: mockGetLists,
        addPurchaseListUsecase: mockAddList,
        removePurchaseListUsecase: mockRemoveList,
        updatePurchaseListUsecase: mockUpdateList,
        eventBus: mockEventBus,
      );

  group('PurchaseListBloc', () {
    blocTest<PurchaseListBloc, PurchaseListState>(
      'emits Loading then Loaded on GetAllPurchaseItemsEvent',
      build: () {
        when(() => mockGetLists()).thenAnswer((_) async => const Right([list1]));
        return buildBloc();
      },
      act: (bloc) => bloc.add(GetAllPurchaseItemsEvent()),
      expect: () => [
        PurchaseListLoadingState(),
        const PurchaseListLoadedState(items: [list1]),
      ],
    );

    blocTest<PurchaseListBloc, PurchaseListState>(
      'fetches by status on GetPurchaseListsByStatusEvent',
      build: () {
        when(() => mockGetLists.byStatus(true))
            .thenAnswer((_) async => const Right([list2]));
        return buildBloc();
      },
      act: (bloc) =>
          bloc.add(const GetPurchaseListsByStatusEvent(isPurchased: true)),
      expect: () => [
        PurchaseListLoadingState(),
        const PurchaseListLoadedState(items: [list2]),
      ],
    );

    blocTest<PurchaseListBloc, PurchaseListState>(
      'adds list to loaded state and fires AddPurchaseListEvent on EventBus',
      seed: () => const PurchaseListLoadedState(items: [list1]),
      build: () {
        const created = PurchaseList(id: 9, name: 'Party', isCompleted: false);
        when(() => mockAddList(any()))
            .thenAnswer((_) async => const Right(created));
        return buildBloc();
      },
      act: (bloc) => bloc.add(
        const AddPurchaseListEvent(
          item: PurchaseList(name: 'Party', isCompleted: false),
        ),
      ),
      expect: () => [
        const PurchaseListLoadedState(
          items: [
            PurchaseList(id: 9, name: 'Party', isCompleted: false),
            list1,
          ],
        ),
      ],
      verify: (_) {
        verify(() => mockEventBus.fire(any<AddPurchaseListEvent>())).called(1);
      },
    );

    blocTest<PurchaseListBloc, PurchaseListState>(
      'removes list and fires RemovePurchaseListEvent on EventBus',
      seed: () => const PurchaseListLoadedState(items: [list1, list2]),
      build: () {
        when(() => mockRemoveList(1)).thenAnswer((_) async => const Right(null));
        return buildBloc();
      },
      act: (bloc) => bloc.add(const RemovePurchaseListEvent(id: 1)),
      expect: () => [
        const PurchaseListLoadedState(items: [list2]),
      ],
      verify: (_) {
        verify(() => mockEventBus.fire(const RemovePurchaseListEvent(id: 1)))
            .called(1);
      },
    );

    blocTest<PurchaseListBloc, PurchaseListState>(
      'emits ErrorState when getAll fails',
      build: () {
        when(() => mockGetLists())
            .thenAnswer((_) async => const Left(AppException(message: 'DB err')));
        return buildBloc();
      },
      act: (bloc) => bloc.add(GetAllPurchaseItemsEvent()),
      expect: () => [
        PurchaseListLoadingState(),
        isA<PurchaseListErrorState>(),
      ],
    );
  });
}
