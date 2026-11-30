import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_planner_app/core/event/app_event_bus.dart';
import 'package:grocery_planner_app/features/category/domain/usecases/add_category_usecase.dart';
import 'package:grocery_planner_app/features/category/domain/usecases/delete_category_usecase.dart';
import 'package:grocery_planner_app/features/category/domain/usecases/get_categories_usecase.dart';
import 'package:grocery_planner_app/features/category/domain/usecases/update_category_usecase.dart';
import 'package:grocery_planner_app/features/category/presentation/blocs/category_bloc.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/category.dart';
import 'package:mocktail/mocktail.dart';

class MockAddCategoryUsecase extends Mock implements AddCategoryUsecase {}

class MockDeleteCategoryUsecase extends Mock implements DeleteCategoryUsecase {}

class MockGetCategoriesUsecase extends Mock implements GetCategoriesUsecase {}

class MockUpdateCategoryUsecase extends Mock implements UpdateCategoryUsecase {}

class MockAppEventBus extends Mock implements AppEventBus {}

class FakeCategory extends Fake implements Category {}

class FakeAppEvent extends Fake implements AppEvent {}

void main() {
  late MockAddCategoryUsecase mockAdd;
  late MockDeleteCategoryUsecase mockDelete;
  late MockGetCategoriesUsecase mockGet;
  late MockUpdateCategoryUsecase mockUpdate;
  late MockAppEventBus mockEventBus;

  const cat1 = Category(id: 1, name: 'Vegetables', description: 'Greens');
  const cat2 = Category(id: 2, name: 'Dairy', description: 'Milk & Eggs');

  setUpAll(() {
    registerFallbackValue(FakeCategory());
    registerFallbackValue(FakeAppEvent());
    registerFallbackValue(CategoryChangedAppEvent());
  });

  setUp(() {
    mockAdd = MockAddCategoryUsecase();
    mockDelete = MockDeleteCategoryUsecase();
    mockGet = MockGetCategoriesUsecase();
    mockUpdate = MockUpdateCategoryUsecase();
    mockEventBus = MockAppEventBus();

    when(() => mockEventBus.fire(any())).thenReturn(null);
  });

  CategoryBloc buildBloc() => CategoryBloc(
        addCategoryUsecase: mockAdd,
        deleteCategoryUsecase: mockDelete,
        getCategoriesUsecase: mockGet,
        updateCategoryUsecase: mockUpdate,
        eventBus: mockEventBus,
      );

  group('CategoryBloc', () {
    blocTest<CategoryBloc, CategoryState>(
      'filters categories by SearchCategoriesEvent',
      seed: () => CategoryLoaded(const [cat1, cat2]),
      build: buildBloc,
      act: (bloc) => bloc.add(SearchCategoriesEvent('milk')),
      verify: (bloc) {
        final loaded = bloc.state as CategoryLoaded;
        expect(loaded.allCategories, [cat1, cat2]);
        expect(loaded.categories, [cat2]);
      },
    );

    blocTest<CategoryBloc, CategoryState>(
      'fires CategoryChangedAppEvent when adding, updating, or deleting',
      seed: () => CategoryLoaded(const [cat1]),
      build: () {
        when(() => mockAdd(any())).thenAnswer((_) async => const Right(cat2));
        when(() => mockDelete(1)).thenAnswer((_) async => const Right(null));
        return buildBloc();
      },
      act: (bloc) {
        bloc.add(AddCategoryEvent(const Category(name: 'Dairy')));
        bloc.add(DeleteCategoryEvent(1));
      },
      verify: (_) {
        verify(() => mockEventBus.fire(any<CategoryChangedAppEvent>()))
            .called(2);
      },
    );
  });
}
