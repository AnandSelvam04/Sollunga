import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// Shows one practice reminder a day at the time the learner picks.
///
/// The app talks to this interface rather than to the plugin directly, so
/// tests can swap in a fake.
abstract class Reminders {
  /// Sets the daily reminder for [hour]:[minute], replacing any earlier one.
  /// Returns false when the phone doesn't allow notifications.
  Future<bool> scheduleDaily(int hour, int minute);

  /// Turns the daily reminder off.
  Future<void> cancel();
}

/// [Reminders] that does nothing, for places with no notifications.
class NoReminders implements Reminders {
  const NoReminders();

  @override
  Future<bool> scheduleDaily(int hour, int minute) async => false;

  @override
  Future<void> cancel() async {}
}

/// [Reminders] backed by the phone's own notifications.
class DeviceReminders implements Reminders {
  DeviceReminders({FlutterLocalNotificationsPlugin? plugin})
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _ready = false;

  static const int _id = 7;
  static const String title = 'Time for English';
  static const String body =
      "Today's plan takes 5 minutes. Keep your streak going!";

  static const NotificationDetails _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'daily_practice',
      'Daily practice',
      channelDescription: 'One reminder a day to do your English plan',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
    ),
  );

  Future<bool> _init() async {
    if (_ready) return true;
    try {
      tzdata.initializeTimeZones();
      await _plugin.initialize(const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ));
      _ready = true;
    } catch (e) {
      debugPrint('Reminders unavailable: $e');
    }
    return _ready;
  }

  /// The next time the clock shows [hour]:[minute], in UTC.
  ///
  /// The reminder is set in UTC and repeats at the same time each day, so it
  /// rings at the chosen local time without needing the phone's time zone
  /// name. The app sets it again every time it opens.
  @visibleForTesting
  static DateTime nextFire(DateTime now, int hour, int minute) {
    var at = DateTime(now.year, now.month, now.day, hour, minute);
    if (!at.isAfter(now)) at = at.add(const Duration(days: 1));
    return at.toUtc();
  }

  @override
  Future<bool> scheduleDaily(int hour, int minute) async {
    if (!await _init()) return false;
    try {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      final allowed = await android?.requestNotificationsPermission() ?? true;
      if (!allowed) return false;
      await _plugin.cancel(_id);
      final at = nextFire(DateTime.now(), hour, minute);
      await _plugin.zonedSchedule(
        _id,
        title,
        body,
        tz.TZDateTime.from(at, tz.UTC),
        _details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time,
      );
      return true;
    } catch (e) {
      debugPrint('Could not set the reminder: $e');
      return false;
    }
  }

  @override
  Future<void> cancel() async {
    if (!await _init()) return;
    try {
      await _plugin.cancel(_id);
    } catch (e) {
      debugPrint('Could not cancel the reminder: $e');
    }
  }
}
