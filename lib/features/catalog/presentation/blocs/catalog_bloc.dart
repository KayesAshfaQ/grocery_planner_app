import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:grocery_planner_app/core/event/app_event_bus.dart';
import 'package:grocery_planner_app/features/catalog/domain/usecases/add_catalog_item_usecase.dart';
import 'package:grocery_planner_app/features/catalog/domain/usecases/get_catalog_items_usecase.dart';
import 'package:grocery_planner_app/features/catalog/domain/usecases/remove_catalog_item_usecase.dart';
import 'package:grocery_planner_app/features/catalog/domain/usecases/update_catalog_item_usecase.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/catalog_item.dart';
import 'package:grocery_planner_app/features/shared/presentation/utils/catalog_search_utils.dart';

part 'catalog_event.dart';
part 'catalog_state.dart';

class CatalogBloc extends Bloc<CatalogEvent, CatalogState> {
  final AddCatalogItemUsecase addCatalogItemUsecase;
  final GetCatalogItemsUsecase getCatalogItemsUsecase;
  final UpdateCatalogItemUsecase updateCatalogItemUsecase;
  final RemoveCatalogItemUsecase removeCatalogItemUsecase;
  final AppEventBus _eventBus;
  late final StreamSubscription<AppEvent> _eventSubscription;

  CatalogBloc({
    required this.addCatalogItemUsecase,
    required this.getCatalogItemsUsecase,
    required this.updateCatalogItemUsecase,
    required this.removeCatalogItemUsecase,
    AppEventBus? eventBus,
  }) : _eventBus = eventBus ?? AppEventBus(),
       super(CatalogInitial()) {
    on<AddCatalogEvent>(_onAddCatalog);
    on<LoadCatalogsEvent>(_onLoadCatalogs);
    on<SearchCatalogsEvent>(_onSearchCatalogs);
    on<FilterCatalogsByCategoryEvent>(_onFilterByCategory);
    on<UpdateCatalogEvent>(_onUpdateCatalog);
    on<DeleteCatalogEvent>(_onDeleteCatalog);

    _eventSubscription = _eventBus.stream.listen((event) {
      if (event is CategoryChangedAppEvent) {
        add(LoadCatalogsEvent());
      }
    });
  }

  @override
  Future<void> close() {
    _eventSubscription.cancel();
    return super.close();
  }

  void _onSearchCatalogs(
    SearchCatalogsEvent event,
    Emitter<CatalogState> emit,
  ) {
    if (state is CatalogLoaded) {
      final currentState = state as CatalogLoaded;
      emit(currentState.copyWith(searchQuery: event.query));
    }
  }

  void _onFilterByCategory(
    FilterCatalogsByCategoryEvent event,
    Emitter<CatalogState> emit,
  ) {
    if (state is CatalogLoaded) {
      final currentState = state as CatalogLoaded;
      emit(
        currentState.copyWith(
          selectedCategoryId: event.categoryId,
          clearSelectedCategory: event.categoryId == null,
        ),
      );
    }
  }

  Future<void> _onDeleteCatalog(
    DeleteCatalogEvent event,
    Emitter<CatalogState> emit,
  ) async {
    final result = await removeCatalogItemUsecase(event.catalogId);
    result.fold((failure) => emit(CatalogError(failure.toString())), (_) {
      if (state is CatalogLoaded) {
        final currentState = state as CatalogLoaded;
        final updatedCatalogs = currentState.allCatalogs
            .where((catalog) => catalog.id != event.catalogId)
            .toList();
        emit(currentState.copyWith(allCatalogs: updatedCatalogs));
      } else {
        add(LoadCatalogsEvent());
      }
    });
  }

  Future<void> _onUpdateCatalog(
    UpdateCatalogEvent event,
    Emitter<CatalogState> emit,
  ) async {
    final result = await updateCatalogItemUsecase(event.catalog);
    result.fold((failure) => emit(CatalogError(failure.toString())), (
      updatedCatalog,
    ) {
      if (state is CatalogLoaded) {
        final currentState = state as CatalogLoaded;
        final updatedCatalogs =
            currentState.allCatalogs
                .map(
                  (item) =>
                      item.id == updatedCatalog.id ? updatedCatalog : item,
                )
                .toList()
              ..sort((a, b) => a.name.compareTo(b.name));
        emit(currentState.copyWith(allCatalogs: updatedCatalogs));
      } else {
        add(LoadCatalogsEvent());
      }
    });
  }

  Future<void> _onAddCatalog(
    AddCatalogEvent event,
    Emitter<CatalogState> emit,
  ) async {
    final result = await addCatalogItemUsecase(event.catalog);
    result.fold((failure) => emit(CatalogError(failure.toString())), (catalog) {
      if (state is CatalogLoaded) {
        final currentState = state as CatalogLoaded;
        final updatedCatalogs = [...currentState.allCatalogs, catalog]
          ..sort((a, b) => a.name.compareTo(b.name));
        emit(currentState.copyWith(allCatalogs: updatedCatalogs));
      } else {
        add(LoadCatalogsEvent());
      }
    });
  }

  Future<void> _onLoadCatalogs(
    LoadCatalogsEvent event,
    Emitter<CatalogState> emit,
  ) async {
    final currentLoaded = state is CatalogLoaded
        ? state as CatalogLoaded
        : null;
    if (currentLoaded == null) {
      emit(CatalogLoading());
    }
    final result = await getCatalogItemsUsecase();
    result.fold(
      (failure) => emit(CatalogError(failure.toString())),
      (catalogs) => emit(
        CatalogLoaded(
          catalogs,
          searchQuery: currentLoaded?.searchQuery ?? '',
          selectedCategoryId: currentLoaded?.selectedCategoryId,
        ),
      ),
    );
  }
}
