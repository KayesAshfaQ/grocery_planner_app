import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:grocery_planner_app/core/event/app_event_bus.dart';
import 'package:grocery_planner_app/core/services/calendar_export_service.dart';
import 'package:grocery_planner_app/features/purchase_list/domain/usecases/get_purchase_list_usecase.dart';
import 'package:grocery_planner_app/features/purchase_list/presentation/blocs/purchase_list/purchase_list_bloc.dart'
    as purchase_list_bloc;
import 'package:grocery_planner_app/features/purchase_list/presentation/blocs/purchase_list_editor/purchase_list_editor_bloc.dart'
    as editor_bloc;
import 'package:grocery_planner_app/features/schedule/domain/usecases/get_schedules_usecase.dart';
import 'package:grocery_planner_app/features/schedule/domain/usecases/manage_schedule_usecase.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/purchase_list.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/purchase_schedule.dart';

part 'schedule_event.dart';
part 'schedule_state.dart';

/// BLoC managing shopping schedules, linked purchase lists, and calendar export.
class ScheduleBloc extends Bloc<ScheduleEvent, ScheduleState> {
  final GetSchedulesUsecase getSchedulesUsecase;
  final ManageScheduleUsecase manageScheduleUsecase;
  final GetPurchaseListUsecase getPurchaseListUsecase;
  final CalendarExportService calendarExportService;
  final AppEventBus _eventBus;
  late final StreamSubscription<AppEvent> _eventSubscription;

  ScheduleBloc({
    required this.getSchedulesUsecase,
    required this.manageScheduleUsecase,
    required this.getPurchaseListUsecase,
    required this.calendarExportService,
    required AppEventBus eventBus,
  })  : _eventBus = eventBus,
        super(const ScheduleInitialState()) {
    on<LoadSchedulesEvent>(_onLoadSchedules);
    on<AddScheduleEvent>(_onAddSchedule);
    on<UpdateScheduleEvent>(_onUpdateSchedule);
    on<DeleteScheduleEvent>(_onDeleteSchedule);
    on<ToggleScheduleCompletionEvent>(_onToggleScheduleCompletion);
    on<ExportScheduleToCalendarEvent>(_onExportScheduleToCalendar);

    _eventSubscription = _eventBus.stream.listen((event) {
      if (event is ScheduleChangedAppEvent) {
        if (event.sourceHashCode != hashCode) {
          add(const LoadSchedulesEvent());
        }
      } else if (event is purchase_list_bloc.AddPurchaseListEvent ||
          event is editor_bloc.AddPurchaseListEvent ||
          event is editor_bloc.AddItemToPurchaseListEvent ||
          event is editor_bloc.RemoveItemFromPurchaseListEvent ||
          event is editor_bloc.UpdatePurchaseItemEvent ||
          event is editor_bloc.AddMultipleItemsToPurchaseListEvent) {
        add(const LoadSchedulesEvent());
      }
    });
  }

  @override
  Future<void> close() {
    _eventSubscription.cancel();
    return super.close();
  }

  List<PurchaseSchedule> _sortSchedules(List<PurchaseSchedule> schedules) {
    final sorted = List<PurchaseSchedule>.from(schedules);
    sorted.sort((a, b) {
      if (a.isCompleted != b.isCompleted) {
        return a.isCompleted ? 1 : -1;
      }
      return a.marketDate.compareTo(b.marketDate);
    });
    return sorted;
  }

  Future<void> _onLoadSchedules(
    LoadSchedulesEvent event,
    Emitter<ScheduleState> emit,
  ) async {
    if (state is! ScheduleLoadedState) {
      emit(const ScheduleLoadingState());
    }

    final schedulesResult = await getSchedulesUsecase();
    final listsResult = await getPurchaseListUsecase();

    final availableLists = listsResult.fold<List<PurchaseList>>(
      (_) => state is ScheduleLoadedState
          ? (state as ScheduleLoadedState).availableLists
          : const [],
      (lists) => lists,
    );

    schedulesResult.fold(
      (failure) => emit(ScheduleErrorState(message: failure.message)),
      (schedules) => emit(
        ScheduleLoadedState(
          schedules: _sortSchedules(schedules),
          availableLists: availableLists,
        ),
      ),
    );
  }

  Future<void> _onAddSchedule(
    AddScheduleEvent event,
    Emitter<ScheduleState> emit,
  ) async {
    final result = await manageScheduleUsecase.add(event.schedule);
    result.fold(
      (failure) {
        if (state is ScheduleLoadedState) {
          final currentState = state as ScheduleLoadedState;
          emit(currentState.copyWith(clearFeedback: true));
          emit(
            currentState.copyWith(
              feedbackMessage: failure.message,
              isErrorFeedback: true,
            ),
          );
        } else {
          emit(ScheduleErrorState(message: failure.message));
        }
      },
      (createdSchedule) {
        _eventBus.fire(ScheduleChangedAppEvent(sourceHashCode: hashCode));
        if (state is ScheduleLoadedState) {
          final currentState = state as ScheduleLoadedState;
          final updatedSchedules = _sortSchedules(
            [...currentState.schedules, createdSchedule],
          );
          emit(
            ScheduleLoadedState(
              schedules: updatedSchedules,
              availableLists: currentState.availableLists,
              feedbackMessage: 'Shopping trip scheduled',
              isErrorFeedback: false,
            ),
          );
        } else {
          add(const LoadSchedulesEvent());
        }
      },
    );
  }

  Future<void> _onUpdateSchedule(
    UpdateScheduleEvent event,
    Emitter<ScheduleState> emit,
  ) async {
    final result = await manageScheduleUsecase.update(event.schedule);
    result.fold(
      (failure) {
        if (state is ScheduleLoadedState) {
          final currentState = state as ScheduleLoadedState;
          emit(currentState.copyWith(clearFeedback: true));
          emit(
            currentState.copyWith(
              feedbackMessage: failure.message,
              isErrorFeedback: true,
            ),
          );
        } else {
          emit(ScheduleErrorState(message: failure.message));
        }
      },
      (updatedSchedule) {
        _eventBus.fire(ScheduleChangedAppEvent(sourceHashCode: hashCode));
        if (state is ScheduleLoadedState) {
          final currentState = state as ScheduleLoadedState;
          final updatedSchedules = _sortSchedules(
            currentState.schedules
                .map((s) => s.id == updatedSchedule.id ? updatedSchedule : s)
                .toList(),
          );
          emit(
            ScheduleLoadedState(
              schedules: updatedSchedules,
              availableLists: currentState.availableLists,
              feedbackMessage: 'Schedule updated',
              isErrorFeedback: false,
            ),
          );
        } else {
          add(const LoadSchedulesEvent());
        }
      },
    );
  }

  Future<void> _onDeleteSchedule(
    DeleteScheduleEvent event,
    Emitter<ScheduleState> emit,
  ) async {
    final result = await manageScheduleUsecase.delete(event.id);
    result.fold(
      (failure) {
        if (state is ScheduleLoadedState) {
          final currentState = state as ScheduleLoadedState;
          emit(currentState.copyWith(clearFeedback: true));
          emit(
            currentState.copyWith(
              feedbackMessage: failure.message,
              isErrorFeedback: true,
            ),
          );
        } else {
          emit(ScheduleErrorState(message: failure.message));
        }
      },
      (_) {
        _eventBus.fire(ScheduleChangedAppEvent(sourceHashCode: hashCode));
        if (state is ScheduleLoadedState) {
          final currentState = state as ScheduleLoadedState;
          final updatedSchedules = currentState.schedules
              .where((schedule) => schedule.id != event.id)
              .toList();
          emit(
            ScheduleLoadedState(
              schedules: updatedSchedules,
              availableLists: currentState.availableLists,
              feedbackMessage: 'Schedule deleted',
              isErrorFeedback: false,
            ),
          );
        } else {
          add(const LoadSchedulesEvent());
        }
      },
    );
  }

  Future<void> _onToggleScheduleCompletion(
    ToggleScheduleCompletionEvent event,
    Emitter<ScheduleState> emit,
  ) async {
    final result = await manageScheduleUsecase.toggleCompleted(event.schedule);
    result.fold(
      (failure) {
        if (state is ScheduleLoadedState) {
          final currentState = state as ScheduleLoadedState;
          emit(currentState.copyWith(clearFeedback: true));
          emit(
            currentState.copyWith(
              feedbackMessage: failure.message,
              isErrorFeedback: true,
            ),
          );
        } else {
          emit(ScheduleErrorState(message: failure.message));
        }
      },
      (updatedSchedule) {
        _eventBus.fire(ScheduleChangedAppEvent(sourceHashCode: hashCode));
        if (state is ScheduleLoadedState) {
          final currentState = state as ScheduleLoadedState;
          final updatedSchedules = _sortSchedules(
            currentState.schedules
                .map((s) => s.id == updatedSchedule.id ? updatedSchedule : s)
                .toList(),
          );
          emit(
            ScheduleLoadedState(
              schedules: updatedSchedules,
              availableLists: currentState.availableLists,
              feedbackMessage: updatedSchedule.isCompleted
                  ? 'Trip marked as completed'
                  : 'Trip moved back to upcoming',
              isErrorFeedback: false,
            ),
          );
        } else {
          add(const LoadSchedulesEvent());
        }
      },
    );
  }

  Future<void> _onExportScheduleToCalendar(
    ExportScheduleToCalendarEvent event,
    Emitter<ScheduleState> emit,
  ) async {
    final exported = await calendarExportService.exportSchedule(event.schedule);
    if (state is ScheduleLoadedState) {
      final currentState = state as ScheduleLoadedState;
      emit(currentState.copyWith(clearFeedback: true));
      emit(
        currentState.copyWith(
          feedbackMessage: exported
              ? 'Opened device calendar'
              : 'Could not open device calendar',
          isErrorFeedback: !exported,
        ),
      );
    }
  }
}
