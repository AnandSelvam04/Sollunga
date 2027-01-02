// "Practise with Claude": the message it copies, where the button is, and
// what happens when the Claude app is or isn't on the phone.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sollunga/app.dart';
import 'package:sollunga/data/claude_message.dart';
import 'package:sollunga/data/fluency_lessons.dart';
import 'package:sollunga/data/grammar_lessons.dart';
import 'package:sollunga/data/learning_goal.dart';
import 'package:sollunga/data/level_test.dart';
import 'package:sollunga/data/linking_lessons.dart';
import 'package:sollunga/data/mistake_lessons.dart';
import 'package:sollunga/data/number_lessons.dart';
import 'package:sollunga/data/reading_lessons.dart';
import 'package:sollunga/data/scenes.dart';
import 'package:sollunga/data/sentence_lessons.dart';
import 'package:sollunga/data/verb_lessons.dart';
import 'package:sollunga/data/work_lessons.dart';
import 'package:sollunga/data/writing_lessons.dart';
import 'package:sollunga/models/grammar_lesson.dart';
import 'package:sollunga/models/topic.dart';
import 'package:sollunga/screens/claude_screen.dart';
import 'package:sollunga/screens/conversation_screen.dart';
import 'package:sollunga/services/claude_app.dart';
import 'package:sollunga/services/listener.dart';
import 'package:sollunga/services/speaker.dart';
import 'package:sollunga/state/progress_controller.dart';

import 'fake_claude_app.dart';
import 'fake_listener.dart';
import 'fake_reminders.dart';
import 'fake_speaker.dart';

GrammarLesson get _present => GrammarLessons.all.first;

Future<void> _show(
  WidgetTester tester,
  Widget screen,
  FakeClaudeApp claude, {
  Map<String, Object> prefs = const {},
  Size size = const Size(800, 2400),
}) async {
  SharedPreferences.setMockInitialValues(prefs);
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => ProgressController()),
      Provider<Speaker>.value(value: FakeSpeaker()),
      Provider<SpeechListener>.value(
          value: FakeListener()..reply = () => 'coffee please'),
      Provider<ClaudeApp>.value(value: claude),
    ],
    child: MaterialApp(home: screen),
  ));
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, String key) async {
  final target = find.byKey(Key(key));
  if (target.evaluate().isEmpty) {
    await tester.scrollUntilVisible(target, 200,
        scrollable: find.byType(Scrollable).first);
  }
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

String _shown(WidgetTester tester) => tester
    .widget<SelectableText>(find.byKey(const Key('claude-message')))
    .data!;

void main() {
  group('the message', () {
    test('for a lesson, whole', () {
      expect(
        ClaudeMessage.build(ClaudeTopic.lesson(_present),
            level: 1, goal: LearningGoal.daily),
        '''
Please be my friendly English speaking partner. My first language is Tamil.

My English level: Beginner
My goal: Talk in daily life
Today's lesson: Present simple (Habits, routines and facts)
Examples from the lesson: "I drink tea every morning." "My brother works in a bank."

How to practise with me:
- Have a real conversation with me about everyday life that makes me use this lesson in my answers.
- Say one short thing at a time, then wait for my answer.
- Use words and sentences that suit my level.
- When I make a mistake, show me the right sentence and explain it in one short line of simple Tamil. Then carry on.
- If I get stuck or write in Tamil, show me how to say it in English.
- After about 10 answers, tell me what I did well and the 3 most useful things to practise, with Tamil help.

Please start now with your first line.''',
      );
    });

    test('every lesson, conversation and topic makes a full message', () {
      final topics = [
        for (final l in [
          ...GrammarLessons.all,
          ...VerbLessons.all,
          ...MistakeLessons.all,
          ...LinkingLessons.all,
          ...SentenceLessons.all,
          ...NumberLessons.all,
          ...FluencyLessons.all,
          ...ReadingLessons.all,
          ...WritingLessons.all,
          ...WorkLessons.all,
        ])
          (ClaudeTopic.lesson(l), l.title),
        for (final s in Scenes.all) (ClaudeTopic.scene(s), s.title),
        for (final t in Topic.values) (ClaudeTopic.words(t), t.title),
        (ClaudeTopic.anything, 'everyday life'),
      ];
      for (final (topic, title) in topics) {
        final message = ClaudeMessage.build(topic, level: 2);
        expect(message, contains(title));
        expect(message, contains('simple Tamil'));
        expect(message, isNot(contains('null')), reason: title);
        // Short enough to read, and to paste into any app.
        expect(message.length, lessThan(2000), reason: title);
      }
    });

    test('a role play says who plays whom', () {
      final message = ClaudeMessage.build(
          ClaudeTopic.scene(Scenes.byId('scene-tea-shop')!));
      expect(message, contains("Today's role play: At the tea shop"));
      expect(message, contains('My part: You are thirsty.'));
      expect(message, contains('Your part: Kumar'));
    });

    test('the level comes from the level check and tests, or says it is not '
        'known', () async {
      Future<String> level(Map<String, Object> saved) async {
        SharedPreferences.setMockInitialValues(saved);
        final prefs = await SharedPreferences.getInstance();
        return ClaudeMessage.fromPrefs(ClaudeTopic.anything, prefs)
            .split('\n')
            .firstWhere((l) => l.startsWith('My English level'));
      }

      expect(await level({}), contains("haven't checked it yet"));
      expect(await level({'level_placed': 1}), endsWith('Beginner'));
      expect(await level({'level_placed': 3}), endsWith('Advanced'));
      expect(await level({'level_passed_1': true}), endsWith('Intermediate'));
      expect(await level({'level_placed': 1, 'level_passed_3': true}),
          endsWith('Advanced'));
    });

    test('nothing but learning details goes in', () async {
      SharedPreferences.setMockInitialValues({
        'xp': 98765,
        'day_streak': 4321,
        'level_placed': 2,
        'learning_goal': 'work',
        'user_name': 'Secret Name',
        'google_email': 'secret@example.com',
      });
      final prefs = await SharedPreferences.getInstance();
      final message =
          ClaudeMessage.fromPrefs(ClaudeTopic.lesson(_present), prefs);
      expect(message, contains('My goal: Speak at work'));
      for (final private in ['98765', '4321', 'Secret', '@']) {
        expect(message, isNot(contains(private)));
      }
    });
  });

  group('the level', () {
    test('is the higher of the check and the tests passed', () async {
      Future<int> start(Map<String, Object> saved) async {
        SharedPreferences.setMockInitialValues(saved);
        return LevelTest.startLevel(await SharedPreferences.getInstance());
      }

      expect(await start({}), 1);
      expect(await start({'level_placed': 2}), 2);
      expect(await start({'level_placed': 3, 'level_passed_1': true}), 3);
      expect(await start({'level_passed_3': true}), 3);
    });
  });

  group('the screen', () {
    String? clipboard;
    var refuseCopy = false;

    setUp(() {
      clipboard = null;
      refuseCopy = false;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') {
          if (refuseCopy) throw PlatformException(code: 'refused');
          clipboard = (call.arguments as Map)['text'] as String?;
        }
        return null;
      });
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null);
    });

    testWidgets('explains pasting first, then copies and opens Claude',
        (tester) async {
      final claude = FakeClaudeApp();
      await _show(
          tester, ClaudeScreen(topic: ClaudeTopic.lesson(_present)), claude,
          prefs: {'level_placed': 2});
      expect(find.textContaining('tap Paste'), findsOneWidget);
      expect(find.byKey(const Key('tamil-hint')), findsOneWidget);
      expect(clipboard, isNull);
      expect(claude.asked, isEmpty);

      await _tap(tester, 'claude-open');
      expect(claude.asked, ['app']);
      expect(clipboard, _shown(tester));
      expect(clipboard, contains('Intermediate'));
      // Still there when the learner comes back.
      expect(find.byKey(const Key('claude-copied')), findsOneWidget);
      expect(find.byKey(const Key('claude-store')), findsNothing);
    });

    testWidgets('without the app it offers the Play Store or the browser',
        (tester) async {
      final claude = FakeClaudeApp(installed: false);
      await _show(
          tester, const ClaudeScreen(topic: ClaudeTopic.anything), claude);
      await _tap(tester, 'claude-open');
      expect(clipboard, isNotNull);
      expect(find.byKey(const Key('claude-missing')), findsOneWidget);
      expect(find.byKey(const Key('claude-copied')), findsNothing);
      // Nothing else opens until it is asked for.
      expect(claude.asked, ['app']);
      await _tap(tester, 'claude-store');
      await _tap(tester, 'claude-website');
      expect(claude.asked, ['app', 'store', 'website']);
      expect(find.byKey(const Key('claude-nothing-opened')), findsNothing);
    });

    testWidgets('says where to go when nothing opens', (tester) async {
      await _show(tester, const ClaudeScreen(topic: ClaudeTopic.anything),
          FakeClaudeApp(installed: false, opensLinks: false));
      await _tap(tester, 'claude-open');
      await _tap(tester, 'claude-website');
      expect(find.byKey(const Key('claude-nothing-opened')), findsOneWidget);
    });

    testWidgets('does not open Claude when the phone refuses to copy',
        (tester) async {
      refuseCopy = true;
      final claude = FakeClaudeApp();
      await _show(
          tester, const ClaudeScreen(topic: ClaudeTopic.anything), claude);
      await _tap(tester, 'claude-open');
      expect(find.byKey(const Key('claude-copy-failed')), findsOneWidget);
      expect(claude.asked, isEmpty);
    });

    testWidgets('fits a small phone with large text', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await _show(tester, ClaudeScreen(topic: ClaudeTopic.lesson(_present)),
          FakeClaudeApp(installed: false),
          size: const Size(360, 640));
      await _tap(tester, 'claude-open');
      await _tap(tester, 'claude-website');
      expect(tester.takeException(), isNull);
    });

    testWidgets('after a conversation, it carries on the same role play',
        (tester) async {
      final claude = FakeClaudeApp();
      await _show(tester,
          ConversationScreen(scene: Scenes.byId('scene-tea-shop')!), claude);
      await _tap(tester, 'talk-begin');
      while (find.byKey(const Key('talk-finish')).evaluate().isEmpty) {
        await _tap(tester, 'talk-mic');
      }
      await _tap(tester, 'talk-finish');
      await _tap(tester, 'claude-button');
      expect(_shown(tester), contains("Today's role play: At the tea shop"));
      // What the learner said stays in Sollunga.
      expect(_shown(tester), isNot(contains('coffee please')));
    });

    testWidgets('from home it is about today\'s lesson or the picked topic, '
        'and progress stays as it was', (tester) async {
      SharedPreferences.setMockInitialValues({
        'welcome_done': true,
        'xp': 450,
        'grammar_best_${_present.id}': 4,
      });
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final claude = FakeClaudeApp();
      await tester.pumpWidget(SollungaApp(
          speaker: FakeSpeaker(),
          listener: FakeListener(),
          reminders: FakeReminders(),
          claude: claude));
      await tester.pumpAndSettle();
      await _tap(tester, 'nav-practice');
      final prefs = await SharedPreferences.getInstance();
      Map<String, Object?> saved() =>
          {for (final k in prefs.getKeys()) k: prefs.get(k)};
      final before = saved();

      await _tap(tester, 'home-claude');
      final today = [
        ...GrammarLessons.all,
        ...VerbLessons.all,
        ...MistakeLessons.all,
        ...LinkingLessons.all,
      ].firstWhere((l) => l.id == prefs.getString('plan_lesson'));
      expect(_shown(tester), contains("Today's lesson: ${today.title}"));
      await _tap(tester, 'claude-open');
      expect(claude.asked, ['app']);
      expect(saved(), before);
      await tester.pageBack();
      await tester.pumpAndSettle();

      // A lesson has the button too.
      await _tap(tester, 'home-grammar');
      await _tap(tester, 'lesson-item-${_present.id}');
      await _tap(tester, 'claude-button');
      expect(_shown(tester), contains(_present.title));
      expect(saved(), before);
    });
  });

  group('opening the app on the phone', () {
    TestWidgetsFlutterBinding.ensureInitialized();

    void answer(Future<Object?>? Function(MethodCall)? handler) =>
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(DeviceClaudeApp.channel, handler);

    tearDown(() => answer(null));

    test('asks Android, and passes on whether it opened', () async {
      final asked = <String>[];
      answer((call) async {
        asked.add(call.method);
        return call.method != 'openApp';
      });
      const claude = DeviceClaudeApp();
      expect(await claude.open(), isFalse);
      expect(await claude.openStore(), isTrue);
      expect(await claude.openWebsite(), isTrue);
      expect(asked, ['openApp', 'openStore', 'openWebsite']);
    });

    test('is a plain no where the phone has no answer or an error', () async {
      expect(await const DeviceClaudeApp().open(), isFalse);
      answer((_) async => throw PlatformException(code: 'error'));
      expect(await const DeviceClaudeApp().open(), isFalse);
    });

    test('the Android side answers the same names and may see Claude', () {
      final kotlin = File('android/app/src/main/kotlin/com/sollunga/sollunga/'
              'MainActivity.kt')
          .readAsStringSync();
      for (final name in ['openApp', 'openStore', 'openWebsite']) {
        expect(kotlin, contains('"$name" ->'));
      }
      expect(kotlin, contains('"${DeviceClaudeApp.channel.name}"'));
      // Android 11 and newer hide apps that the manifest doesn't name.
      final app = RegExp('CLAUDE_APP = "([^"]+)"').firstMatch(kotlin)![1];
      final manifest = File('android/app/src/main/AndroidManifest.xml')
          .readAsStringSync();
      expect(manifest, contains('<package android:name="$app"/>'));
    });
  });
}
