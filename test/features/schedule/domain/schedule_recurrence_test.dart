import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/schedule_recurrence.dart';

void main() {
  group('ScheduleRecurrence', () {
    test('storageValue and fromStorage round-trip cleanly', () {
      for (final cadence in ScheduleRecurrence.values) {
        expect(ScheduleRecurrence.fromStorage(cadence.storageValue), cadence);
      }
      expect(ScheduleRecurrence.fromStorage(null), ScheduleRecurrence.none);
      expect(
        ScheduleRecurrence.fromStorage('unknown'),
        ScheduleRecurrence.none,
      );
    });

    test('weekly and biweekly advance exact calendar days preserving time', () {
      final base = DateTime(2026, 5, 1, 10, 30);
      expect(
        ScheduleRecurrence.weekly.nextOccurrence(base),
        DateTime(2026, 5, 8, 10, 30),
      );
      expect(
        ScheduleRecurrence.biweekly.nextOccurrence(base),
        DateTime(2026, 5, 15, 10, 30),
      );
    });

    test('monthly clamps Jan 31 to Feb 28 in non-leap year and Feb 29 in leap year', () {
      final nonLeap = DateTime(2026, 1, 31, 9, 0);
      expect(
        ScheduleRecurrence.monthly.nextOccurrence(nonLeap),
        DateTime(2026, 2, 28, 9, 0),
      );

      final leap = DateTime(2024, 1, 31, 9, 0);
      expect(
        ScheduleRecurrence.monthly.nextOccurrence(leap),
        DateTime(2024, 2, 29, 9, 0),
      );
    });

    test('monthly rolls over December to January of next year', () {
      final dec = DateTime(2026, 12, 15, 18, 0);
      expect(
        ScheduleRecurrence.monthly.nextOccurrence(dec),
        DateTime(2027, 1, 15, 18, 0),
      );
    });
  });
}
