import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:grocery_planner_app/core/services/user_settings_service.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Contract for scheduling and canceling local shopping trip reminders.
abstract class NotificationService {
  /// Initializes the notification subsystem and timezone database.
  Future<void> initialize();

  /// Schedules a shopping reminder notification at [scheduledAt].
  Future<void> scheduleShoppingReminder({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledAt,
    String? payload,
  });

  /// Cancels any pending reminder notification with the given [id].
  Future<void> cancelReminder(int id);

  /// Cancels all scheduled reminder notifications.
  Future<void> cancelAllReminders();
}

/// Local notification implementation backed by [FlutterLocalNotificationsPlugin].
class LocalNotificationService implements NotificationService {
  static const String _channelId = 'shopping_schedule_reminders';
  static const String _channelName = 'Shopping Reminders';
  static const String _channelDescription =
      'Notifications for scheduled grocery shopping trips';

  final UserSettingsService _userSettingsService;
  final FlutterLocalNotificationsPlugin _plugin;
  bool _isInitialized = false;

  LocalNotificationService({
    required UserSettingsService userSettingsService,
    FlutterLocalNotificationsPlugin? plugin,
  })  : _userSettingsService = userSettingsService,
        _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  @override
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      tz_data.initializeTimeZones();
      const initializationSettings = InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(),
      );
      await _plugin.initialize(settings: initializationSettings);
      _isInitialized = true;
    } catch (_) {
      // Gracefully degrade on unsupported/headless platforms or denied permissions.
    }
  }

  @override
  Future<void> scheduleShoppingReminder({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledAt,
    String? payload,
  }) async {
    if (!_userSettingsService.notificationsEnabled) {
      return;
    }

    if (!scheduledAt.isAfter(DateTime.now())) {
      return;
    }

    try {
      if (!_isInitialized) {
        await initialize();
      }

      final tzDateTime = tz.TZDateTime.from(scheduledAt, tz.local);
      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: _channelDescription,
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      );

      await _plugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: tzDateTime,
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: payload,
      );
    } catch (_) {
      // Gracefully degrade on unsupported/headless platforms or denied permissions.
    }
  }

  @override
  Future<void> cancelReminder(int id) async {
    try {
      await _plugin.cancel(id: id);
    } catch (_) {
      // Gracefully degrade on unsupported/headless platforms.
    }
  }

  @override
  Future<void> cancelAllReminders() async {
    try {
      await _plugin.cancelAll();
    } catch (_) {
      // Gracefully degrade on unsupported/headless platforms.
    }
  }
}
