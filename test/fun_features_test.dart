// The story, speed round, word of the day, weekly challenge and badges.
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sollunga/data/story.dart';
import 'package:sollunga/data/tamil.dart';
import 'package:sollunga/data/weekly_challenge.dart';
import 'package:sollunga/data/word_of_day.dart';
import 'package:sollunga/models/badge.dart';
import 'package:sollunga/screens/speed_round_screen.dart';
import 'package:sollunga/screens/story_screen.dart';
import 'package:sollunga/services/speaker.dart';
import 'package:sollunga/state/progress_controller.dart';
import 'package:sollunga/state/srs_controller.dart';

import 'fake_speaker.dart';

Future<ProgressController> _progress(DateTime Function() clock,
    [Map<String, Object> prefs = const {}]) async {
  SharedPreferences.setMockInitialValues(prefs);
  final p = ProgressController(
      prefs: await SharedPreferences.getInstance(), clock: clock);
  await p.reload();
  return p;
}

void main() {
  group('story', () {
    test('ten chapters, each with new words in Tamil', () {
      expect(Story.all.length, 10);
      for (final c in Story.all) {
        expect(c.words.length, greaterThanOrEqualTo(4), reason: c.id);
        expect(c.tamil, isNotEmpty);
        expect(c.dialogue.questions.length, 3);
        for (final q in c.dialogue.questions) {
          expect(q.options, contains(q.answer));
        }
      }
    });

    test('the next chapter opens the day after the last one is finished',
        () async {
      var now = DateTime(2026, 12, 28, 10);
      final p = await _progress(() => now);
      expect(Story.stateOf(0, p), ChapterState.open);
      expect(Story.stateOf(1, p), ChapterState.locked);
      await p.finishStoryChapter(Story.all[0].id);
      expect(Story.stateOf(0, p), ChapterState.done);
      expect(Story.stateOf(1, p), ChapterState.tomorrow);
      now = DateTime(2026, 12, 29, 8);
      expect(Story.stateOf(1, p), ChapterState.open);
      expect(Story.nextIndex(p), 1);
      expect(p.storyChaptersDone, 1);
    });

    testWidgets('the story page lists the chapters', (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ProgressController()),
          Provider<Speaker>.value(value: FakeSpeaker()),
        ],
        child: const MaterialApp(home: StoryScreen()),
      ));
      await tester.pumpAndSettle();
      expect(find.text('0 of 10 chapters done'), findsOneWidget);
      await tester.tap(find.byKey(const Key('story-item-story-1')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('story-listen')), findsOneWidget);
      expect(find.byKey(const Key('story-word-join')), findsOneWidget);
    });
  });

  group('speed round', () {
    test('questions have four different meanings, one right', () {
      final r = Random(3);
      for (var i = 0; i < 50; i++) {
        final q = SpeedRoundScreen.question(r);
        expect(q.options.length, 4);
        expect(q.options.toSet().length, 4);
        expect(q.options, contains(q.answer));
      }
    });

    testWidgets('a round counts right answers and keeps the best',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      final progress = ProgressController();
      await tester.pumpWidget(MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: progress),
          Provider<Speaker>.value(value: FakeSpeaker()),
        ],
        child: MaterialApp(
          home: SpeedRoundScreen(
              length: const Duration(seconds: 5), random: Random(1)),
        ),
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('speed-start')));
      await tester.pump();
      for (var i = 0; i < 2; i++) {
        final word =
            tester.widget<Text>(find.byKey(const Key('speed-word'))).data!;
        final state = tester.state(find.byType(SpeedRoundScreen));
        expect(state, isNotNull);
        // Find the right option by its meaning.
        final options = tester
            .widgetList<OutlinedButton>(find.byType(OutlinedButton))
            .toList();
        expect(options.length, 4);
        final entry = SpeedRoundScreen.answerFor(word);
        await tester.tap(find.text(entry));
        await tester.pump(const Duration(milliseconds: 300));
      }
      await tester.pump(const Duration(seconds: 6));
      await tester.pumpAndSettle();
      expect(find.text('2 right'), findsOneWidget);
      expect(progress.speedBest, 2);
    });
  });

  group('word of the day', () {
    test('is the same all day, changes each day, and has Tamil', () {
      final a = WordOfDay.forDay(DateTime(2026, 12, 28, 7))!;
      final b = WordOfDay.forDay(DateTime(2026, 12, 28, 22))!;
      final c = WordOfDay.forDay(DateTime(2026, 12, 29, 7))!;
      expect(a.word, b.word);
      expect(a.word, isNot(c.word));
      expect(Tamil.word(a.word), isNotNull);
      expect(WordOfDay.example(a), isNot(contains('___')));
      expect(WordOfDay.reminderBody(DateTime(2026, 12, 28)), contains(a.word));
    });
  });

  group('weekly challenge and recap', () {
    test('the challenge changes each week', () {
      final ids = {
        for (var w = 0; w < 4; w++)
          WeeklyChallenge.forWeek(DateTime(2026, 12, 28 + 7 * w)).id,
      };
      expect(ids.length, 4);
    });

    test('earning XP meets an XP challenge and counts it once', () async {
      // Find a week whose challenge is the XP one.
      var day = DateTime(2026, 12, 28, 12);
      while (WeeklyChallenge.forWeek(day).id != 'xp-300') {
        day = day.add(const Duration(days: 7));
      }
      final p = await _progress(() => day);
      for (var i = 0; i < 4; i++) {
        await p.recordRound(correct: 8, total: 8); // 105 XP each
      }
      expect(WeeklyChallenge.progressNow(p), 300);
      expect(p.weeklyChallengesDone, 1);
      await p.recordRound(correct: 8, total: 8);
      expect(p.weeklyChallengesDone, 1);
    });

    test('the recap sums up last week', () async {
      final now = DateTime(2026, 12, 30, 9); // a Wednesday
      final p = await _progress(() => now, {
        'xp_history': '{"2026-12-21": 40, "2026-12-23": 120, "2026-12-27": 10}',
      });
      final r = WeekRecap.lastWeek(p);
      expect(r.xp, 170);
      expect(r.activeDays, 3);
      expect(r.bestDayName, 'Wednesday');
      expect(r.bestDayXp, 120);
    });
  });

  group('badges', () {
    test('there are more badges, with unique ids', () {
      final ids = AppBadge.all.map((b) => b.id).toList();
      expect(ids.length, greaterThanOrEqualTo(20));
      expect(ids.toSet().length, ids.length);
      expect(ids, containsAll(['story-1', 'speed-15', 'verb-master']));
    });

    test('finishing a chapter earns the story badge', () async {
      final p = await _progress(() => DateTime(2026, 12, 28));
      final srs = SrsController();
      final badge = AppBadge.all.firstWhere((b) => b.id == 'story-1');
      expect(badge.earned(p, srs), isFalse);
      await p.finishStoryChapter('story-1');
      expect(badge.earned(p, srs), isTrue);
    });
  });
}
