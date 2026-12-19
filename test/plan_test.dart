import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sollunga/data/sound_lessons.dart';
import 'package:sollunga/services/progress_backup.dart';
import 'package:sollunga/services/reminders.dart';
import 'package:sollunga/state/plan_controller.dart';
import 'package:sollunga/state/progress_controller.dart';

import 'fake_reminders.dart';

Future<(PlanController, ProgressController, SharedPreferences)> _make(
  DateTime Function() clock, {
  Map<String, Object> prefs = const {},
  FakeReminders? reminders,
}) async {
  SharedPreferences.setMockInitialValues(prefs);
  final p = await SharedPreferences.getInstance();
  final progress = ProgressController(prefs: p, clock: clock);
  final plan = PlanController(
      prefs: p, clock: clock, reminders: reminders ?? FakeReminders());
  await Future<void>.delayed(Duration.zero);
  return (plan, progress, p);
}

void main() {
  group('Today\'s plan', () {
    test('lesson order takes turns and has every lesson once', () {
      final order = PlanController.lessonOrder;
      expect(order.map((l) => l.id).toSet().length, order.length);
      expect(order.length, greaterThan(40));
      // The first four come from four different lesson books.
      expect(order.take(4).map((l) => l.id.split('-').first).toSet().length,
          greaterThanOrEqualTo(3));
    });

    test('picks the first lesson and sound not passed yet', () async {
      final first = PlanController.lessonOrder.first;
      final sound = SoundLessons.all.first;
      final (plan, progress, _) =
          await _make(() => DateTime(2026, 12, 12), prefs: {
        'grammar_best_${first.id}': first.questions.length,
        'grammar_best_${sound.id}': sound.listenCount,
      });
      final today = plan.planFor(progress);
      expect(today.lesson.id, PlanController.lessonOrder[1].id);
      expect(today.sound.id, isNot(sound.id));
      expect(today.sound.hasListening, isTrue);
    });

    test('keeps the same picks all day and saves done steps', () async {
      var now = DateTime(2026, 12, 12, 9);
      final (plan, progress, prefs) = await _make(() => now);
      final morning = plan.planFor(progress);
      await plan.complete(PlanStep.sound, progress);
      expect(plan.doneCount, 1);
      expect(plan.isDone(PlanStep.sound), isTrue);

      // Passing the lesson later in the day doesn't swap it out.
      await progress.recordGrammar(morning.lesson.id,
          correct: morning.lesson.questions.length,
          total: morning.lesson.questions.length);
      now = DateTime(2026, 12, 12, 21);
      expect(plan.planFor(progress).lesson.id, morning.lesson.id);

      // A fresh start reads the same plan back.
      final again = PlanController(prefs: prefs, clock: () => now);
      await Future<void>.delayed(Duration.zero);
      expect(again.doneCount, 1);
      expect(again.planFor(progress).lesson.id, morning.lesson.id);
    });

    test('a new day starts a new plan', () async {
      var now = DateTime(2026, 12, 12, 9);
      final (plan, progress, _) = await _make(() => now);
      final first = plan.planFor(progress);
      for (final s in PlanStep.values) {
        await plan.complete(s, progress);
      }
      expect(plan.allDone, isTrue);
      await progress.recordGrammar(first.lesson.id,
          correct: first.lesson.questions.length,
          total: first.lesson.questions.length);

      now = DateTime(2026, 12, 13, 8);
      expect(plan.doneCount, 0);
      expect(plan.planFor(progress).lesson.id, isNot(first.lesson.id));
    });
  });

  group('Guided daily path', () {
    test('a fresh start has four steps in order', () async {
      final (plan, progress, _) = await _make(() => DateTime(2026, 12, 12));
      final today = plan.planFor(progress);
      expect(today.steps, PlanController.baseSteps);
      expect(plan.nextStep, PlanStep.words);
      expect(plan.stepCount, 4);
    });

    test('adds tricky words and lesson mistakes after the word review',
        () async {
      final (plan, progress, _) = await _make(() => DateTime(2026, 12, 12));
      final today = plan.planFor(progress, trickyCount: 5, mistakesDue: 2);
      expect(today.steps, [
        PlanStep.words,
        PlanStep.tricky,
        PlanStep.mistakes,
        PlanStep.lesson,
        PlanStep.sound,
        PlanStep.practice,
      ]);
      expect(plan.stepCount, 6);
    });

    test('a couple of tricky words are not a step of their own', () async {
      final (plan, progress, _) = await _make(() => DateTime(2026, 12, 12));
      final today =
          plan.planFor(progress, trickyCount: PlanController.trickyStepAt - 1);
      expect(today.steps, isNot(contains(PlanStep.tricky)));
    });

    test('next step follows the order and skips what is done', () async {
      final (plan, progress, _) = await _make(() => DateTime(2026, 12, 12));
      plan.planFor(progress, mistakesDue: 1);
      expect(plan.nextStep, PlanStep.words);
      await plan.complete(PlanStep.words, progress);
      expect(plan.nextStep, PlanStep.mistakes);
      await plan.complete(PlanStep.lesson, progress);
      expect(plan.nextStep, PlanStep.mistakes);
      for (final s in plan.steps) {
        await plan.complete(s, progress);
      }
      expect(plan.nextStep, isNull);
      expect(plan.allDone, isTrue);
    });

    test('the steps stay the same all day, also after a restart', () async {
      var now = DateTime(2026, 12, 12, 9);
      final (plan, progress, prefs) = await _make(() => now);
      final morning = plan.planFor(progress, trickyCount: 4);
      now = DateTime(2026, 12, 12, 20);
      // Fewer tricky words by evening doesn't change today's path.
      expect(plan.planFor(progress).steps, morning.steps);
      // Let the saves finish before reading them back.
      await Future<void>.delayed(const Duration(milliseconds: 10));

      final again = PlanController(prefs: prefs, clock: () => now);
      await Future<void>.delayed(Duration.zero);
      final read = again.planFor(progress);
      expect(read.steps, morning.steps);
      expect(read.practice, morning.practice);
      expect(read.dialogue?.id, morning.dialogue?.id);
      expect(read.pattern?.id, morning.pattern?.id);
    });

    test('the last step takes turns from day to day', () async {
      final kinds = <PracticeKind>{};
      for (var day = 0; day < PracticeKind.values.length; day++) {
        kinds.add(PlanController.practiceForDay(day));
      }
      expect(kinds, PracticeKind.values.toSet());

      for (var d = 12; d < 12 + PracticeKind.values.length; d++) {
        final (plan, progress, _) = await _make(() => DateTime(2026, 12, d));
        final today = plan.planFor(progress);
        if (today.practice == PracticeKind.listen ||
            today.practice == PracticeKind.rolePlay) {
          expect(today.dialogue, isNotNull);
        }
        if (today.practice == PracticeKind.pattern) {
          expect(today.pattern, isNotNull);
        }
      }
    });

    test('the lesson starts at the level from the level check', () async {
      final (plan, progress, _) =
          await _make(() => DateTime(2026, 12, 12), prefs: {'level_placed': 2});
      expect(plan.startLevel, 2);
      expect(plan.planFor(progress).lesson.level, greaterThanOrEqualTo(2));
    });

    test('passing a level test moves the plan to the next level', () async {
      final (plan, progress, _) = await _make(() => DateTime(2026, 12, 12),
          prefs: {
            'level_placed': 1,
            'level_passed_1': true,
            'level_passed_2': true
          });
      expect(plan.startLevel, 3);
      expect(plan.planFor(progress).lesson.level, 3);
    });

    test('without a level test the plan starts at the beginning', () async {
      final (plan, progress, _) = await _make(() => DateTime(2026, 12, 12));
      expect(plan.startLevel, 1);
      expect(plan.planFor(progress).lesson.id,
          PlanController.lessonOrder.first.id);
    });

    test('speak your part picks a conversation at your level', () async {
      // Find a day whose last step is speaking a part.
      var d = 1;
      while (PlanController.practiceForDay(DateTime.utc(2026, 12, d)
              .difference(DateTime.utc(2024))
              .inDays) !=
          PracticeKind.rolePlay) {
        d++;
      }
      final (plan, progress, _) = await _make(() => DateTime(2026, 12, d));
      final today = plan.planFor(progress);
      expect(today.practice, PracticeKind.rolePlay);
      expect(today.dialogue, isNotNull);
      expect(today.dialogue!.level, 1);
    });

    test("an old saved 'reply' counts as the last step", () async {
      final (plan, progress, _) =
          await _make(() => DateTime(2026, 12, 12), prefs: {
        'plan_day': ProgressController.dayKey(DateTime(2026, 12, 12)),
        'plan_done': ['reply'],
      });
      expect(plan.isDone(PlanStep.practice), isTrue);
      expect(plan.planFor(progress).steps, PlanController.baseSteps);
      expect(plan.doneCount, 1);
    });

    test('a backup carries the path', () {
      for (final key in ['plan_steps', 'plan_practice', 'plan_practice_item']) {
        expect(ProgressBackup.isProgressKey(key), isTrue, reason: key);
      }
    });
  });

  group('Daily reminder', () {
    test('turning it on schedules it and saves the time', () async {
      final reminders = FakeReminders();
      final (plan, _, prefs) =
          await _make(() => DateTime(2026, 12, 12), reminders: reminders);
      expect(plan.reminderOn, isFalse);
      expect(await plan.setReminder(true, hour: 7, minute: 30), isTrue);
      expect(plan.reminderOn, isTrue);
      expect(reminders.scheduled.last, (7, 30));
      expect(prefs.getBool('reminder_on'), isTrue);
      expect(prefs.getInt('reminder_hour'), 7);

      await plan.setReminder(false);
      expect(plan.reminderOn, isFalse);
      expect(reminders.cancels, 1);
    });

    test('stays off when the phone does not allow notifications', () async {
      final reminders = FakeReminders(allowed: false);
      final (plan, _, _) =
          await _make(() => DateTime(2026, 12, 12), reminders: reminders);
      expect(await plan.setReminder(true), isFalse);
      expect(plan.reminderOn, isFalse);
    });

    test('is set again when the app opens', () async {
      final reminders = FakeReminders();
      await _make(() => DateTime(2026, 12, 12), reminders: reminders, prefs: {
        'reminder_on': true,
        'reminder_hour': 6,
        'reminder_minute': 5
      });
      expect(reminders.scheduled, [(6, 5)]);
    });

    test('next ring is later today or tomorrow', () {
      final now = DateTime(2026, 12, 12, 18, 0);
      expect(DeviceReminders.nextFire(now, 19, 0).toLocal(),
          DateTime(2026, 12, 12, 19, 0));
      expect(DeviceReminders.nextFire(now, 7, 0).toLocal(),
          DateTime(2026, 12, 13, 7, 0));
      expect(DeviceReminders.nextFire(now, 18, 0).toLocal(),
          DateTime(2026, 12, 13, 18, 0));
    });
  });
}
