import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sollunga/data/sound_lessons.dart';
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
