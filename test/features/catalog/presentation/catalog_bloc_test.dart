import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_planner_app/core/event/app_event_bus.dart';
import 'package:grocery_planner_app/features/catalog/domain/usecases/add_catalog_item_usecase.dart';
import 'package:grocery_planner_app/features/catalog/domain/usecases/get_catalog_items_usecase.dart';
import 'package:grocery_planner_app/features/catalog/domain/usecases/remove_catalog_item_usecase.dart';
import 'package:grocery_planner_app/features/catalog/domain/usecases/update_catalog_item_usecase.dart';
import 'package:grocery_planner_app/features/catalog/presentation/blocs/catalog_bloc.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/catalog_item.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/category.dart';
import 'package:mocktail/mocktail.dart';

class MockAddCatalogItemUsecase extends Mock implements AddCatalogItemUsecase {}

class MockGetCatalogItemsUsecase extends Mock
    implements GetCatalogItemsUsecase {}

class MockUpdateCatalogItemUsecase extends Mock
    implements UpdateCatalogItemUsecase {}

class MockRemoveCatalogItemUsecase extends Mock
    implements RemoveCatalogItemUsecase {}

class MockAppEventBus extends Mock implements AppEventBus {}

void main() {
  late MockAddCatalogItemUsecase mockAdd;
  late MockGetCatalogItemsUsecase mockGet;
  late MockUpdateCatalogItemUsecase mockUpdate;
  late MockRemoveCatalogItemUsecase mockRemove;
  late MockAppEventBus mockEventBus;
  late StreamController<AppEvent> streamController;

  const cat1 = Category(id: 1, name: 'Grains');
  const cat2 = Category(id: 2, name: 'Dairy');
  const item1 = CatalogItem(
    id: 1,
    name: 'Miniket Rice',
    defaultUnit: 'kg',
    category: cat1,
  );
  const item2 = CatalogItem(
    id: 2,
    name: 'Liquid Milk',
    defaultUnit: 'L',
    category: cat2,
  );

  setUp(() {
    mockAdd = MockAddCatalogItemUsecase();
    mockGet = MockGetCatalogItemsUsecase();
    mockUpdate = MockUpdateCatalogItemUsecase();
    mockRemove = MockRemoveCatalogItemUsecase();
    mockEventBus = MockAppEventBus();
    streamController = StreamController<AppEvent>.broadcast();

    when(() => mockEventBus.stream).thenAnswer((_) => streamController.stream);
  });

  tearDown(() async {
    await streamController.close();
  });

  CatalogBloc buildBloc() => CatalogBloc(
    addCatalogItemUsecase: mockAdd,
    getCatalogItemsUsecase: mockGet,
    updateCatalogItemUsecase: mockUpdate,
    removeCatalogItemUsecase: mockRemove,
    eventBus: mockEventBus,
  );

  group('CatalogBloc', () {
    blocTest<CatalogBloc, CatalogState>(
      'filters catalogs by search query and category ID together',
      build: () {
        when(() => mockGet())
            .thenAnswer((_) async => const Right([item1, item2]));
        return buildBloc();
      },
      act: (bloc) async {
        bloc.add(LoadCatalogsEvent());
        await Future<void>.delayed(Duration.zero);
        bloc.add(FilterCatalogsByCategoryEvent(1));
        bloc.add(SearchCatalogsEvent('rice'));
      },
      verify: (bloc) {
        final loaded = bloc.state as CatalogLoaded;
        expect(loaded.allCatalogs, [item1, item2]);
        expect(loaded.catalogs, [item1]);
      },
    );

    blocTest<CatalogBloc, CatalogState>(
      'reloads catalogs when CategoryChangedAppEvent arrives',
      build: () {
        when(() => mockGet())
            .thenAnswer((_) async => const Right([item1, item2]));
        return buildBloc();
      },
      act: (_) async {
        streamController.add(CategoryChangedAppEvent());
      },
      verify: (_) {
        verify(() => mockGet()).called(1);
      },
    );
  });
}
