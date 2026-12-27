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
  DeviceReminders({FlutterLocalNotificationsPlugin? plugin, this.bodyFor})
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;

  /// The text for the reminder on a given day, such as that day's word.
  /// When set, the next [daysAhead] reminders each get their own text, and
  /// the plain daily reminder takes over after them.
  final String Function(DateTime day)? bodyFor;

  /// How many days of reminders get their own text.
  static const int daysAhead = 14;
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
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        ),
      );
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
      await _cancelAll();
      var at = nextFire(DateTime.now(), hour, minute);
      final textFor = bodyFor;
      if (textFor != null) {
        // One reminder for each of the next days, each with its own word.
        // The app sets them again every time it opens.
        for (var i = 0; i < daysAhead; i++) {
          final day = at.toLocal();
          await _plugin.zonedSchedule(
            id: _id + 1 + i,
            title: title,
            body: textFor(day),
            scheduledDate: tz.TZDateTime.from(at, tz.UTC),
            notificationDetails: _details,
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          );
          at = at.add(const Duration(days: 1));
        }
      }
      // The plain reminder repeats every day after those.
      await _plugin.zonedSchedule(
        id: _id,
        title: title,
        body: body,
        scheduledDate: tz.TZDateTime.from(at, tz.UTC),
        notificationDetails: _details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
      return true;
    } catch (e) {
      debugPrint('Could not set the reminder: $e');
      return false;
    }
  }

  Future<void> _cancelAll() async {
    for (var i = 0; i <= daysAhead; i++) {
      await _plugin.cancel(id: _id + i);
    }
  }

  @override
  Future<void> cancel() async {
    if (!await _init()) return;
    try {
      await _cancelAll();
    } catch (e) {
      debugPrint('Could not cancel the reminder: $e');
    }
  }
}
