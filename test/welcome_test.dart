// The welcome for new learners: who sees it, the goal, the level check and
// what the goal changes.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sollunga/app.dart';
import 'package:sollunga/data/learning_goal.dart';
import 'package:sollunga/data/level_test.dart';
import 'package:sollunga/data/scenes.dart';
import 'package:sollunga/data/work_lessons.dart';
import 'package:sollunga/screens/welcome_screen.dart';
import 'package:sollunga/services/progress_backup.dart';
import 'package:sollunga/state/plan_controller.dart';
import 'package:sollunga/state/progress_controller.dart';

import 'fake_listener.dart';
import 'fake_reminders.dart';
import 'fake_speaker.dart';

Future<SharedPreferences> _open(WidgetTester tester,
    {Map<String, Object> prefs = const {},
    Size size = const Size(800, 2400)}) async {
  SharedPreferences.setMockInitialValues(prefs);
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await _pump(tester);
  return SharedPreferences.getInstance();
}

Future<void> _pump(WidgetTester tester) async {
  await tester.pumpWidget(SollungaApp(
      key: UniqueKey(),
      speaker: FakeSpeaker(),
      listener: FakeListener(),
      reminders: FakeReminders()));
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, String key) async {
  if (find.byKey(Key(key)).evaluate().isEmpty) {
    // Further down a list on a small screen.
    await tester.scrollUntilVisible(find.byKey(Key(key)), 200,
        scrollable: find.byType(Scrollable).first);
  }
  await tester.ensureVisible(find.byKey(Key(key)));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(Key(key)));
  await tester.pumpAndSettle();
}

final _home = find.byKey(const Key('nav-today'));
final _welcome = find.byKey(const Key('welcome-title'));

void main() {
  testWidgets('someone new picks a goal, takes the check and starts',
      (tester) async {
    final prefs = await _open(tester);
    expect(_welcome, findsOneWidget);
    expect(_home, findsNothing);

    await _tap(tester, 'goal-work');
    expect(SavedGoal.read(prefs), LearningGoal.work);
    expect(find.byKey(const Key('welcome-check')), findsOneWidget);

    await _tap(tester, 'welcome-take-check');
    final count = LevelTest.checkPerLevel * LevelTest.names.length;
    for (var i = 0; i < count; i++) {
      expect(find.textContaining('Question ${i + 1} of $count'),
          findsOneWidget);
      await _tap(tester, 'level-option-0');
      await _tap(tester, 'level-next');
    }
    await _tap(tester, 'level-done');

    final level = LevelTest.placed(prefs);
    expect(level, isNotNull);
    expect(find.text("You're ready. Start with ${LevelTest.names[level]}"),
        findsOneWidget);
    await _tap(tester, 'welcome-start');
    expect(_home, findsOneWidget);
    expect(prefs.getBool(WelcomeGate.doneKey), isTrue);

    // It is not shown again.
    await _pump(tester);
    expect(_home, findsOneWidget);
    expect(_welcome, findsNothing);
  });

  testWidgets('a beginner can skip the check', (tester) async {
    final prefs = await _open(tester);
    await _tap(tester, 'goal-basics');
    await _tap(tester, 'welcome-beginner');
    expect(LevelTest.placed(prefs), 1);
    await _tap(tester, 'welcome-start');
    expect(_home, findsOneWidget);
  });

  testWidgets('leaving the check halfway comes back to the welcome',
      (tester) async {
    final prefs = await _open(tester);
    await _tap(tester, 'goal-daily');
    await _tap(tester, 'welcome-take-check');
    await _tap(tester, 'level-option-0');
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('welcome-check')), findsOneWidget);
    expect(LevelTest.placed(prefs), isNull);

    // Closing and opening the app carries on from the same place, even
    // though a goal is saved now.
    await _pump(tester);
    expect(find.byKey(const Key('welcome-check')), findsOneWidget);
    await _tap(tester, 'welcome-back');
    expect(_welcome, findsOneWidget);
  });

  testWidgets('people who already use the app go straight to their progress',
      (tester) async {
    // What 1.20.0 leaves on a phone after one round, and after only being
    // opened.
    for (final old in <Map<String, Object>>[
      {'xp': 320, 'day_streak': 4, 'best_meaning': 7, 'plan_day': '2026-12-31'},
      {'plan_day': '2026-12-31', 'plan_lesson': 'present-simple'},
    ]) {
      final prefs = await _open(tester, prefs: old);
      expect(_welcome, findsNothing);
      expect(_home, findsOneWidget);
      expect(prefs.getBool(WelcomeGate.doneKey), isTrue);
      expect(prefs.getInt('xp'), old['xp']);
      expect(prefs.getInt('day_streak'), old['day_streak']);
    }
  });

  testWidgets('a backup from another phone can be restored first',
      (tester) async {
    SharedPreferences.setMockInitialValues({'xp': 450, 'day_streak': 3});
    final text =
        ProgressBackup.export(await SharedPreferences.getInstance());
    final prefs = await _open(tester);
    await _tap(tester, 'welcome-restore');
    // Going back without restoring stays on the welcome.
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(_welcome, findsOneWidget);

    await ProgressBackup.restore(prefs, text);
    await _tap(tester, 'welcome-restore');
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(_home, findsOneWidget);
  });

  testWidgets('the goal can be changed on the level page', (tester) async {
    final prefs = await _open(tester,
        prefs: {'welcome_done': true, 'learning_goal': 'daily'});
    await _tap(tester, 'nav-practice');
    await _tap(tester, 'home-level');
    expect(find.text('Talk in daily life'), findsOneWidget);
    await _tap(tester, 'level-goal');
    await _tap(tester, 'goal-interview');
    expect(SavedGoal.read(prefs), LearningGoal.interview);
    expect(find.text('Get a job'), findsOneWidget);
  });

  testWidgets('fits a small phone with large text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await _open(tester, size: const Size(360, 640));
    await _tap(tester, 'goal-interview');
    await _tap(tester, 'welcome-beginner');
    expect(find.byKey(const Key('welcome-ready')), findsOneWidget);
    // A beginner is pointed to a conversation they can manage.
    await tester.scrollUntilVisible(
        find.textContaining('Meeting a new neighbour'), 100,
        scrollable: find.byType(Scrollable).first);
    expect(tester.takeException(), isNull);
  });

  test('the goal is part of a backup, the welcome itself is not', () {
    expect(ProgressBackup.isProgressKey(SavedGoal.key), isTrue);
    expect(ProgressBackup.isProgressKey(WelcomeGate.doneKey), isFalse);
  });

  group('the daily path follows the goal', () {
    Future<DailyPlan> planOn(DateTime day, Map<String, Object> values) async {
      SharedPreferences.setMockInitialValues(values);
      final prefs = await SharedPreferences.getInstance();
      final progress = ProgressController(prefs: prefs, clock: () => day);
      final plan = PlanController(prefs: prefs, clock: () => day);
      await Future<void>.delayed(Duration.zero);
      return plan.planFor(progress);
    }

    test('work lessons join for work and job goals only', () async {
      final day = DateTime(2027, 1, 4);
      final work = {for (final l in WorkLessons.all) l.id};
      expect(work,
          contains((await planOn(day, {'learning_goal': 'work'})).lesson.id));
      expect(
          work,
          contains(
              (await planOn(day, {'learning_goal': 'interview'})).lesson.id));
      // Without a goal the path is what it was before.
      final same = PlanController.lessonOrder.first.id;
      expect((await planOn(day, {})).lesson.id, same);
      expect((await planOn(day, {'learning_goal': 'daily'})).lesson.id, same);
    });

    test('the conversation suits the goal and the level', () async {
      var day = DateTime(2027, 1, 1);
      int number(DateTime d) => DateTime.utc(d.year, d.month, d.day)
          .difference(DateTime.utc(2024))
          .inDays;
      while (PlanController.practiceForDay(number(day)) !=
          PracticeKind.conversation) {
        day = DateTime(day.year, day.month, day.day + 1);
      }
      final job = await planOn(day, {
        'learning_goal': 'interview',
        'level_placed': 3,
        'grammar_best_scene-new-neighbour': 5,
      });
      expect(job.practice, PracticeKind.conversation);
      expect(job.scene!.id, 'scene-interview');
      final none = await planOn(day, {});
      expect(none.scene!.id, Scenes.all.first.id);
      expect(none.scene!.level, 1);
    });
  });
}
