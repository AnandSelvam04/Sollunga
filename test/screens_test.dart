// Widget tests for the main screens on their own: home, a game round,
// today's plan and the progress backup.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
      expect(find.textContaining('Unlocks at level'), findsWidgets);
    });

    testWidgets('the backup button opens the backup page', (tester) async {
      await _host(tester, const HomeScreen());
      await tester.tap(find.byKey(const Key('home-backup')));
      await tester.pumpAndSettle();
      expect(find.text('Back up progress'), findsOneWidget);
      expect(find.byKey(const Key('backup-copy')), findsOneWidget);
    });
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
