/// Supported recurrence cadences for scheduled shopping trips.
enum ScheduleRecurrence {
  none,
  weekly,
  biweekly,
  monthly;

  /// Storage string persisted in SQLite `purchase_schedules.recurrence_rule`.
  String get storageValue {
    switch (this) {
      case ScheduleRecurrence.none:
        return 'none';
      case ScheduleRecurrence.weekly:
        return 'weekly';
      case ScheduleRecurrence.biweekly:
        return 'biweekly';
      case ScheduleRecurrence.monthly:
        return 'monthly';
    }
  }

  /// Human-readable label shown in UI selectors and badges.
  String get label {
    switch (this) {
      case ScheduleRecurrence.none:
        return 'One-time';
      case ScheduleRecurrence.weekly:
        return 'Weekly';
      case ScheduleRecurrence.biweekly:
        return 'Bi-weekly';
      case ScheduleRecurrence.monthly:
        return 'Monthly';
    }
  }

  /// Parses a stored recurrence value into [ScheduleRecurrence].
  static ScheduleRecurrence fromStorage(String? value) {
    switch (value?.trim().toLowerCase()) {
      case 'weekly':
        return ScheduleRecurrence.weekly;
      case 'biweekly':
        return ScheduleRecurrence.biweekly;
      case 'monthly':
        return ScheduleRecurrence.monthly;
      case 'none':
      default:
        return ScheduleRecurrence.none;
    }
  }

  /// Computes the next occurrence timestamp from [from], clamping month-end days.
  DateTime nextOccurrence(DateTime from) {
    switch (this) {
      case ScheduleRecurrence.none:
        return from;
      case ScheduleRecurrence.weekly:
        return DateTime(
          from.year,
          from.month,
          from.day + 7,
          from.hour,
          from.minute,
          from.second,
          from.millisecond,
          from.microsecond,
        );
      case ScheduleRecurrence.biweekly:
        return DateTime(
          from.year,
          from.month,
          from.day + 14,
          from.hour,
          from.minute,
          from.second,
          from.millisecond,
          from.microsecond,
        );
      case ScheduleRecurrence.monthly:
        final nextMonthTotal = from.month + 1;
        final targetYear = from.year + (nextMonthTotal - 1) ~/ 12;
        final targetMonth = ((nextMonthTotal - 1) % 12) + 1;
        final maxDayInMonth = DateTime(targetYear, targetMonth + 1, 0).day;
        final clampedDay =
            from.day > maxDayInMonth ? maxDayInMonth : from.day;
        return DateTime(
          targetYear,
          targetMonth,
          clampedDay,
          from.hour,
          from.minute,
          from.second,
          from.millisecond,
          from.microsecond,
        );
    }
  }
}
