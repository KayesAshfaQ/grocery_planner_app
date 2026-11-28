part of 'schedule_bloc.dart';

/// Base class for all shopping schedule BLoC events.
abstract class ScheduleEvent extends Equatable {
  const ScheduleEvent();

  @override
  List<Object?> get props => [];
}

/// Loads all schedules and available purchase lists.
class LoadSchedulesEvent extends ScheduleEvent {
  const LoadSchedulesEvent();
}

/// Adds a new shopping schedule.
class AddScheduleEvent extends ScheduleEvent {
  final PurchaseSchedule schedule;

  const AddScheduleEvent({required this.schedule});

  @override
  List<Object?> get props => [schedule];
}

/// Updates an existing shopping schedule.
class UpdateScheduleEvent extends ScheduleEvent {
  final PurchaseSchedule schedule;

  const UpdateScheduleEvent({required this.schedule});

  @override
  List<Object?> get props => [schedule];
}

/// Deletes a shopping schedule by ID.
class DeleteScheduleEvent extends ScheduleEvent {
  final int id;

  const DeleteScheduleEvent({required this.id});

  @override
  List<Object?> get props => [id];
}

/// Toggles the completion state of a shopping schedule.
class ToggleScheduleCompletionEvent extends ScheduleEvent {
  final PurchaseSchedule schedule;

  const ToggleScheduleCompletionEvent({required this.schedule});

  @override
  List<Object?> get props => [schedule];
}

/// Exports a shopping schedule to the device calendar.
class ExportScheduleToCalendarEvent extends ScheduleEvent {
  final PurchaseSchedule schedule;

  const ExportScheduleToCalendarEvent({required this.schedule});

  @override
  List<Object?> get props => [schedule];
}

/// Internal cross-BLoC app event fired whenever schedules change.
class ScheduleChangedAppEvent implements AppEvent {
  final int sourceHashCode;

  const ScheduleChangedAppEvent({required this.sourceHashCode});
}
