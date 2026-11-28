import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:grocery_planner_app/core/event/app_event_bus.dart';
import 'package:grocery_planner_app/features/purchase_list/presentation/blocs/purchase_list/purchase_list_bloc.dart'
    show AddPurchaseListEvent;
import 'package:grocery_planner_app/features/purchase_list/presentation/blocs/purchase_list_editor/purchase_list_editor_bloc.dart'
    show
        AddItemToPurchaseListEvent,
        AddMultipleItemsToPurchaseListEvent,
        RemoveItemFromPurchaseListEvent,
        UpdatePurchaseItemEvent;
import 'package:grocery_planner_app/features/reports/domain/entities/spending_report.dart';
import 'package:grocery_planner_app/features/reports/domain/usecases/get_spending_report_usecase.dart';

part 'reports_event.dart';
part 'reports_state.dart';

/// BLoC managing spending analytics reports, period switching, date navigation,
/// and live refresh via [AppEventBus].
class ReportsBloc extends Bloc<ReportsEvent, ReportsState> {
  final GetSpendingReportUsecase getSpendingReportUsecase;
  final AppEventBus _eventBus;
  late final StreamSubscription<AppEvent> _eventSubscription;

  ReportPeriod _currentPeriod = ReportPeriod.weekly;
  DateTime _currentReferenceDate = DateTime.now();

  ReportsBloc({
    required this.getSpendingReportUsecase,
    required AppEventBus eventBus,
  })  : _eventBus = eventBus,
        super(const ReportsInitialState()) {
    on<LoadSpendingReportEvent>(_onLoadSpendingReport);
    on<ChangeReportPeriodEvent>(_onChangeReportPeriod);
    on<NavigateReportDateEvent>(_onNavigateReportDate);

    _eventSubscription = _eventBus.stream.listen((event) {
      if (event is AddItemToPurchaseListEvent ||
          event is RemoveItemFromPurchaseListEvent ||
          event is UpdatePurchaseItemEvent ||
          event is AddMultipleItemsToPurchaseListEvent ||
          event is AddPurchaseListEvent) {
        add(LoadSpendingReportEvent(
          period: _currentPeriod,
          referenceDate: _currentReferenceDate,
          isRefresh: true,
        ));
      }
    });
  }

  /// Current active report period.
  ReportPeriod get currentPeriod => _currentPeriod;

  /// Current reference date anchoring the active report range.
  DateTime get currentReferenceDate => _currentReferenceDate;

  FutureOr<void> _onLoadSpendingReport(
    LoadSpendingReportEvent event,
    Emitter<ReportsState> emit,
  ) async {
    _currentPeriod = event.period;
    if (event.referenceDate != null) {
      _currentReferenceDate = event.referenceDate!;
    } else if (!event.isRefresh) {
      _currentReferenceDate = DateTime.now();
    }

    await _fetchAndEmitReport(emit);
  }

  FutureOr<void> _onChangeReportPeriod(
    ChangeReportPeriodEvent event,
    Emitter<ReportsState> emit,
  ) async {
    if (event.period == _currentPeriod && state is ReportsLoadedState) {
      return;
    }
    _currentPeriod = event.period;
    await _fetchAndEmitReport(emit);
  }

  FutureOr<void> _onNavigateReportDate(
    NavigateReportDateEvent event,
    Emitter<ReportsState> emit,
  ) async {
    if (event.delta == 0) return;

    if (_currentPeriod == ReportPeriod.weekly) {
      _currentReferenceDate = DateTime(
        _currentReferenceDate.year,
        _currentReferenceDate.month,
        _currentReferenceDate.day + (event.delta * 7),
      );
    } else {
      // Anchor to day 1 to avoid month-length overflow (e.g., Jan 31 + 1 month).
      _currentReferenceDate = DateTime(
        _currentReferenceDate.year,
        _currentReferenceDate.month + event.delta,
        1,
      );
    }

    await _fetchAndEmitReport(emit);
  }

  Future<void> _fetchAndEmitReport(Emitter<ReportsState> emit) async {
    final currentState = state;
    if (currentState is ReportsLoadedState) {
      emit(currentState.copyWith(isRefreshing: true));
    } else {
      emit(const ReportsLoadingState());
    }

    final result = await getSpendingReportUsecase(
      period: _currentPeriod,
      referenceDate: _currentReferenceDate,
    );

    result.fold(
      (failure) => emit(ReportsErrorState(failure.message)),
      (report) => emit(ReportsLoadedState(report, isRefreshing: false)),
    );
  }

  @override
  Future<void> close() {
    _eventSubscription.cancel();
    return super.close();
  }
}
