part of 'schedule_bloc.dart';

/// Base class for all shopping schedule states.
abstract class ScheduleState extends Equatable {
  const ScheduleState();

  @override
  List<Object?> get props => [];
}

/// Initial state before any schedules are loaded.
class ScheduleInitialState extends ScheduleState {
  const ScheduleInitialState();
}

/// Loading state shown only on initial load before data is available.
class ScheduleLoadingState extends ScheduleState {
  const ScheduleLoadingState();
}

/// Loaded state containing all schedules and available purchase lists.
class ScheduleLoadedState extends ScheduleState {
  final List<PurchaseSchedule> schedules;
  final List<PurchaseList> availableLists;
  final String? feedbackMessage;
  final bool isErrorFeedback;

  const ScheduleLoadedState({
    required this.schedules,
    required this.availableLists,
    this.feedbackMessage,
    this.isErrorFeedback = false,
  });

  /// Schedules that have not yet been completed.
  List<PurchaseSchedule> get upcomingSchedules =>
      schedules.where((schedule) => !schedule.isCompleted).toList();

  /// Schedules that have been marked as completed.
  List<PurchaseSchedule> get completedSchedules =>
      schedules.where((schedule) => schedule.isCompleted).toList();

  /// Finds a schedule by its [id], or returns `null` if absent.
  PurchaseSchedule? scheduleById(int id) {
    for (final schedule in schedules) {
      if (schedule.id == id) {
        return schedule;
      }
    }
    return null;
  }

  ScheduleLoadedState copyWith({
    List<PurchaseSchedule>? schedules,
    List<PurchaseList>? availableLists,
    String? feedbackMessage,
    bool clearFeedback = false,
    bool? isErrorFeedback,
  }) {
    return ScheduleLoadedState(
      schedules: schedules ?? this.schedules,
      availableLists: availableLists ?? this.availableLists,
      feedbackMessage: clearFeedback
          ? null
          : (feedbackMessage ?? this.feedbackMessage),
      isErrorFeedback: clearFeedback
          ? false
          : (isErrorFeedback ?? this.isErrorFeedback),
    );
  }

  @override
  List<Object?> get props => [
    schedules,
    availableLists,
    feedbackMessage,
    isErrorFeedback,
  ];
}

/// Error state when schedules fail to load.
class ScheduleErrorState extends ScheduleState {
  final String message;

  const ScheduleErrorState({required this.message});

  @override
  List<Object?> get props => [message];
}
