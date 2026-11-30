import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:grocery_planner_app/core/event/app_event_bus.dart';
import 'package:grocery_planner_app/features/category/domain/usecases/add_category_usecase.dart';
import 'package:grocery_planner_app/features/category/domain/usecases/delete_category_usecase.dart';
import 'package:grocery_planner_app/features/category/domain/usecases/get_categories_usecase.dart';
import 'package:grocery_planner_app/features/category/domain/usecases/update_category_usecase.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/category.dart';

part 'category_event.dart';
part 'category_state.dart';

class CategoryBloc extends Bloc<CategoryEvent, CategoryState> {
  final AddCategoryUsecase addCategoryUsecase;
  final DeleteCategoryUsecase deleteCategoryUsecase;
  final GetCategoriesUsecase getCategoriesUsecase;
  final UpdateCategoryUsecase updateCategoryUsecase;
  final AppEventBus _eventBus;

  CategoryBloc({
    required this.addCategoryUsecase,
    required this.deleteCategoryUsecase,
    required this.getCategoriesUsecase,
    required this.updateCategoryUsecase,
    AppEventBus? eventBus,
  })  : _eventBus = eventBus ?? AppEventBus(),
        super(CategoryInitial()) {
    on<AddCategoryEvent>(_onAddCategory);
    on<DeleteCategoryEvent>(_onDeleteCategory);
    on<LoadCategoriesEvent>(_onLoadCategories);
    on<SearchCategoriesEvent>(_onSearchCategories);
    on<UpdateCategoryEvent>(_onUpdateCategory);
  }

  void _onSearchCategories(
    SearchCategoriesEvent event,
    Emitter<CategoryState> emit,
  ) {
    if (state is CategoryLoaded) {
      final currentState = state as CategoryLoaded;
      emit(currentState.copyWith(searchQuery: event.query));
    }
  }

  Future<void> _onAddCategory(
    AddCategoryEvent event,
    Emitter<CategoryState> emit,
  ) async {
    final result = await addCategoryUsecase(event.category);
    result.fold(
      (failure) => emit(CategoryError(failure.toString())),
      (newCategory) {
        _eventBus.fire(CategoryChangedAppEvent(sourceHashCode: hashCode));
        if (state is CategoryLoaded) {
          final currentState = state as CategoryLoaded;
          final updatedCategories = [...currentState.allCategories, newCategory]
            ..sort((a, b) => (a.name ?? '').compareTo(b.name ?? ''));
          emit(currentState.copyWith(allCategories: updatedCategories));
        } else {
          add(LoadCategoriesEvent());
        }
      },
    );
  }

  Future<void> _onLoadCategories(
    LoadCategoriesEvent event,
    Emitter<CategoryState> emit,
  ) async {
    final existingQuery =
        state is CategoryLoaded ? (state as CategoryLoaded).searchQuery : '';
    if (state is! CategoryLoaded) {
      emit(CategoryLoading());
    }

    final result = await getCategoriesUsecase();
    result.fold(
      (failure) => emit(CategoryError(failure.toString())),
      (categories) => emit(
        CategoryLoaded(categories, searchQuery: existingQuery),
      ),
    );
  }

  Future<void> _onUpdateCategory(
    UpdateCategoryEvent event,
    Emitter<CategoryState> emit,
  ) async {
    final result = await updateCategoryUsecase(event.category);
    result.fold(
      (failure) => emit(CategoryError(failure.toString())),
      (updatedCategory) {
        _eventBus.fire(CategoryChangedAppEvent(sourceHashCode: hashCode));
        if (state is CategoryLoaded) {
          final currentState = state as CategoryLoaded;
          final updatedCategories = currentState.allCategories.map((category) {
            return category.id == updatedCategory.id
                ? updatedCategory
                : category;
          }).toList()
            ..sort((a, b) => (a.name ?? '').compareTo(b.name ?? ''));
          emit(currentState.copyWith(allCategories: updatedCategories));
        } else {
          add(LoadCategoriesEvent());
        }
      },
    );
  }

  Future<void> _onDeleteCategory(
    DeleteCategoryEvent event,
    Emitter<CategoryState> emit,
  ) async {
    final result = await deleteCategoryUsecase(event.categoryId);
    result.fold(
      (failure) => emit(CategoryError(failure.toString())),
      (_) {
        _eventBus.fire(CategoryChangedAppEvent(sourceHashCode: hashCode));
        if (state is CategoryLoaded) {
          final currentState = state as CategoryLoaded;
          final updatedCategories = currentState.allCategories
              .where((category) => category.id != event.categoryId)
              .toList();
          emit(currentState.copyWith(allCategories: updatedCategories));
        } else {
          add(LoadCategoriesEvent());
        }
      },
    );
  }
}
