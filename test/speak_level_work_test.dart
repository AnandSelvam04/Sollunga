// Speak your part in conversations, the level check and level tests,
// English at work, and the phrasal verb lessons.
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sollunga/data/dialogues.dart';
import 'package:sollunga/data/level_test.dart';
import 'package:sollunga/data/tamil.dart';
import 'package:sollunga/data/verb_lessons.dart';
import 'package:sollunga/data/work_lessons.dart';
import 'package:sollunga/screens/level_screen.dart';
import 'package:sollunga/screens/role_play_screen.dart';
import 'package:sollunga/screens/work_screen.dart';
import 'package:sollunga/services/listener.dart';
import 'package:sollunga/services/speaker.dart';
import 'package:sollunga/state/lesson_mistakes.dart';
import 'package:sollunga/state/progress_controller.dart';

import 'fake_listener.dart';
import 'fake_speaker.dart';

Future<ProgressController> _show(WidgetTester tester, Widget screen,
    {SpeechListener? listener, Speaker? speaker}) async {
  SharedPreferences.setMockInitialValues({});
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final progress = ProgressController();
  await tester.pumpWidget(MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: progress),
      Provider<Speaker>.value(value: speaker ?? FakeSpeaker()),
      Provider<SpeechListener>.value(value: listener ?? FakeListener()),
    ],
    child: MaterialApp(home: screen),
  ));
  await tester.pumpAndSettle();
  return progress;
}

Future<void> _tap(WidgetTester tester, Key key) async {
  await tester.ensureVisible(find.byKey(key));
  await tester.tap(find.byKey(key));
  await tester.pumpAndSettle();
}

void main() {
  group('speak your part', () {
    testWidgets('the phone says the other lines and checks yours',
        (tester) async {
      final d = Dialogues.all.firstWhere((x) => x.id == 'video-call');
      final speaker = FakeSpeaker();
      final listener = FakeListener();
      await _show(tester, RolePlayScreen(dialogue: d),
          listener: listener, speaker: speaker);
      expect(find.byKey(const Key('roleplay-as-0')), findsOneWidget);
      // Play the second person, so the phone starts.
      await _tap(tester, const Key('roleplay-as-1'));
      expect(speaker.spoken.last, d.lines.first.text);
      for (var i = 0; i < d.lines.length; i++) {
        final line = d.lines[i];
        if (line.speaker == d.speakers[1]) {
          listener.reply = () => line.text;
          await _tap(tester, const Key('roleplay-mic'));
          expect(find.textContaining('Well said'), findsOneWidget);
        } else if (i > 0) {
          expect(speaker.spoken.last, line.text);
        }
        await _tap(tester, const Key('roleplay-next'));
      }
      expect(find.text('Perfect! 🎉'), findsOneWidget);
    });

    testWidgets('a wrong line shows the missed words and can be tried again',
        (tester) async {
      final d = Dialogues.all.firstWhere((x) => x.id == 'video-call');
      final listener = FakeListener()..reply = () => 'hello';
      await _show(tester, RolePlayScreen(dialogue: d, role: d.speakers.first),
          listener: listener);
      await _tap(tester, const Key('roleplay-mic'));
      expect(find.byKey(const Key('roleplay-matched')), findsOneWidget);
      expect(find.textContaining('Try again?'), findsOneWidget);
      await _tap(tester, const Key('roleplay-again'));
      expect(find.byKey(const Key('roleplay-mic')), findsOneWidget);
    });

    testWidgets('without a microphone it explains why', (tester) async {
      await _show(tester, RolePlayScreen(dialogue: Dialogues.all.first),
          listener: FakeListener(available: false));
      expect(find.byKey(const Key('roleplay-no-mic')), findsOneWidget);
    });
  });

  group('level test', () {
    test('every level has enough questions from different lessons', () {
      for (final level in LevelTest.names.keys) {
        expect(LevelTest.lessonsAt(level).length,
            greaterThanOrEqualTo(LevelTest.testSize ~/ 2),
            reason: '$level');
        final test = LevelTest.levelTest(level, Random(level));
        expect(test.length, LevelTest.testSize);
        expect(test.every((q) => q.level == level), isTrue);
        expect(test.map((q) => q.question).toSet().length, test.length);
      }
      final check = LevelTest.check(Random(1));
      expect(check.length, LevelTest.checkPerLevel * LevelTest.names.length);
      expect(check.map((q) => q.level).toList(),
          List.of(check.map((q) => q.level))..sort());
    });

    test('the check places you after the levels you know', () {
      expect(LevelTest.placement({}), 1);
      expect(LevelTest.placement({1: 3, 2: 6, 3: 6}), 1);
      expect(LevelTest.placement({1: 5, 2: 2}), 2);
      expect(LevelTest.placement({1: 6, 2: 4, 3: 1}), 3);
      expect(LevelTest.placement({1: 6, 2: 6, 3: 6}), 3);
      expect(LevelTest.passed(LevelTest.testPassMark), isTrue);
      expect(LevelTest.passed(LevelTest.testPassMark - 1), isFalse);
    });

    testWidgets('answering everything right passes a level test',
        (tester) async {
      final questions = LevelTest.levelTest(1, Random(4));
      await _show(tester, LevelTestScreen.level(1, questions: questions));
      for (final q in questions) {
        final i = q.question.options.indexOf(q.question.answer);
        await _tap(tester, Key('level-option-$i'));
        await _tap(tester, const Key('level-next'));
      }
      expect(find.text('You passed Beginner!'), findsOneWidget);
      final prefs = await SharedPreferences.getInstance();
      expect(LevelTest.hasPassed(prefs, 1), isTrue);
      expect(LevelTest.highestPassed(prefs), 1);
    });

    testWidgets('the level check suggests where to start', (tester) async {
      final questions = LevelTest.check(Random(5));
      await _show(tester, LevelTestScreen.check(questions: questions));
      for (final q in questions) {
        // Right on beginner questions only.
        final o = q.question.options;
        final i = q.level == 1
            ? o.indexOf(q.question.answer)
            : o.indexWhere((x) => x != q.question.answer);
        await _tap(tester, Key('level-option-$i'));
        await _tap(tester, const Key('level-next'));
      }
      expect(find.text('Start with Intermediate'), findsOneWidget);
      final prefs = await SharedPreferences.getInstance();
      expect(LevelTest.placed(prefs), 2);
    });

    testWidgets('missed level test questions come back in Daily Review',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final mistakes = LessonMistakes();
      final questions = LevelTest.levelTest(2, Random(6)).take(2).toList();
      await tester.pumpWidget(MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ProgressController()),
          ChangeNotifierProvider<LessonMistakes?>.value(value: mistakes),
          Provider<Speaker>.value(value: FakeSpeaker()),
        ],
        child:
            MaterialApp(home: LevelTestScreen.level(2, questions: questions)),
      ));
      await tester.pumpAndSettle();
      final q = questions.first.question;
      final wrong = q.options.indexWhere((o) => o != q.answer);
      await _tap(tester, Key('level-option-$wrong'));
      expect(mistakes.dueCount, 1);
    });

    testWidgets('the level page lists the check and three tests',
        (tester) async {
      await _show(tester, const LevelScreen());
      expect(find.byKey(const Key('level-check')), findsOneWidget);
      for (final level in LevelTest.names.keys) {
        expect(find.byKey(Key('level-test-$level')), findsOneWidget);
      }
    });
  });

  group('English at work and phrasal verbs', () {
    test('the lessons are well formed, with Tamil help', () {
      final lessons = [...WorkLessons.all, ...VerbLessons.phrasal];
      expect(WorkLessons.all.length, greaterThanOrEqualTo(14));
      expect(VerbLessons.phrasal.length, 2);
      for (final l in lessons) {
        expect(l.rules.length, greaterThanOrEqualTo(3), reason: l.id);
        expect(l.uses.length, greaterThanOrEqualTo(3), reason: l.id);
        expect(l.questions.length, 6, reason: l.id);
        expect(Tamil.lesson(l.id), isNotNull, reason: l.id);
      }
      final titles = WorkLessons.all.map((l) => l.title).join(' ');
      for (final word in ['phone', 'voice message', 'Video', 'meetings']) {
        expect(titles, contains(word));
      }
      final ids = Dialogues.all.map((d) => d.id).toSet();
      expect(ids, containsAll(['video-call', 'voice-message']));
    });

    testWidgets('the work page shows every lesson', (tester) async {
      await _show(tester, const WorkScreen());
      final shown = [
        for (final s in WorkScreen.sections()) ...s.lessons.map((l) => l.id),
      ];
      expect(shown.toSet(), WorkLessons.all.map((l) => l.id).toSet());
      expect(find.text('English at work'), findsOneWidget);
    });
  });
}
