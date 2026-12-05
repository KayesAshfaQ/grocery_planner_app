import 'dart:async';
import 'dart:developer';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:grocery_planner_app/core/event/app_event_bus.dart';
import 'package:grocery_planner_app/features/purchase_list/domain/usecases/get_purchase_list_usecase.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/catalog_item.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/category.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/purchase_item.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/purchase_list.dart';
import 'package:grocery_planner_app/features/catalog/domain/usecases/get_catalog_items_usecase.dart';
import 'package:grocery_planner_app/features/category/domain/usecases/get_categories_usecase.dart';
import 'package:grocery_planner_app/features/purchase_list/domain/usecases/add_purchase_item_usecase.dart';
import 'package:grocery_planner_app/features/purchase_list/domain/usecases/update_purchase_item_usecase.dart';
import 'package:grocery_planner_app/features/purchase_list/domain/usecases/update_purchase_list_usecase.dart';
import 'package:grocery_planner_app/features/purchase_list/domain/usecases/remove_purchase_item_usecase.dart';
import 'package:grocery_planner_app/features/purchase_list/domain/usecases/remove_purchase_list_usecase.dart';

part 'purchase_list_editor_event.dart';
part 'purchase_list_editor_state.dart';

/// BLoC for managing grocery item editor operations
class PurchaseListEditorBloc
    extends Bloc<PurchaseListEditorEvent, PurchaseListEditorState> {
  final GetPurchaseListUsecase getPurchaseListUsecase;
  final GetCategoriesUsecase getCategoriesUsecase;
  final GetCatalogItemsUsecase getCatalogItemsUsecase;
  final AddPurchaseItemUsecase addPurchaseItemUsecase;
  final UpdatePurchaseItemUsecase updatePurchaseItemUsecase;
  final UpdatePurchaseListUsecase updatePurchaseListUsecase;
  final RemovePurchaseItemUsecase removePurchaseItemUsecase;
  final RemovePurchaseListUsecase? removePurchaseListUsecase;
  final AppEventBus _eventBus;
  late final StreamSubscription _eventSubscription;
  bool _isClosing = false;

  @override
  bool get isClosed => _isClosing || super.isClosed;

  /// Creates a new EditorBloc
  PurchaseListEditorBloc({
    required this.getPurchaseListUsecase,
    required this.getCategoriesUsecase,
    required this.getCatalogItemsUsecase,
    required this.addPurchaseItemUsecase,
    required this.updatePurchaseItemUsecase,
    required this.updatePurchaseListUsecase,
    required this.removePurchaseItemUsecase,
    this.removePurchaseListUsecase,
    required AppEventBus eventBus,
  }) : _eventBus = eventBus,
       super(PurchaseListEditorInitialState()) {
    on<LoadInitialDataEvent>(_onLoadInitialData);
    on<SelectCatalogItemEvent>(_onSelectCatalogItem);
    on<SelectCategoryEvent>(_onSelectCategory);
    on<FindCategoryByIdEvent>(_onFindCategoryById);
    on<InsertCategoryEvent>(_onInsertCategory);
    on<AddItemToPurchaseListEvent>(_onAddItemToPurchaseList);
    on<AddMultipleItemsToPurchaseListEvent>(_onAddMultipleItemsToPurchaseList);
    on<UpdatePurchaseItemEvent>(_onUpdatePurchaseItem);
    on<RemoveItemFromPurchaseListEvent>(_onRemoveItemFromPurchaseList);
    on<SetPurchaseListCompletionEvent>(_onSetPurchaseListCompletion);
    on<UpdatePurchaseListMetadataEvent>(_onUpdatePurchaseListMetadata);
    on<DeletePurchaseListFromEditorEvent>(_onDeletePurchaseList);

    // Subscribe to events from the event bus
    _eventSubscription = _eventBus.stream.listen((event) {
      if (event is AddMultipleItemsToPurchaseListEvent) {
        log(
          'PurchaseListEditorBloc: Detected AddMultipleItemsToPurchaseListEvent from EventBus',
        );
        // if (event.items.isNotEmpty) {
        //   final listId = event.items.first.listId;
        //   add(LoadInitialDataEvent(id: listId));
        // }
      }
    });
  }

  /// Syncs list completion status on item-count/status transitions and emits updated state.
  Future<void> _syncAndEmitUpdatedItems({
    required PurchaseListEditorLoadedState currentState,
    required List<PurchaseItem> previousItems,
    required List<PurchaseItem> updatedItems,
    required Emitter<PurchaseListEditorState> emit,
    required AppEvent busEvent,
  }) async {
    var updatedPurchaseList = currentState.purchaseList?.copyWith(
      purchaseItems: updatedItems,
    );
    var justAutoCompleted = false;

    if (updatedPurchaseList != null) {
      final wasAllPurchased =
          previousItems.isNotEmpty &&
          previousItems.every((item) => item.isPurchased);
      final isAllPurchased =
          updatedItems.isNotEmpty &&
          updatedItems.every((item) => item.isPurchased);

      if (!wasAllPurchased && isAllPurchased) {
        if (updatedPurchaseList.isCompleted != true) {
          final completedList = updatedPurchaseList.copyWith(isCompleted: true);
          await updatePurchaseListUsecase(completedList);
          updatedPurchaseList = completedList;
        }
        justAutoCompleted = true;
      } else if (!isAllPurchased && updatedPurchaseList.isCompleted == true) {
        final activeList = updatedPurchaseList.copyWith(isCompleted: false);
        await updatePurchaseListUsecase(activeList);
        updatedPurchaseList = activeList;
      }
    }

    emit(
      currentState.copyWith(
        purchaseList: updatedPurchaseList,
        justAutoCompleted: justAutoCompleted,
        clearFeedback: true,
      ),
    );
    _eventBus.fire(busEvent);
  }

  void _emitInlineError(
    PurchaseListEditorLoadedState currentState,
    Emitter<PurchaseListEditorState> emit,
    String message,
  ) {
    emit(currentState.copyWith(clearFeedback: true));
    emit(
      currentState.copyWith(feedbackMessage: message, isErrorFeedback: true),
    );
  }

  FutureOr<void> _onLoadInitialData(
    LoadInitialDataEvent event,
    Emitter<PurchaseListEditorState> emit,
  ) async {
    emit(PurchaseListEditorLoadingState());

    try {
      final purchaseListResult = await getPurchaseListUsecase.byId(event.id);
      final categoriesResult = await getCategoriesUsecase();
      final catalogItemsResult = await getCatalogItemsUsecase();

      late PurchaseList purchaseList;
      List<Category> categories = [];
      List<CatalogItem> catalogItems = [];

      purchaseListResult.fold(
        (failure) => emit(
          PurchaseListEditorErrorState(
            message: 'Error loading purchase list: ${failure.message}',
          ),
        ),
        (list) {
          purchaseList = list;
        },
      );

      catalogItemsResult.fold(
        (failure) => emit(
          PurchaseListEditorErrorState(
            message: 'Error loading catalog items: ${failure.message}',
          ),
        ),
        (items) {
          catalogItems = items;
        },
      );

      categoriesResult.fold(
        (failure) => emit(
          PurchaseListEditorErrorState(
            message: 'Error loading categories: ${failure.message}',
          ),
        ),
        (loadedCategories) {
          categories = loadedCategories;
        },
      );

      // Only emit the loaded state if we didn't emit an error state
      if (state is PurchaseListEditorLoadingState) {
        emit(
          PurchaseListEditorLoadedState(
            purchaseList: purchaseList,
            categories: categories,
            catalogItems: catalogItems,
          ),
        );
      }
    } catch (e) {
      emit(PurchaseListEditorErrorState(message: 'Unexpected error: $e'));
    }
  }

  FutureOr<void> _onSelectCatalogItem(
    SelectCatalogItemEvent event,
    Emitter<PurchaseListEditorState> emit,
  ) {
    if (state is PurchaseListEditorLoadedState) {
      final currentState = state as PurchaseListEditorLoadedState;
      emit(currentState.copyWith(selectedCatalogItem: event.catalogItem));
    }
  }

  FutureOr<void> _onSelectCategory(
    SelectCategoryEvent event,
    Emitter<PurchaseListEditorState> emit,
  ) {
    if (state is PurchaseListEditorLoadedState) {
      final currentState = state as PurchaseListEditorLoadedState;
      emit(currentState.copyWith(selectedCategory: event.category));
    }
  }

  FutureOr<void> _onFindCategoryById(
    FindCategoryByIdEvent event,
    Emitter<PurchaseListEditorState> emit,
  ) async {
    if (state is PurchaseListEditorLoadedState) {
      final currentState = state as PurchaseListEditorLoadedState;
      final category = currentState.categories.firstWhere(
        (category) => category.id == event.categoryId,
      );
      emit(currentState.copyWith(selectedCategory: category));
    }
  }

  FutureOr<void> _onInsertCategory(
    InsertCategoryEvent event,
    Emitter<PurchaseListEditorState> emit,
  ) async {
    if (state is PurchaseListEditorLoadedState) {
      final currentState = state as PurchaseListEditorLoadedState;
      final newCategory = Category(name: event.name);
      final updatedCategories = List<Category>.from(currentState.categories)
        ..add(newCategory);
      emit(currentState.copyWith(categories: updatedCategories));
    }
  }

  FutureOr<void> _onAddItemToPurchaseList(
    AddItemToPurchaseListEvent event,
    Emitter<PurchaseListEditorState> emit,
  ) async {
    if (state is! PurchaseListEditorLoadedState) {
      emit(
        PurchaseListEditorErrorState(
          message: 'Cannot add item: editor not loaded',
        ),
      );
      return;
    }

    final currentState = state as PurchaseListEditorLoadedState;
    final result = await addPurchaseItemUsecase(event.item);

    if (result.isLeft()) {
      final failure = result.fold((l) => l, (_) => null);
      _emitInlineError(
        currentState,
        emit,
        failure?.message ?? 'Failed to add item',
      );
      return;
    }

    final purchaseItem = result.getOrElse(() => event.item);
    final currentItems = currentState.purchaseList?.purchaseItems ?? [];
    final updatedItems = [...currentItems, purchaseItem];

    await _syncAndEmitUpdatedItems(
      currentState: currentState,
      previousItems: currentItems,
      updatedItems: updatedItems,
      emit: emit,
      busEvent: AddItemToPurchaseListEvent(item: purchaseItem),
    );
  }

  FutureOr<void> _onAddMultipleItemsToPurchaseList(
    AddMultipleItemsToPurchaseListEvent event,
    Emitter<PurchaseListEditorState> emit,
  ) async {
    if (state is! PurchaseListEditorLoadedState) {
      emit(
        PurchaseListEditorErrorState(
          message: 'Cannot add items: editor not loaded',
        ),
      );
      return;
    }

    final currentState = state as PurchaseListEditorLoadedState;
    final result = await addPurchaseItemUsecase.addMultiple(event.items);

    if (result.isLeft()) {
      final failure = result.fold((l) => l, (_) => null);
      _emitInlineError(
        currentState,
        emit,
        failure?.message ?? 'Failed to add items',
      );
      return;
    }

    final addedItems = result.getOrElse(() => event.items);
    final currentItems = currentState.purchaseList?.purchaseItems ?? [];
    final updatedItems = [...currentItems, ...addedItems];

    await _syncAndEmitUpdatedItems(
      currentState: currentState,
      previousItems: currentItems,
      updatedItems: updatedItems,
      emit: emit,
      busEvent: AddMultipleItemsToPurchaseListEvent(items: addedItems),
    );
  }

  FutureOr<void> _onRemoveItemFromPurchaseList(
    RemoveItemFromPurchaseListEvent event,
    Emitter<PurchaseListEditorState> emit,
  ) async {
    if (state is! PurchaseListEditorLoadedState) {
      emit(
        PurchaseListEditorErrorState(
          message: 'Cannot remove item: editor not loaded',
        ),
      );
      return;
    }

    final currentState = state as PurchaseListEditorLoadedState;
    final result = await removePurchaseItemUsecase(event.id);

    if (result.isLeft()) {
      final failure = result.fold((l) => l, (_) => null);
      _emitInlineError(
        currentState,
        emit,
        failure?.message ?? 'Failed to remove item',
      );
      return;
    }

    final currentItems = currentState.purchaseList?.purchaseItems ?? [];
    final updatedItems = currentItems
        .where((item) => item.id != event.id)
        .toList();

    await _syncAndEmitUpdatedItems(
      currentState: currentState,
      previousItems: currentItems,
      updatedItems: updatedItems,
      emit: emit,
      busEvent: RemoveItemFromPurchaseListEvent(id: event.id),
    );
  }

  FutureOr<void> _onUpdatePurchaseItem(
    UpdatePurchaseItemEvent event,
    Emitter<PurchaseListEditorState> emit,
  ) async {
    if (state is! PurchaseListEditorLoadedState) {
      emit(
        PurchaseListEditorErrorState(
          message: 'Cannot update item: editor not loaded',
        ),
      );
      return;
    }

    final currentState = state as PurchaseListEditorLoadedState;
    final result = await updatePurchaseItemUsecase(event.item);

    if (result.isLeft()) {
      final failure = result.fold((l) => l, (_) => null);
      _emitInlineError(
        currentState,
        emit,
        failure?.message ?? 'Failed to update item',
      );
      return;
    }

    final updatedItem = result.getOrElse(() => event.item);
    final currentItems = currentState.purchaseList?.purchaseItems ?? [];
    final updatedItems = currentItems.map((item) {
      return item.id == updatedItem.id ? updatedItem : item;
    }).toList();

    await _syncAndEmitUpdatedItems(
      currentState: currentState,
      previousItems: currentItems,
      updatedItems: updatedItems,
      emit: emit,
      busEvent: UpdatePurchaseItemEvent(item: updatedItem),
    );
  }

  FutureOr<void> _onSetPurchaseListCompletion(
    SetPurchaseListCompletionEvent event,
    Emitter<PurchaseListEditorState> emit,
  ) async {
    if (state is! PurchaseListEditorLoadedState) return;

    final currentState = state as PurchaseListEditorLoadedState;
    final purchaseList = currentState.purchaseList;
    if (purchaseList == null) return;

    final updatedList = purchaseList.copyWith(isCompleted: event.isCompleted);
    final result = await updatePurchaseListUsecase(updatedList);

    if (result.isLeft()) {
      final failure = result.fold((l) => l, (_) => null);
      _emitInlineError(
        currentState,
        emit,
        failure?.message ?? 'Failed to update list status',
      );
      return;
    }

    final persistedList = result.getOrElse(() => updatedList);
    final nextList = updatedList.copyWith(
      isCompleted: persistedList.isCompleted ?? event.isCompleted,
    );

    emit(
      currentState.copyWith(
        purchaseList: nextList,
        justAutoCompleted: false,
        clearFeedback: true,
      ),
    );
    _eventBus.fire(event);
  }

  FutureOr<void> _onUpdatePurchaseListMetadata(
    UpdatePurchaseListMetadataEvent event,
    Emitter<PurchaseListEditorState> emit,
  ) async {
    if (state is! PurchaseListEditorLoadedState) return;

    final currentState = state as PurchaseListEditorLoadedState;
    final existingItems = currentState.purchaseList?.purchaseItems ?? const [];
    final listToPersist = event.list.copyWith(purchaseItems: existingItems);

    final result = await updatePurchaseListUsecase(listToPersist);
    if (result.isLeft()) {
      final failure = result.fold((l) => l, (_) => null);
      _emitInlineError(
        currentState,
        emit,
        failure?.message ?? 'Failed to update list details',
      );
      return;
    }

    final persistedList = result.getOrElse(() => listToPersist);
    final nextList = PurchaseList(
      id: persistedList.id ?? listToPersist.id,
      name: persistedList.name ?? listToPersist.name,
      budget: listToPersist.budget == null
          ? null
          : (persistedList.budget ?? listToPersist.budget),
      currencySymbol:
          persistedList.currencySymbol ?? listToPersist.currencySymbol,
      note: listToPersist.note == null
          ? null
          : (persistedList.note ?? listToPersist.note),
      createdAt: persistedList.createdAt ?? listToPersist.createdAt,
      isCompleted: persistedList.isCompleted ?? listToPersist.isCompleted,
      purchaseItems: existingItems,
    );

    emit(
      currentState.copyWith(
        purchaseList: nextList,
        justAutoCompleted: false,
        clearFeedback: true,
      ),
    );
    _eventBus.fire(UpdatePurchaseListMetadataEvent(list: nextList));
  }

  FutureOr<void> _onDeletePurchaseList(
    DeletePurchaseListFromEditorEvent event,
    Emitter<PurchaseListEditorState> emit,
  ) async {
    final usecase = removePurchaseListUsecase;
    if (usecase == null) {
      if (state is PurchaseListEditorLoadedState) {
        _emitInlineError(
          state as PurchaseListEditorLoadedState,
          emit,
          'Delete action is not configured',
        );
      }
      return;
    }

    final result = await usecase(event.id);
    if (result.isLeft()) {
      final failure = result.fold((l) => l, (_) => null);
      if (state is PurchaseListEditorLoadedState) {
        _emitInlineError(
          state as PurchaseListEditorLoadedState,
          emit,
          failure?.message ?? 'Failed to delete shopping list',
        );
      }
      return;
    }

    _eventBus.fire(event);
    emit(PurchaseListDeletedState());
  }

  @override
  Future<void> close() {
    _isClosing = true;
    _eventSubscription.cancel();
    return super.close();
  }
}
