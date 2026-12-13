// Widget tests for the main screens on their own: home, a game round,
// today's plan and the progress backup.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sollunga/app_version.dart';
import 'package:sollunga/data/word_bank.dart';
import 'package:sollunga/models/game_mode.dart';
import 'package:sollunga/models/question.dart';
import 'package:sollunga/screens/backup_screen.dart';
import 'package:sollunga/screens/game_screen.dart';
import 'package:sollunga/screens/home_screen.dart';
import 'package:sollunga/screens/today_plan_screen.dart';
import 'package:sollunga/services/listener.dart';
import 'package:sollunga/services/progress_backup.dart';
import 'package:sollunga/services/speaker.dart';
import 'package:sollunga/state/plan_controller.dart';
import 'package:sollunga/state/progress_controller.dart';
import 'package:sollunga/state/srs_controller.dart';
import 'package:sollunga/theme/app_theme.dart';

import 'fake_listener.dart';
import 'fake_reminders.dart';
import 'fake_speaker.dart';

/// What [_host] built, so a test can look at the app's state.
class _Host {
  _Host(this.speaker, this.reminders, this.progress, this.srs, this.plan);
  final FakeSpeaker speaker;
  final FakeReminders reminders;
  final ProgressController progress;
  final SrsController srs;
  final PlanController plan;
}

/// Shows [screen] with the app's providers, saved values [prefs] and fakes
/// for the speaker, microphone and reminders.
Future<_Host> _host(
  WidgetTester tester,
  Widget screen, {
  Map<String, Object> prefs = const {},
  FakeReminders? reminders,
}) async {
  SharedPreferences.setMockInitialValues(prefs);
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final fakeReminders = reminders ?? FakeReminders();
  final host = _Host(
    FakeSpeaker(),
    fakeReminders,
    ProgressController(),
    SrsController(),
    PlanController(reminders: fakeReminders),
  );
  await tester.pumpWidget(MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: host.progress),
      ChangeNotifierProvider.value(value: host.srs),
      ChangeNotifierProvider.value(value: host.plan),
      Provider<Speaker>.value(value: host.speaker),
      Provider<SpeechListener>.value(value: FakeListener()),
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
      await tester.ensureVisible(find.byKey(const Key('about-version')));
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
        SharedPreferences.setMockInitialValues({'xp': 450});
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
            Provider<Speaker>.value(value: FakeSpeaker()),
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
      expect(find.text('2 of 4 done'), findsOneWidget);
      for (final step in PlanStep.values) {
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
}
