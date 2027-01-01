import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Turns the learner's progress into a short piece of text they can keep
/// somewhere safe (a note, a message to themselves) and puts it back later,
/// for example on a new phone.
///
/// Only Sollunga's own progress is copied: XP, streaks, best scores, review
/// history and today's plan. The reminder setting stays with the phone,
/// because a reminder has to be allowed again on each device.
class ProgressBackup {
  ProgressBackup._();

  /// Written into every backup so a stray piece of text isn't mistaken for
  /// one.
  static const String appId = 'sollunga';

  /// Bumped if the backup layout ever changes.
  static const int version = 1;

  static const Set<String> _keys = {
    'xp',
    'streak',
    'day_streak',
    'best_day_streak',
    'last_active_day',
    'today_xp',
    'today_xp_day',
    'streak_freeze_week',
    'streak_frozen_day',
    'daily_goal',
    'xp_history',
    'speed_best',
    'weekly_challenges_done',
    'voice_speed',
    'learning_goal',
    'lesson_slips_v1',
    'srs_memories_v1',
    'plan_day',
    'plan_done',
    'plan_lesson',
    'plan_sound',
    'plan_steps',
    'plan_practice',
    'plan_practice_item',
  };

  static const List<String> _prefixes = [
    'best_',
    'grammar_best_',
    'listen_best_',
    'pattern_best_',
    'story_done_',
    'level_',
  ];

  /// Whether [key] holds progress that belongs in a backup.
  static bool isProgressKey(String key) =>
      _keys.contains(key) || _prefixes.any(key.startsWith);

  /// Every saved progress value, by its storage key.
  static Map<String, Object> collect(SharedPreferences prefs) {
    final keys = prefs.getKeys().where(isProgressKey).toList()..sort();
    return {
      for (final key in keys)
        if (prefs.get(key) case final Object value) key: value,
    };
  }

  /// The learner's progress as backup text.
  static String export(SharedPreferences prefs, {DateTime? now}) {
    return jsonEncode({
      'app': appId,
      'version': version,
      'createdAt': (now ?? DateTime.now()).toUtc().toIso8601String(),
      'data': collect(prefs),
    });
  }

  /// Reads backup [text] and checks it, without changing anything.
  ///
  /// Throws a [FormatException] with a message fit to show the learner when
  /// the text isn't a Sollunga backup.
  static Map<String, Object> parse(String text) {
    final Object? decoded;
    try {
      decoded = jsonDecode(text.trim());
    } on FormatException {
      throw const FormatException(
          "This isn't a Sollunga backup. Paste the whole text you copied.");
    }
    if (decoded is! Map || decoded['app'] != appId) {
      throw const FormatException("This isn't a Sollunga backup.");
    }
    final v = decoded['version'];
    if (v is! int || v > version) {
      throw const FormatException(
          'This backup is from a newer Sollunga. Update the app first.');
    }
    final data = decoded['data'];
    if (data is! Map) {
      throw const FormatException('This backup has no progress in it.');
    }
    final values = <String, Object>{};
    data.forEach((key, value) {
      if (key is! String || !isProgressKey(key)) return;
      final clean = _clean(value);
      if (clean == null) {
        throw FormatException('This backup is damaged (at "$key").');
      }
      values[key] = clean;
    });
    return values;
  }

  /// Replaces the saved progress with the backup in [text] and returns how
  /// many values were restored. Nothing changes if the text isn't a valid
  /// backup.
  static Future<int> restore(SharedPreferences prefs, String text) async {
    final values = parse(text);
    for (final key in prefs.getKeys().where(isProgressKey).toList()) {
      await prefs.remove(key);
    }
    for (final MapEntry(:key, :value) in values.entries) {
      switch (value) {
        case final int v:
          await prefs.setInt(key, v);
        case final double v:
          await prefs.setDouble(key, v);
        case final bool v:
          await prefs.setBool(key, v);
        case final String v:
          await prefs.setString(key, v);
        case final List<String> v:
          await prefs.setStringList(key, v);
      }
    }
    return values.length;
  }

  /// A value [SharedPreferences] can store, or null.
  static Object? _clean(Object? value) => switch (value) {
        int() || double() || bool() || String() => value,
        List() when value.every((e) => e is String) => List<String>.from(value),
        _ => null,
      };
}
