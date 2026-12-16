// Unit tests for tricky words, lesson mistakes, the daily goal and its
// chart, reading speed, tap to hear and badges.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sollunga/data/word_bank.dart';
import 'package:sollunga/models/badge.dart';
import 'package:sollunga/models/grammar_lesson.dart';
import 'package:sollunga/services/progress_backup.dart';
import 'package:sollunga/services/speaker.dart';
import 'package:sollunga/state/lesson_mistakes.dart';
import 'package:sollunga/state/progress_controller.dart';
import 'package:sollunga/state/srs_controller.dart';
import 'package:sollunga/state/voice_settings.dart';
import 'package:sollunga/widgets/tap_to_hear.dart';

import 'fake_speaker.dart';

Future<SharedPreferences> _prefs([Map<String, Object> values = const {}]) {
  SharedPreferences.setMockInitialValues(values);
  return SharedPreferences.getInstance();
}

Future<void> _settle() => Future<void>.delayed(Duration.zero);

const _q1 = GrammarQuestion(
  prompt: 'She ___ to school every day.',
  options: ['go', 'goes', 'going'],
  answer: 'goes',
  why: 'He, she and it take -s.',
);
const _q2 = GrammarQuestion(
  prompt: 'I ___ tea now.',
  options: ['drink', 'am drinking'],
  answer: 'am drinking',
  why: 'Now takes the -ing form.',
);

void main() {
  group('tricky words', () {
    test('lists missed words, most missed first, until mastered again',
        () async {
      final prefs = await _prefs();
      final srs = SrsController(prefs: prefs);
      await _settle();
      final a = WordBank.words[0];
      final b = WordBank.words[1];
      final c = WordBank.words[2];

      await srs.recordResult(a, correct: false);
      await srs.recordResult(b, correct: false);
      await srs.recordResult(b, correct: false);
      await srs.recordResult(c, correct: true); // never missed
      expect(srs.trickyWords().map((w) => w.id), [b.id, a.id]);
      expect(srs.trickyCount, 2);

      // Three right answers in a row take a word off the list.
      for (var i = 0; i < 3; i++) {
        await srs.recordResult(a, correct: true);
      }
      expect(srs.trickyWords().map((w) => w.id), [b.id]);
      expect(srs.trickyWords(limit: 0), isEmpty);
    });
  });

  group('lesson mistakes', () {
    test('a wrong answer is kept, then cleared by two right answers', () async {
      final prefs = await _prefs();
      var now = DateTime(2026, 12, 15, 10);
      final m = LessonMistakes(prefs: prefs, clock: () => now);
      await _settle();

      // A right answer to a question that was never missed changes nothing.
      await m.record(_q1, from: 'Present simple', correct: true);
      expect(m.count, 0);

      await m.record(_q1, from: 'Present simple', correct: false);
      expect(m.count, 1);
      expect(m.dueCount, 1);
      expect(m.fromFor(_q1), 'Present simple');
      expect(m.reviewLesson().questions, [_q1]);
      expect(m.reviewLesson().id, LessonMistakes.reviewLessonId);

      await m.record(_q1, from: 'Lesson mistakes', correct: true);
      expect(m.count, 1);
      expect(m.dueCount, 0, reason: 'back tomorrow');

      now = DateTime(2026, 12, 16, 7);
      expect(m.dueCount, 1);
      // Missing it again starts over.
      await m.record(_q1, from: 'x', correct: false);
      await m.record(_q1, from: 'x', correct: true);
      now = DateTime(2026, 12, 17, 7);
      await m.record(_q1, from: 'x', correct: true);
      expect(m.count, 0);
    });

    test('is saved, reloaded and reset', () async {
      final prefs = await _prefs();
      final m = LessonMistakes(prefs: prefs);
      await _settle();
      await m.record(_q1, from: 'Present simple', correct: false);
      await m.record(_q2, from: 'Present continuous', correct: false);

      final again = LessonMistakes(prefs: prefs);
      await _settle();
      expect(again.count, 2);
      expect(again.fromFor(_q2), 'Present continuous');
      expect(again.all.first.question.why, _q1.why);

      await again.resetAll();
      expect(again.count, 0);
      expect(prefs.containsKey(LessonMistakes.key), isFalse);
    });

    test('keeps at most ${LessonMistakes.maxKept}, dropping the oldest',
        () async {
      final prefs = await _prefs();
      final m = LessonMistakes(prefs: prefs);
      await _settle();
      for (var i = 0; i < LessonMistakes.maxKept + 3; i++) {
        await m.record(
          GrammarQuestion(
              prompt: 'Q$i ___',
              options: const ['a', 'b'],
              answer: 'a',
              why: ''),
          from: 'L',
          correct: false,
        );
      }
      expect(m.count, LessonMistakes.maxKept);
      expect(m.all.first.question.prompt, 'Q3 ___');
      expect(m.reviewLesson().questions.length, LessonMistakes.reviewSize);
    });

    test('damaged saved data starts fresh', () async {
      final prefs = await _prefs({LessonMistakes.key: 'not json'});
      final m = LessonMistakes(prefs: prefs);
      await _settle();
      expect(m.count, 0);
    });
  });

  group('daily goal and chart', () {
    test('the goal can be 20, 50 or 100 XP and is saved', () async {
      final prefs = await _prefs();
      final c = ProgressController(
          prefs: prefs, clock: () => DateTime(2026, 12, 15, 9));
      await _settle();
      expect(c.dailyGoal, ProgressController.defaultDailyGoal);

      await c.recordRound(correct: 3, total: 8); // 30 XP
      expect(c.dailyGoalMet, isFalse);
      await c.setDailyGoal(20);
      expect(c.dailyGoalMet, isTrue);
      expect(c.dailyGoalProgress, 1.0);
      expect(() => c.setDailyGoal(35), throwsArgumentError);

      final again = ProgressController(prefs: prefs);
      await _settle();
      expect(again.dailyGoal, 20);
    });

    test('an unknown saved goal falls back to 50', () async {
      final prefs = await _prefs({'daily_goal': 999});
      final c = ProgressController(prefs: prefs);
      await _settle();
      expect(c.dailyGoal, 50);
    });

    test('XP by day covers the last seven days, oldest first', () async {
      final prefs = await _prefs();
      var now = DateTime(2026, 12, 13, 9); // Sunday
      final c = ProgressController(prefs: prefs, clock: () => now);
      await _settle();
      await c.recordRound(correct: 8, total: 8); // 105 XP
      now = DateTime(2026, 12, 15, 20);
      await c.recordRound(correct: 2, total: 8); // 20 XP
      await c.recordRound(correct: 1, total: 8); // 10 XP

      final week = c.xpByDay();
      expect(week.length, 7);
      expect(week.first.$1, DateTime(2026, 12, 9));
      expect(week.last.$1, DateTime(2026, 12, 15));
      expect([for (final d in week) d.$2], [0, 0, 0, 0, 105, 0, 30]);
      expect(c.goalDaysThisWeek, 1);
      expect(jsonDecode(prefs.getString('xp_history')!),
          {'2026-12-13': 105, '2026-12-15': 30});
    });

    test('history keeps two weeks; reset clears it but keeps the goal',
        () async {
      final prefs = await _prefs({
        'daily_goal': 100,
        'xp_history': jsonEncode({'2026-11-01': 50, '2026-12-10': 40}),
      });
      final c = ProgressController(
          prefs: prefs, clock: () => DateTime(2026, 12, 15, 9));
      await _settle();
      await c.recordRound(correct: 1, total: 8);
      expect(jsonDecode(prefs.getString('xp_history')!),
          {'2026-12-10': 40, '2026-12-15': 10});

      await c.resetAll();
      expect(prefs.containsKey('xp_history'), isFalse);
      expect([for (final d in c.xpByDay()) d.$2], everyElement(0));
      expect(c.dailyGoal, 100);
    });

    test('damaged history starts a new chart', () async {
      final prefs = await _prefs({'xp_history': '[1,2'});
      final c = ProgressController(prefs: prefs);
      await _settle();
      expect(c.xpByDay().every((d) => d.$2 == 0), isTrue);
    });
  });

  group('reading speed', () {
    test('is applied to the speaker and saved', () async {
      final prefs = await _prefs();
      final speaker = FakeSpeaker();
      final voice = VoiceSettings(speaker: speaker, prefs: prefs);
      await _settle();
      expect(voice.speed, VoiceSpeed.normal);
      expect(speaker.speed, 1.0);

      await voice.setSpeed(VoiceSpeed.faster);
      expect(speaker.speed, 1.3);
      expect(prefs.getString(VoiceSettings.key), 'faster');

      final other = FakeSpeaker();
      VoiceSettings(speaker: other, prefs: prefs);
      await _settle();
      expect(other.speed, 1.3);
    });

    test('changes the engine rate for normal and slow reading', () {
      final speaker = DeviceSpeaker();
      expect(speaker.rateFor(slow: false), DeviceSpeaker.normalRate);
      speaker.speed = 0.75;
      expect(speaker.rateFor(slow: false),
          closeTo(DeviceSpeaker.normalRate * 0.75, 1e-9));
      expect(speaker.rateFor(slow: true),
          closeTo(DeviceSpeaker.slowRate * 0.75, 1e-9));
      speaker.speed = 5;
      expect(speaker.rateFor(slow: false), 1.0);
    });
  });

  test('tap to hear reads each word without its punctuation', () {
    expect(TapToHearText.spoken('"Hello,'), 'Hello');
    expect(TapToHearText.spoken("don't."), "don't");
    expect(TapToHearText.spoken('(school)!'), 'school');
    expect(TapToHearText.spoken('—'), '');
  });

  group('badges', () {
    test('are worked out from saved progress', () async {
      final prefs = await _prefs({'xp': 0});
      final progress = ProgressController(prefs: prefs);
      final srs = SrsController(prefs: prefs);
      await _settle();
      expect(AppBadge.earnedBy(progress, srs), isEmpty);

      final restored = await _prefs({'xp': 900, 'best_day_streak': 8});
      final p2 = ProgressController(prefs: restored);
      final s2 = SrsController(prefs: restored);
      await _settle();
      expect(AppBadge.earnedBy(p2, s2).map((b) => b.id),
          ['first-round', 'streak-3', 'streak-7', 'level-5']);
      final month = AppBadge.all.firstWhere((b) => b.id == 'streak-30');
      expect(month.progressFor(p2, s2), 8);
      expect(AppBadge.all.map((b) => b.id).toSet().length, AppBadge.all.length);
    });
  });

  test('backups carry the new progress and settings', () async {
    final source = await _prefs({
      'xp': 100,
      'daily_goal': 20,
      'xp_history': jsonEncode({'2026-12-15': 30}),
      'voice_speed': 'slower',
      LessonMistakes.key: jsonEncode([
        LessonMistake(
                question: _q1, from: 'Present simple', due: DateTime(2026))
            .toJson()
      ]),
    });
    final text = ProgressBackup.export(source);
    final data = (jsonDecode(text) as Map<String, dynamic>)['data'] as Map;
    expect(
        data.keys,
        containsAll(
            ['daily_goal', 'xp_history', 'voice_speed', LessonMistakes.key]));

    final target = await _prefs({'xp': 5});
    final speaker = FakeSpeaker();
    final progress = ProgressController(prefs: target);
    final mistakes = LessonMistakes(prefs: target);
    final voice = VoiceSettings(speaker: speaker, prefs: target);
    await _settle();
    expect(mistakes.count, 0);

    await ProgressBackup.restore(target, text);
    await progress.reload();
    await mistakes.reload();
    await voice.reload();
    expect(progress.dailyGoal, 20);
    expect(mistakes.fromFor(_q1), 'Present simple');
    expect(voice.speed, VoiceSpeed.slower);
    expect(speaker.speed, 0.75);
  });
}
