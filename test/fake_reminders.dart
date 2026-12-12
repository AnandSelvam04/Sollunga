import 'package:sollunga/services/reminders.dart';

/// Records the reminders the app asked for, without any notifications.
class FakeReminders implements Reminders {
  FakeReminders({this.allowed = true});

  /// Whether the phone "allows" notifications.
  bool allowed;

  /// Each time asked for, as hour and minute.
  final List<(int, int)> scheduled = [];
  int cancels = 0;

  @override
  Future<bool> scheduleDaily(int hour, int minute) async {
    if (!allowed) return false;
    scheduled.add((hour, minute));
    return true;
  }

  @override
  Future<void> cancel() async => cancels++;
}
