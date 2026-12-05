import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:grocery_planner_app/core/event/app_event_bus.dart';
import 'package:grocery_planner_app/features/purchase_list/domain/usecases/add_purchase_list_usecase.dart';
import 'package:grocery_planner_app/features/purchase_list/domain/usecases/get_purchase_list_usecase.dart';
import 'package:grocery_planner_app/features/purchase_list/domain/usecases/remove_purchase_list_usecase.dart';
import 'package:grocery_planner_app/features/purchase_list/domain/usecases/update_purchase_list_usecase.dart';
import 'package:grocery_planner_app/features/purchase_list/presentation/blocs/purchase_list_editor/purchase_list_editor_bloc.dart';
import 'package:grocery_planner_app/features/schedule/presentation/blocs/schedule_bloc.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/purchase_list.dart';

part 'purchase_list_event.dart';
part 'purchase_list_state.dart';

/// BLoC for managing grocery list operations
class PurchaseListBloc extends Bloc<PurchaseListEvent, PurchaseListState> {
  final GetPurchaseListUsecase getAllPurchaseListUseCase;
  final AddPurchaseListUsecase addPurchaseListUsecase;
  final RemovePurchaseListUsecase removePurchaseListUsecase;
  final UpdatePurchaseListUsecase updatePurchaseListUsecase;
  final AppEventBus _eventBus;
  late final StreamSubscription<AppEvent> _eventSubscription;
  bool _isClosing = false;

  @override
  bool get isClosed => _isClosing || super.isClosed;

  PurchaseListBloc({
    required this.getAllPurchaseListUseCase,
    required this.addPurchaseListUsecase,
    required this.removePurchaseListUsecase,
    required this.updatePurchaseListUsecase,
    required AppEventBus eventBus,
  }) : _eventBus = eventBus,
       super(PurchaseListInitialState()) {
    on<GetAllPurchaseItemsEvent>(_onGetAllPurchaseList);
    on<GetPurchaseListsByStatusEvent>(_onGetPurchaseListsByStatus);
    on<AddPurchaseListEvent>(_onAddPurchaseList);
    on<UpdatePurchaseListEvent>(_onUpdatePurchaseList);
    on<RemovePurchaseListEvent>(_onRemovePurchaseList);

    _eventSubscription = _eventBus.stream.listen((event) {
      if (event is AddItemToPurchaseListEvent ||
          event is RemoveItemFromPurchaseListEvent ||
          event is UpdatePurchaseItemEvent ||
          event is AddMultipleItemsToPurchaseListEvent ||
          event is SetPurchaseListCompletionEvent ||
          event is UpdatePurchaseListMetadataEvent ||
          event is DeletePurchaseListFromEditorEvent ||
          event is ScheduleChangedAppEvent) {
        add(GetAllPurchaseItemsEvent());
      }
    });
  }

  @override
  Future<void> close() {
    _isClosing = true;
    _eventSubscription.cancel();
    return super.close();
  }

  FutureOr<void> _onGetAllPurchaseList(
    GetAllPurchaseItemsEvent event,
    Emitter<PurchaseListState> emit,
  ) async {
    if (state is! PurchaseListLoadedState) {
      emit(PurchaseListLoadingState());
    }

    final result = await getAllPurchaseListUseCase();
    result.fold(
      (failure) => emit(PurchaseListErrorState(message: failure.toString())),
      (purchaseItems) => emit(PurchaseListLoadedState(items: purchaseItems)),
    );
  }

  FutureOr<void> _onGetPurchaseListsByStatus(
    GetPurchaseListsByStatusEvent event,
    Emitter<PurchaseListState> emit,
  ) async {
    emit(PurchaseListLoadingState());
    final result = await getAllPurchaseListUseCase.byStatus(event.isPurchased);
    result.fold(
      (failure) => emit(PurchaseListErrorState(message: failure.toString())),
      (purchaseItems) => emit(PurchaseListLoadedState(items: purchaseItems)),
    );
  }

  FutureOr<void> _onAddPurchaseList(
    AddPurchaseListEvent event,
    Emitter<PurchaseListState> emit,
  ) async {
    final loadedBefore = state is PurchaseListLoadedState
        ? state as PurchaseListLoadedState
        : null;
    if (loadedBefore == null) {
      emit(PurchaseListLoadingState());
    }

    final result = await addPurchaseListUsecase(event.item);
    result.fold(
      (failure) => emit(PurchaseListErrorState(message: failure.toString())),
      (purchaseList) {
        _eventBus.fire(AddPurchaseListEvent(item: purchaseList));
        if (loadedBefore != null) {
          final updatedLists = [purchaseList, ...loadedBefore.items];
          emit(PurchaseListLoadedState(items: updatedLists));
        } else {
          add(GetAllPurchaseItemsEvent());
        }
      },
    );
  }

  FutureOr<void> _onUpdatePurchaseList(
    UpdatePurchaseListEvent event,
    Emitter<PurchaseListState> emit,
  ) async {
    final result = await updatePurchaseListUsecase(event.item);
    result.fold(
      (failure) {
        if (state is PurchaseListLoadedState) {
          emit(PurchaseListErrorState(message: failure.toString()));
          add(GetAllPurchaseItemsEvent());
        } else {
          emit(PurchaseListErrorState(message: failure.toString()));
        }
      },
      (updatedList) {
        _eventBus.fire(UpdatePurchaseListEvent(item: updatedList));
        if (state is PurchaseListLoadedState) {
          final currentState = state as PurchaseListLoadedState;
          final updatedLists = currentState.items
              .map((list) => list.id == updatedList.id ? updatedList : list)
              .toList();
          emit(PurchaseListLoadedState(items: updatedLists));
        }
      },
    );
  }

  FutureOr<void> _onRemovePurchaseList(
    RemovePurchaseListEvent event,
    Emitter<PurchaseListState> emit,
  ) async {
    final result = await removePurchaseListUsecase(event.id);
    result.fold(
      (failure) {
        if (state is PurchaseListLoadedState) {
          emit(PurchaseListErrorState(message: failure.toString()));
          add(GetAllPurchaseItemsEvent());
        } else {
          emit(PurchaseListErrorState(message: failure.toString()));
        }
      },
      (_) {
        _eventBus.fire(RemovePurchaseListEvent(id: event.id));
        if (state is PurchaseListLoadedState) {
          final currentState = state as PurchaseListLoadedState;
          final updatedLists = currentState.items
              .where((list) => list.id != event.id)
              .toList();
          emit(PurchaseListLoadedState(items: updatedLists));
        }
      },
    );
  }
}
