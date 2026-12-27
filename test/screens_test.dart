// Widget tests for the main screens on their own: home, a game round,
// today's plan and the progress backup.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sollunga/models/badge.dart';
import 'package:sollunga/app_version.dart';
import 'package:sollunga/data/word_bank.dart';
import 'package:sollunga/models/game_mode.dart';
import 'package:sollunga/models/question.dart';
import 'package:sollunga/screens/backup_screen.dart';
import 'package:sollunga/screens/game_screen.dart';
import 'package:sollunga/screens/home_screen.dart';
import 'package:sollunga/screens/today_plan_screen.dart';
import 'package:sollunga/services/listener.dart';
import 'package:sollunga/services/cloud_backup.dart';
import 'package:sollunga/services/progress_backup.dart';
import 'package:sollunga/state/cloud_sync.dart';
import 'package:sollunga/services/speaker.dart';
import 'package:sollunga/data/grammar_lessons.dart';
import 'package:sollunga/models/grammar_lesson.dart';
import 'package:sollunga/screens/grammar_screen.dart';
import 'package:sollunga/screens/tricky_words_screen.dart';
import 'package:sollunga/state/lesson_mistakes.dart';
import 'package:sollunga/state/plan_controller.dart';
import 'package:sollunga/state/progress_controller.dart';
import 'package:sollunga/state/srs_controller.dart';
import 'package:sollunga/state/voice_settings.dart';
import 'package:sollunga/theme/app_theme.dart';

import 'fake_cloud_backup.dart';
import 'fake_listener.dart';
import 'fake_reminders.dart';
import 'fake_speaker.dart';

/// What [_host] built, so a test can look at the app's state.
class _Host {
  _Host(this.speaker, this.reminders, this.progress, this.srs, this.plan,
      this.mistakes, this.voice);
  final FakeSpeaker speaker;
  final FakeReminders reminders;
  final ProgressController progress;
  final SrsController srs;
  final PlanController plan;
  final LessonMistakes mistakes;
  final VoiceSettings voice;
}

/// A saved list of lesson mistakes holding [q], due now.
String _savedMistakes(GrammarQuestion q, {String from = 'Present simple'}) =>
    jsonEncode(
        [LessonMistake(question: q, from: from, due: DateTime(2000)).toJson()]);

/// Shows [screen] with the app's providers, saved values [prefs] and fakes
/// for the speaker, microphone and reminders.
Future<_Host> _host(
  WidgetTester tester,
  Widget screen, {
  Map<String, Object> prefs = const {},
  FakeReminders? reminders,
  CloudBackup? cloud,
}) async {
  SharedPreferences.setMockInitialValues(prefs);
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final fakeReminders = reminders ?? FakeReminders();
  final speaker = FakeSpeaker();
  final host = _Host(
    speaker,
    fakeReminders,
    ProgressController(),
    SrsController(),
    PlanController(reminders: fakeReminders),
    LessonMistakes(),
    VoiceSettings(speaker: speaker),
  );
  await tester.pumpWidget(MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: host.progress),
      ChangeNotifierProvider.value(value: host.srs),
      ChangeNotifierProvider.value(value: host.plan),
      ChangeNotifierProvider.value(value: host.mistakes),
      ChangeNotifierProvider.value(value: host.voice),
      Provider<Speaker>.value(value: host.speaker),
      Provider<SpeechListener>.value(value: FakeListener()),
      if (cloud != null)
        ChangeNotifierProvider(create: (_) => CloudSync(backup: cloud)),
    ],
    child: MaterialApp(home: screen),
  ));
  await tester.pumpAndSettle();
  return host;
}

/// Switches to one of the home page's tabs: today, practice or progress.
Future<void> _openTab(WidgetTester tester, String tab) async {
  await tester.tap(find.byKey(Key('nav-$tab')));
  await tester.pumpAndSettle();
}

Question _meaning(int i) {
  final entry = WordBank.words[i];
  return Question(
    mode: GameMode.meaning,
    entry: entry,
    prompt: entry.word,
    answer: entry.meaning,
    options: [entry.meaning, 'a wrong meaning', 'another wrong meaning'],
  );
}

void main() {
  group('home', () {
    testWidgets('shows saved level, XP and day streak', (tester) async {
      final today = ProgressController.dayKey(DateTime.now());
      await _host(tester, const HomeScreen(), prefs: {
        'xp': 450,
        'day_streak': 3,
        'last_active_day': today,
      });
      expect(find.text('Level 4'), findsOneWidget);
      expect(find.text('450'), findsWidgets);
      expect(find.text('3'), findsWidgets);
    });

    testWidgets('a new learner starts at level 1 with modes locked',
        (tester) async {
      await _host(tester, const HomeScreen());
      expect(find.text('Level 1'), findsOneWidget);
      await _openTab(tester, 'practice');
      expect(find.textContaining('Unlocks at level'), findsWidgets);
    });

    testWidgets('the backup button opens the backup page', (tester) async {
      await _host(tester, const HomeScreen());
      await _openTab(tester, 'progress');
      await tester.tap(find.byKey(const Key('home-backup')));
      await tester.pumpAndSettle();
      expect(find.text('Back up progress'), findsOneWidget);
      expect(find.byKey(const Key('backup-copy')), findsOneWidget);
    });

    testWidgets('shows a friendly message while progress loads',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ProgressController()),
          ChangeNotifierProvider(create: (_) => SrsController()),
          ChangeNotifierProvider(
              create: (_) => PlanController(reminders: FakeReminders())),
          Provider<Speaker>.value(value: FakeSpeaker()),
        ],
        child: const MaterialApp(home: HomeScreen()),
      ));
      expect(find.text('Getting your lessons ready'), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.text('Getting your lessons ready'), findsNothing);
      expect(find.text('Sollunga'), findsOneWidget);
    });

    testWidgets('the tabs split today, practice and progress', (tester) async {
      await _host(tester, const HomeScreen());
      // Today: plan and review, not the games.
      expect(find.byKey(const Key('home-plan')), findsOneWidget);
      expect(find.text('Daily Review'), findsOneWidget);
      expect(find.text('Practice games'), findsNothing);

      // The button under the review opens Practice.
      await tester.ensureVisible(find.byKey(const Key('today-more')));
      await tester.tap(find.byKey(const Key('today-more')));
      await tester.pumpAndSettle();
      expect(find.text('Practice games'), findsOneWidget);
      expect(find.byKey(const Key('home-speak')), findsOneWidget);
      expect(find.byKey(const Key('home-plan')), findsNothing);

      await _openTab(tester, 'progress');
      expect(find.text('Your progress'), findsOneWidget);
      expect(find.text('Best scores'), findsOneWidget);

      // Back goes to Today rather than leaving the app.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('home-plan')), findsOneWidget);
    });

    testWidgets('the topic choice is kept when switching tabs', (tester) async {
      await _host(tester, const HomeScreen());
      await _openTab(tester, 'practice');
      await tester.tap(find.text('Everyday Talk'));
      await tester.pumpAndSettle();
      expect(find.text('Showing Everyday Talk'), findsOneWidget);
      await _openTab(tester, 'today');
      await _openTab(tester, 'practice');
      expect(find.text('Showing Everyday Talk'), findsOneWidget);
    });

    testWidgets('shows the app version on Today and under About',
        (tester) async {
      await _host(tester, const HomeScreen());
      await tester.ensureVisible(find.byKey(const Key('home-version')));
      expect(find.text('Sollunga version ${AppVersion.name}'), findsOneWidget);

      await _openTab(tester, 'progress');
      await tester.scrollUntilVisible(
          find.byKey(const Key('about-version')), 300,
          scrollable: find.byType(Scrollable).first);
      expect(
          find.text('Version ${AppVersion.name} (build ${AppVersion.build})'),
          findsOneWidget);
      await tester.tap(find.byKey(const Key('about-version')));
      await tester.pumpAndSettle();
      expect(find.text('Version ${AppVersion.name}'), findsWidgets);
    });

    testWidgets('progress tab lists stats and resets after asking',
        (tester) async {
      final host = await _host(tester, const HomeScreen(),
          prefs: {'xp': 450, 'best_day_streak': 6, 'best_meaning': 7});
      await _openTab(tester, 'progress');
      expect(find.text('6 days'), findsOneWidget);
      expect(find.text('7'), findsWidgets);

      await tester.ensureVisible(find.byKey(const Key('progress-reset')));
      await tester.tap(find.byKey(const Key('progress-reset')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(host.progress.xp, 450);

      await tester.tap(find.byKey(const Key('progress-reset')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('reset-confirm')));
      await tester.pumpAndSettle();
      expect(host.progress.xp, 0);
      expect(find.text('Progress reset.'), findsOneWidget);
    });

    testWidgets('today can be marked as done after asking', (tester) async {
      final yesterday = ProgressController.dayKey(
          DateTime.now().subtract(const Duration(days: 1)));
      final host = await _host(tester, const HomeScreen(), prefs: {
        'xp': 120,
        'day_streak': 2,
        'last_active_day': yesterday,
      });
      expect(find.byKey(const Key('today-done')), findsNothing);

      await tester.tap(find.byKey(const Key('today-mark-done')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(host.progress.playedToday, isFalse);

      await tester.tap(find.byKey(const Key('today-mark-done')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('mark-done-confirm')));
      await tester.pumpAndSettle();
      expect(host.progress.playedToday, isTrue);
      expect(host.progress.dayStreak, 3);
      expect(host.progress.xp, 120);
      expect(
          find.text('Today is done. Your streak is 3 days.'), findsOneWidget);
      expect(find.byKey(const Key('today-mark-done')), findsNothing);
      expect(find.byKey(const Key('today-done')), findsOneWidget);
    });

    testWidgets('progress tab shows the streak freeze', (tester) async {
      await _host(tester, const HomeScreen());
      await _openTab(tester, 'progress');
      expect(find.text('Streak freeze: 1 left this week'), findsOneWidget);
    });

    testWidgets('a missed day uses the streak freeze', (tester) async {
      String day(int back) => ProgressController.dayKey(
          DateTime.now().subtract(Duration(days: back)));
      final host = await _host(tester, const HomeScreen(),
          prefs: {'day_streak': 4, 'last_active_day': day(2)});
      expect(find.textContaining('A streak freeze saved your 4-day streak'),
          findsOneWidget);
      await _openTab(tester, 'progress');
      expect(host.progress.freezesLeft, 0);
      expect(find.text('Streak freeze: used this week'), findsOneWidget);
    });

    for (final dark in [false, true]) {
      testWidgets(
          'every tab fits with large text${dark ? ' in dark mode' : ''}',
          (tester) async {
        SharedPreferences.setMockInitialValues({
          'xp': 450,
          LessonMistakes.key:
              _savedMistakes(GrammarLessons.all.first.questions.first),
        });
        final speaker = FakeSpeaker();
        tester.view.physicalSize = const Size(360, 780);
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = 1.4;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await tester.pumpWidget(MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => ProgressController()),
            ChangeNotifierProvider(create: (_) => SrsController()),
            ChangeNotifierProvider(
                create: (_) => PlanController(reminders: FakeReminders())),
            ChangeNotifierProvider(create: (_) => LessonMistakes()),
            ChangeNotifierProvider(
                create: (_) => VoiceSettings(speaker: speaker)),
            Provider<Speaker>.value(value: speaker),
          ],
          child: MaterialApp(
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: dark ? ThemeMode.dark : ThemeMode.light,
            home: const HomeScreen(),
          ),
        ));
        await tester.pumpAndSettle();
        // Scroll each tab to the end; an overflow fails the test.
        for (final tab in ['today', 'practice', 'progress']) {
          await _openTab(tester, tab);
          await tester.fling(
              find.byType(Scrollable).first, const Offset(0, -6000), 3000);
          await tester.pumpAndSettle();
        }
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('game round', () {
    testWidgets('scores answers, saves review history and shows results',
        (tester) async {
      final questions = [_meaning(0), _meaning(1)];
      final host = await _host(
        tester,
        GameScreen(
          title: 'Test round',
          colors: const [Colors.indigo, Colors.teal],
          buildQuestions: () => questions,
          scoringMode: GameMode.meaning,
        ),
      );
      expect(find.text('1/2'), findsOneWidget);
      expect(find.text(questions[0].prompt), findsOneWidget);

      // Right answer first.
      await tester.tap(find.text(questions[0].answer));
      await tester.pumpAndSettle();
      expect(find.text('Next question'), findsOneWidget);
      expect(host.srs.memoryFor(questions[0].entry.id).correct, 1);

      await tester.tap(find.text('Next question'));
      await tester.pumpAndSettle();
      expect(find.text('2/2'), findsOneWidget);

      // Then a wrong one.
      await tester.tap(find.text('a wrong meaning'));
      await tester.pumpAndSettle();
      expect(host.srs.memoryFor(questions[1].entry.id).wrong, 1);
      expect(find.text('See results'), findsOneWidget);

      await tester.tap(find.text('See results'));
      await tester.pumpAndSettle();
      expect(find.text('Nice try! 💪'), findsOneWidget);
      expect(host.progress.bestScore(GameMode.meaning), 1);
      expect(host.progress.xp, greaterThan(0));
    });

    testWidgets('a typed answer is checked with the Check button',
        (tester) async {
      final entry = WordBank.words.firstWhere((w) => !w.word.contains(' '));
      final question = Question(
        mode: GameMode.scramble,
        entry: entry,
        prompt: 'Unscramble',
        answer: entry.word,
        scrambled: entry.word.split('').reversed.join(),
      );
      await _host(
        tester,
        GameScreen(
          title: 'Scramble',
          colors: const [Colors.indigo, Colors.teal],
          buildQuestions: () => [question],
        ),
      );
      expect(
        tester.widget<FilledButton>(find.ancestor(
            of: find.text('Check answer'),
            matching: find.byWidgetPredicate((w) => w is FilledButton))),
        isA<FilledButton>().having((b) => b.onPressed, 'onPressed', isNull),
      );

      await tester.enterText(find.byType(TextField), entry.word.toUpperCase());
      await tester.pump();
      await tester.tap(find.text('Check answer'));
      await tester.pumpAndSettle();
      expect(find.text('See results'), findsOneWidget);
    });
  });

  group("today's plan", () {
    testWidgets('shows the steps already done today', (tester) async {
      final today = ProgressController.dayKey(DateTime.now());
      await _host(tester, const TodayPlanScreen(), prefs: {
        'plan_day': today,
        'plan_done': ['lesson', 'reply'],
      });
      // A plan saved before the path called the last step 'reply'.
      expect(find.text('2 of 4 done'), findsOneWidget);
      for (final step in PlanController.baseSteps) {
        expect(find.byKey(Key('plan-step-${step.name}')), findsOneWidget);
      }
    });

    testWidgets("yesterday's ticks don't carry over", (tester) async {
      final yesterday = ProgressController.dayKey(
          DateTime.now().subtract(const Duration(days: 1)));
      await _host(tester, const TodayPlanScreen(), prefs: {
        'plan_day': yesterday,
        'plan_done': ['lesson', 'sound', 'words', 'reply'],
      });
      expect(find.text('0 of 4 done'), findsOneWidget);
    });

    testWidgets('explains when the phone blocks the reminder', (tester) async {
      final reminders = FakeReminders(allowed: false);
      final host =
          await _host(tester, const TodayPlanScreen(), reminders: reminders);
      await tester.ensureVisible(find.byKey(const Key('reminder-switch')));
      await tester.tap(find.byKey(const Key('reminder-switch')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Notifications are off'), findsOneWidget);
      expect(host.plan.reminderOn, isFalse);
      expect(reminders.scheduled, isEmpty);
    });
  });

  group('backup', () {
    String? clipboard;

    setUp(() {
      clipboard = null;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') {
          clipboard = (call.arguments as Map)['text'] as String?;
        } else if (call.method == 'Clipboard.getData') {
          return {'text': clipboard};
        }
        return null;
      });
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null);
    });

    testWidgets('copies the progress as backup text', (tester) async {
      await _host(tester, const BackupScreen(), prefs: {'xp': 450});
      expect(find.textContaining('450 XP, level 4'), findsOneWidget);

      await tester.tap(find.byKey(const Key('backup-copy')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Backup copied'), findsOneWidget);
      expect(clipboard, isNotNull);
      final prefs = await SharedPreferences.getInstance();
      expect(ProgressBackup.parse(clipboard!), {'xp': 450});
      expect(prefs.getInt('xp'), 450);
    });

    testWidgets('says so when the pasted text is not a backup', (tester) async {
      await _host(tester, const BackupScreen(), prefs: {'xp': 30});
      await tester.enterText(
          find.byKey(const Key('backup-text')), 'my shopping list');
      await tester.tap(find.byKey(const Key('backup-restore')));
      await tester.pumpAndSettle();
      expect(find.textContaining("isn't a Sollunga backup"), findsOneWidget);
      expect(find.byKey(const Key('backup-confirm')), findsNothing);
    });

    testWidgets('restores a pasted backup after asking', (tester) async {
      final host = await _host(tester, const BackupScreen(), prefs: {'xp': 30});
      clipboard = '{"app":"sollunga","version":1,'
          '"data":{"xp":900,"best_meaning":8}}';

      await tester.tap(find.byTooltip('Paste'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('backup-restore')));
      await tester.pumpAndSettle();
      expect(find.text('Restore this backup?'), findsOneWidget);

      await tester.tap(find.byKey(const Key('backup-confirm')));
      await tester.pumpAndSettle();
      expect(find.text('Progress restored.'), findsOneWidget);
      expect(host.progress.xp, 900);
      expect(host.progress.bestScore(GameMode.meaning), 8);
      expect(find.textContaining('900 XP'), findsOneWidget);
    });

    testWidgets('cancelling a restore changes nothing', (tester) async {
      final host = await _host(tester, const BackupScreen(), prefs: {'xp': 30});
      await tester.enterText(find.byKey(const Key('backup-text')),
          '{"app":"sollunga","version":1,"data":{"xp":900}}');
      await tester.tap(find.byKey(const Key('backup-restore')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(host.progress.xp, 30);
    });
  });

  group('Google Drive', () {
    testWidgets('is hidden when this build has no Google setup',
        (tester) async {
      await _host(tester, const BackupScreen(),
          cloud: FakeCloudBackup(isAvailable: false));
      expect(find.byKey(const Key('drive-card')), findsNothing);
      expect(find.byKey(const Key('backup-copy')), findsOneWidget);
    });

    testWidgets('signs in, saves and signs out', (tester) async {
      final cloud = FakeCloudBackup();
      await _host(tester, const BackupScreen(),
          prefs: {'xp': 120}, cloud: cloud);
      expect(find.byKey(const Key('drive-card')), findsOneWidget);

      await tester.tap(find.byKey(const Key('drive-sign-in')));
      await tester.pumpAndSettle();
      expect(find.text('Signed in as learner@example.com'), findsOneWidget);
      expect(
          find.text('Not saved to Drive from this phone yet.'), findsOneWidget);

      await tester.tap(find.byKey(const Key('drive-save')));
      await tester.pumpAndSettle();
      expect(find.text('Progress saved to Google Drive.'), findsOneWidget);
      expect(ProgressBackup.parse(cloud.saved!), {'xp': 120});
      expect(find.textContaining('Last saved'), findsOneWidget);

      await tester.tap(find.byKey(const Key('drive-sign-out')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('drive-sign-in')), findsOneWidget);
    });

    testWidgets('restores from Drive after asking', (tester) async {
      final cloud = FakeCloudBackup(
        signedInAs: 'learner@example.com',
        saved: '{"app":"sollunga","version":1,"data":{"xp":700}}',
      );
      final host = await _host(tester, const BackupScreen(),
          prefs: {'xp': 30}, cloud: cloud);
      await tester.tap(find.byKey(const Key('drive-restore')));
      await tester.pumpAndSettle();
      expect(find.text('Restore from Google Drive?'), findsOneWidget);
      await tester.tap(find.byKey(const Key('drive-restore-confirm')));
      await tester.pumpAndSettle();
      expect(find.text('Progress restored from Google Drive.'), findsOneWidget);
      expect(host.progress.xp, 700);
    });

    testWidgets('shows the problem when Google can not be reached',
        (tester) async {
      final cloud = FakeCloudBackup(failWith: 'No internet right now.');
      await _host(tester, const BackupScreen(), cloud: cloud);
      await tester.tap(find.byKey(const Key('drive-sign-in')));
      await tester.pumpAndSettle();
      expect(find.text('No internet right now.'), findsOneWidget);
      expect(find.byKey(const Key('drive-sign-in')), findsOneWidget);
    });
  });

  group('stronger features', () {
    testWidgets('the daily goal can be changed on the Progress tab',
        (tester) async {
      final host = await _host(tester, const HomeScreen(), prefs: {'xp': 40});
      await _openTab(tester, 'progress');
      expect(find.byKey(const Key('week-chart')), findsOneWidget);
      expect(host.progress.dailyGoal, 50);

      await tester.ensureVisible(find.byKey(const Key('goal-20')));
      await tester.tap(find.byKey(const Key('goal-20')));
      await tester.pumpAndSettle();
      expect(host.progress.dailyGoal, 20);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getInt('daily_goal'), 20);

      await _openTab(tester, 'today');
      expect(find.text('0 / 20 XP'), findsOneWidget);
    });

    testWidgets('reading speed is saved and read out as a sample',
        (tester) async {
      final host = await _host(tester, const HomeScreen());
      await _openTab(tester, 'progress');
      await tester.ensureVisible(find.byKey(const Key('speed-slower')));
      await tester.tap(find.byKey(const Key('speed-slower')));
      await tester.pumpAndSettle();
      expect(host.voice.speed, VoiceSpeed.slower);
      expect(host.speaker.speed, 0.75);
      expect(host.speaker.spoken.last, 'This is how fast I will read.');
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('voice_speed'), 'slower');
    });

    testWidgets('a saved reading speed is applied when the app starts',
        (tester) async {
      final host = await _host(tester, const HomeScreen(),
          prefs: {'voice_speed': 'faster'});
      expect(host.voice.speed, VoiceSpeed.faster);
      expect(host.speaker.speed, 1.3);
    });

    testWidgets('tricky words list the words missed most and practise them',
        (tester) async {
      final host = await _host(tester, const HomeScreen());
      final easy = WordBank.words[0];
      final hard = WordBank.words[1];
      await host.srs.recordResult(easy, correct: false);
      await host.srs.recordResult(hard, correct: false);
      await host.srs.recordResult(hard, correct: false);
      await tester.pumpAndSettle();

      await _openTab(tester, 'progress');
      expect(find.text('2 words to hear and practise'), findsOneWidget);
      await tester.ensureVisible(find.byKey(const Key('progress-tricky')));
      await tester.tap(find.byKey(const Key('progress-tricky')));
      await tester.pumpAndSettle();
      expect(find.byType(TrickyWordsScreen), findsOneWidget);
      // Most missed first.
      final hardY = tester.getTopLeft(find.byKey(Key('tricky-${hard.id}'))).dy;
      final easyY = tester.getTopLeft(find.byKey(Key('tricky-${easy.id}'))).dy;
      expect(hardY, lessThan(easyY));

      await tester.tap(find.byTooltip('Hear "${hard.word}"'));
      expect(host.speaker.spoken.last, hard.word);

      await tester.tap(find.byKey(const Key('tricky-practise')));
      await tester.pumpAndSettle();
      expect(find.byType(GameScreen), findsOneWidget);
      expect(find.text('1/2'), findsOneWidget);
    });

    testWidgets('tricky words says when there are none', (tester) async {
      await _host(tester, const TrickyWordsScreen());
      expect(find.byKey(const Key('tricky-empty')), findsOneWidget);
    });

    testWidgets('a missed lesson question comes back on Today', (tester) async {
      final lesson = GrammarLessons.all.first;
      final host = await _host(
          tester, GrammarLessonScreen(lesson: lesson, practiseNow: true));
      final prompt = find
          .byType(Text)
          .evaluate()
          .map((e) => (e.widget as Text).data)
          .whereType<String>()
          .firstWhere((t) => t.contains('___'));
      final q = lesson.questions.firstWhere((q) => q.prompt == prompt);
      final wrong = q.options.firstWhere((o) => o != q.answer);
      await tester.tap(find.text(wrong));
      await tester.pumpAndSettle();
      expect(host.mistakes.count, 1);
      expect(host.mistakes.fromFor(q), lesson.title);
      // The finished sentence can be heard word by word.
      expect(find.byKey(const Key('grammar-completed')), findsOneWidget);
    });

    testWidgets('lesson mistakes are reviewed from Today and clear',
        (tester) async {
      final q = GrammarLessons.all.first.questions.first;
      final host = await _host(tester, const HomeScreen(),
          prefs: {LessonMistakes.key: _savedMistakes(q)});
      expect(find.text('Review 1 lesson mistake'), findsOneWidget);

      await tester.ensureVisible(find.byKey(const Key('review-mistakes')));
      await tester.tap(find.byKey(const Key('review-mistakes')));
      await tester.pumpAndSettle();
      expect(find.text('From: Present simple'), findsOneWidget);
      await tester.tap(find.text(q.answer));
      await tester.pumpAndSettle();
      // One right answer: it comes back tomorrow, not today.
      expect(host.mistakes.count, 1);
      expect(host.mistakes.dueCount, 0);
      await tester.tap(find.text('Finish'));
      await tester.pumpAndSettle();
      expect(host.progress.grammarBest(LessonMistakes.reviewLessonId), 0);
      expect(host.progress.xp, greaterThan(0));
    });

    testWidgets('tapping a word in a lesson example reads it', (tester) async {
      final lesson = GrammarLessons.all.first;
      final host = await _host(tester, GrammarLessonScreen(lesson: lesson));
      expect(find.text('Tap any word to hear it.'), findsOneWidget);
      final first = lesson.examples.first.split(' ').first;
      final spoken = first.replaceAll(RegExp(r"[^A-Za-z0-9']"), '');
      await tester.ensureVisible(find.byKey(Key('hear-$spoken')).first);
      await tester.tap(find.byKey(Key('hear-$spoken')).first);
      expect(host.speaker.spoken.last, spoken);
    });

    testWidgets('a lesson shows where to use it', (tester) async {
      final lesson = GrammarLessons.byId('question-tags')!;
      await _host(tester, GrammarLessonScreen(lesson: lesson));
      expect(find.byKey(const Key('lesson-uses')), findsOneWidget);
      await tester.ensureVisible(find.text(lesson.uses.first));
      expect(find.text(lesson.uses.first), findsOneWidget);
    });

    testWidgets('badges show what is earned and what is left', (tester) async {
      await _host(tester, const HomeScreen(),
          prefs: {'xp': 900, 'best_day_streak': 4});
      await _openTab(tester, 'progress');
      // First round, 3-day streak and level 5 are earned.
      expect(find.text('3 of ${AppBadge.all.length}'), findsOneWidget);
      await tester.ensureVisible(find.byKey(const Key('badge-streak-7')));
      expect(find.text('Keep a 7-day streak: 4 of 7'), findsOneWidget);
    });
  });
}
