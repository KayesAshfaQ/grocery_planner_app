import 'package:add_2_calendar/add_2_calendar.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/purchase_schedule.dart';

/// Contract for exporting a [PurchaseSchedule] to an external calendar.
abstract class CalendarExportService {
  /// Exports [schedule] to the user's device calendar.
  ///
  /// Returns `true` if the calendar intent/dialog was launched successfully.
  Future<bool> exportSchedule(PurchaseSchedule schedule);
}

/// Device calendar exporter backed by the `add_2_calendar` plugin.
class DeviceCalendarExportService implements CalendarExportService {
  static const Duration _defaultDuration = Duration(hours: 1);

  const DeviceCalendarExportService();

  @override
  Future<bool> exportSchedule(PurchaseSchedule schedule) async {
    try {
      final listName = schedule.purchaseList?.name?.trim();
      final title = (listName != null && listName.isNotEmpty)
          ? listName
          : 'Grocery Shopping Trip';

      final descriptionParts = <String>[];
      final items = schedule.purchaseList?.purchaseItems ?? const [];
      if (items.isNotEmpty) {
        final purchasedCount = items.where((item) => item.isPurchased).length;
        final itemWord = items.length == 1 ? 'item' : 'items';
        descriptionParts.add(
          'Items: ${items.length} $itemWord ($purchasedCount purchased)',
        );
      }

      final note = schedule.note?.trim();
      if (note != null && note.isNotEmpty) {
        descriptionParts.add(note);
      }

      final event = Event(
        title: title,
        description: descriptionParts.join('\n'),
        location: schedule.storeAddress?.trim() ?? '',
        startDate: schedule.marketDate,
        endDate: schedule.marketDate.add(_defaultDuration),
      );

      return await Add2Calendar.addEvent2Cal(event);
    } catch (_) {
      return false;
    }
  }
}
