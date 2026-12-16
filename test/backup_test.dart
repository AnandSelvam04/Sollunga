import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sollunga/data/word_bank.dart';
import 'package:sollunga/models/game_mode.dart';
import 'package:sollunga/services/progress_backup.dart';
import 'package:sollunga/state/progress_controller.dart';
import 'package:sollunga/state/srs_controller.dart';

Future<SharedPreferences> _prefs(Map<String, Object> values) async {
  SharedPreferences.setMockInitialValues(values);
  return SharedPreferences.getInstance();
}

void main() {
  test('a backup holds progress but not the reminder setting', () async {
    final prefs = await _prefs({
      'xp': 320,
      'day_streak': 4,
      'last_active_day': '2026-12-12',
      'best_meaning': 7,
      'grammar_best_present-simple': 5,
      'plan_done': ['lesson'],
      'reminder_on': true,
      'reminder_hour': 7,
      'something_else': 'x',
    });

    final text = ProgressBackup.export(prefs, now: DateTime.utc(2026, 12, 13));
    final json = jsonDecode(text) as Map<String, dynamic>;

    expect(json['app'], 'sollunga');
    expect(json['version'], ProgressBackup.version);
    expect(json['createdAt'], '2026-12-13T00:00:00.000Z');
    expect(json['data'], {
      'best_meaning': 7,
      'day_streak': 4,
      'grammar_best_present-simple': 5,
      'last_active_day': '2026-12-12',
      'plan_done': ['lesson'],
      'xp': 320,
    });
  });

  test('restoring replaces progress and keeps the reminder', () async {
    final source = await _prefs({
      'xp': 900,
      'best_spelling': 8,
      'plan_done': ['lesson', 'sound'],
    });
    final text = ProgressBackup.export(source);

    final target = await _prefs({
      'xp': 10,
      'listen_best_station': 3,
      'reminder_on': true,
    });
    final count = await ProgressBackup.restore(target, text);

    expect(count, 3);
    expect(target.getInt('xp'), 900);
    expect(target.getInt('best_spelling'), 8);
    expect(target.getStringList('plan_done'), ['lesson', 'sound']);
    // Progress that isn't in the backup is cleared, the reminder stays.
    expect(target.containsKey('listen_best_station'), isFalse);
    expect(target.getBool('reminder_on'), isTrue);
  });

  test('restored progress shows after the controllers reload', () async {
    final word = WordBank.words.first;
    final source = await _prefs({});
    final srs = SrsController(prefs: source);
    await srs.recordResult(word, correct: true);
    await source.setInt('xp', 450);
    await source.setInt('best_meaning', 6);
    final text = ProgressBackup.export(source);

    final target = await _prefs({'xp': 5});
    final progress = ProgressController(prefs: target);
    final targetSrs = SrsController(prefs: target);
    await Future<void>.delayed(Duration.zero);
    expect(progress.xp, 5);

    await ProgressBackup.restore(target, text);
    await progress.reload();
    await targetSrs.reload();

    expect(progress.xp, 450);
    expect(progress.level, 4);
    expect(progress.bestScore(GameMode.meaning), 6);
    expect(targetSrs.learnedCount, 1);
    expect(targetSrs.memoryFor(word.id).correct, 1);
  });

  group('text that is not a backup is refused', () {
    Future<void> expectRefused(String text, String message) async {
      final prefs = await _prefs({'xp': 77});
      await expectLater(
        ProgressBackup.restore(prefs, text),
        throwsA(isA<FormatException>()
            .having((e) => e.message, 'message', contains(message))),
      );
      // Nothing changed.
      expect(prefs.getInt('xp'), 77);
    }

    test('random text', () => expectRefused('hello', "isn't a Sollunga"));
    test(
        'another app',
        () =>
            expectRefused('{"app":"other","version":1,"data":{}}', "isn't a"));
    test(
        'a newer backup',
        () => expectRefused(
            '{"app":"sollunga","version":99,"data":{}}', 'newer Sollunga'));
    test('no progress',
        () => expectRefused('{"app":"sollunga","version":1}', 'no progress'));
    test(
        'a damaged value',
        () => expectRefused(
            '{"app":"sollunga","version":1,"data":{"xp":{"a":1}}}', 'damaged'));
  });

  test('unknown keys in a backup are ignored', () async {
    final prefs = await _prefs({});
    final count = await ProgressBackup.restore(prefs,
        '{"app":"sollunga","version":1,"data":{"xp":12,"reminder_on":true}}');
    expect(count, 1);
    expect(prefs.getInt('xp'), 12);
    expect(prefs.containsKey('reminder_on'), isFalse);
  });

  test('a backup carries the streak freeze', () async {
    final source = await _prefs({
      'day_streak': 6,
      'last_active_day': '2026-12-09',
      'streak_freeze_week': '2026-12-07',
      'streak_frozen_day': '2026-12-09',
    });
    final text = ProgressBackup.export(source);
    final data = (jsonDecode(text) as Map<String, dynamic>)['data'] as Map;
    expect(data['streak_freeze_week'], '2026-12-07');
    expect(data['streak_frozen_day'], '2026-12-09');

    final target = await _prefs({'day_streak': 1});
    final progress = ProgressController(
        prefs: target, clock: () => DateTime(2026, 12, 10, 9));
    await Future<void>.delayed(Duration.zero);
    expect(progress.freezesLeft, 1);

    await ProgressBackup.restore(target, text);
    await progress.reload();

    expect(target.getString('streak_freeze_week'), '2026-12-07');
    expect(progress.freezesLeft, 0);
    expect(progress.frozenDay, '2026-12-09');
    expect(progress.dayStreak, 6);
  });
}
