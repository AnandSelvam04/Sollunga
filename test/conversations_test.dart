// Conversations that change with what the learner says: the paths, how
// answers are understood, and the screen.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sollunga/data/answer_match.dart';
import 'package:sollunga/data/learning_goal.dart';
import 'package:sollunga/data/scene_talk.dart';
import 'package:sollunga/data/scenes.dart';
import 'package:sollunga/data/speech_check.dart';
import 'package:sollunga/models/scene.dart';
import 'package:sollunga/screens/conversation_screen.dart';
import 'package:sollunga/screens/conversations_screen.dart';
import 'package:sollunga/services/listener.dart';
import 'package:sollunga/services/speaker.dart';
import 'package:sollunga/state/progress_controller.dart';

import 'fake_listener.dart';
import 'fake_speaker.dart';

Scene get _tea => Scenes.byId('scene-tea-shop')!;

class _App {
  _App(this.listener, this.speaker, this.progress);
  final FakeListener listener;
  final FakeSpeaker speaker;
  final ProgressController progress;
}

Future<_App> _show(
  WidgetTester tester,
  Widget screen, {
  FakeListener? listener,
  Map<String, Object> prefs = const {},
  Size size = const Size(800, 2400),
}) async {
  SharedPreferences.setMockInitialValues(prefs);
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final app = _App(
      listener ?? FakeListener(), FakeSpeaker(), ProgressController());
  await tester.pumpWidget(MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: app.progress),
      Provider<Speaker>.value(value: app.speaker),
      Provider<SpeechListener>.value(value: app.listener),
    ],
    child: MaterialApp(home: screen),
  ));
  await tester.pumpAndSettle();
  return app;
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

Future<void> _say(WidgetTester tester, _App app, String words) async {
  app.listener.reply = () => words;
  await _tap(tester, 'talk-mic');
}

String _line(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const Key('talk-line'))).data!;

void main() {
  group('the conversations', () {
    test('every path leads on and reaches an end, with no loops', () {
      expect(Scenes.all.length, greaterThanOrEqualTo(10));
      final levels = Scenes.all.map((s) => s.level).toList();
      expect(levels, List.of(levels)..sort());
      for (final scene in Scenes.all) {
        final reached = <String>{};
        void walk(String id, List<String> path) {
          expect(path, isNot(contains(id)), reason: '${scene.id}: loop');
          final node = scene.nodes[id];
          expect(node, isNotNull, reason: '${scene.id}: no "$id"');
          reached.add(id);
          if (node!.isEnd) return;
          expect(node.paths.length, greaterThanOrEqualTo(2), reason: id);
          for (final p in [...node.paths, node.otherwise!, node.open]) {
            if (p != null) walk(p.to, [...path, id]);
          }
        }

        walk(scene.start, const []);
        expect(reached, scene.nodes.keys.toSet(), reason: scene.id);
      }
    });

    test('every line has Tamil, and every question has help', () {
      final tamil = RegExp('[\u0B80-\u0BFF]');
      for (final scene in Scenes.all) {
        expect(scene.place.tamil, matches(tamil));
        expect(ConversationsScreen.iconFor(scene), isNot(Icons.forum_rounded));
        for (final n in scene.nodes.values) {
          for (final line in [
            n.say,
            n.you,
            n.again,
            n.open?.reply,
            n.otherwise?.reply,
            ...n.paths.map((p) => p.reply),
          ]) {
            if (line == null) continue;
            expect(line.text, isNotEmpty);
            expect(line.tamil, matches(tamil), reason: line.text);
          }
          if (!n.isEnd) {
            expect(n.again, isNotNull, reason: n.say.text);
            expect(n.ideas.length, greaterThanOrEqualTo(2),
                reason: n.say.text);
          }
        }
      }
    });

    test('every idea it offers is understood', () {
      for (final scene in Scenes.all) {
        for (final n in scene.nodes.values) {
          for (final idea in n.ideas) {
            final (kind, _) = AnswerMatch.read(n, idea);
            expect(kind, anyOf(AnswerKind.path, AnswerKind.open),
                reason: '${scene.id}: $idea');
          }
        }
      }
    });

    test('every goal has conversations', () {
      for (final goal in LearningGoal.values) {
        expect(Scenes.forGoal(goal), isNotEmpty, reason: goal.name);
      }
      expect(Scenes.forGoal(null), isEmpty);
      // The ones made for the goal come before the ones that also help.
      expect(Scenes.forGoal(LearningGoal.work).first.id, 'scene-ask-leave');
      expect(Scenes.forGoal(LearningGoal.interview).first.id,
          'scene-interview');
      expect(Scenes.forGoal(LearningGoal.daily).first.id, 'scene-tea-shop');
      final names = LearningGoal.values.map((g) => g.name).toSet();
      for (final s in Scenes.all) {
        expect(names, containsAll(s.goals), reason: s.id);
      }
    });
  });

  group('understanding answers', () {
    test('answers in the learner\'s own words get the right reply', () {
      final cases =
          (jsonDecode(File('test/data/scene_answers.json').readAsStringSync())
                  as List)
              .cast<Map<String, dynamic>>();
      expect(cases.length, greaterThan(100));
      for (final c in cases) {
        final node = Scenes.byId(c['scene'] as String)!
            .nodes[c['node'] as String]!;
        final (kind, path) = AnswerMatch.read(node, c['said'] as String);
        // "-missed" and the like stand for an answer with no path.
        final got = path?.reply.text ?? '-${kind.name}';
        expect(got, startsWith(c['reply'] as String),
            reason: '${c['node']}: ${c['said']}');
      }
    });

    test('yes and no in their many forms', () {
      bool? read(String s) => AnswerMatch.yesNo(SpeechCheck.words(s));
      for (final s in [
        'Yes',
        'yeah sure',
        'Okay',
        'of course',
        'No problem!',
        "I don't mind",
        'why not',
        'I do',
      ]) {
        expect(read(s), isTrue, reason: s);
      }
      for (final s in [
        'No',
        'No, thank you',
        "I don't want it",
        'not now please',
        'nothing',
      ]) {
        expect(read(s), isFalse, reason: s);
      }
      expect(read('the blue one'), isNull);
    });

    test('saying you don\'t want something is not asking for it', () {
      bool has(String s, String w) =>
          AnswerMatch.mentions(SpeechCheck.words(s), w);
      expect(has("I don't really like tea", 'tea'), isFalse);
      expect(has("I don't want tea, give me coffee", 'coffee'), isTrue);
      expect(has('two cups of tea', 'cup'), isTrue);
      expect(has('I am busy', 'bus'), isFalse);
    });
  });

  group('the talk', () {
    test('what you say decides what comes next', () {
      final tea = SceneTalk(_tea)..answer('a tea please');
      final coffee = SceneTalk(_tea)..answer('coffee');
      expect(tea.nodeId, 'sugar');
      expect(coffee.nodeId, 'strong');
      expect(tea.lastLine.text, contains('sugar'));
    });

    test('an answer it misses gets a kind, simpler question, then it '
        'moves on', () {
      final talk = SceneTalk(_tea);
      expect(talk.answer('my uncle is a policeman'), TalkResult.tryAgain);
      expect(talk.missed, isTrue);
      expect(talk.nodeId, 'order');
      expect(talk.lastLine.text, startsWith('Sorry'));
      expect(talk.lastLine.text, contains(_tea.nodes['order']!.again!.text));
      expect(talk.answer('he lives in Trichy'), TalkResult.movedOn);
      expect(talk.nodeId, isNot('order'));
      expect(talk.missed, isFalse);
      expect((talk.understood, talk.answered), (0, 1));
    });

    test('not knowing what to say is fine', () {
      final talk = SceneTalk(_tea);
      expect(talk.answer("I don't know"), TalkResult.tryAgain);
      expect(talk.lastLine.text, startsWith("That's all right"));
    });

    test('asking to hear it again doesn\'t count against you', () {
      final talk = SceneTalk(_tea);
      expect(talk.answer('Sorry, can you repeat that?'), TalkResult.repeated);
      expect(talk.lastLine.text, contains(_tea.nodes['order']!.say.text));
      expect(talk.missed, isFalse);
      expect(talk.answer('  '), TalkResult.silent);
      expect(talk.answered, 0);
    });

    test('asking "what about you?" gets an answer', () {
      final talk = SceneTalk(Scenes.byId('scene-new-neighbour')!)
        ..answer('I am Arun')
        ..answer('I am from Madurai, and you?');
      expect(talk.lastLine.text, contains("I'm from Tirunelveli"));
    });

    test('an answer can be taken back', () {
      final talk = SceneTalk(_tea)
        ..answer('coffee')
        ..answer('strong');
      expect(talk.answered, 2);
      talk.undo();
      expect(talk.nodeId, 'strong');
      expect((talk.understood, talk.answered), (1, 1));
      talk.undo();
      expect(talk.turns, hasLength(1));
      expect(talk.canUndo, isFalse);
      talk.undo();
      expect(talk.nodeId, _tea.start);
    });

    test('it always ends, whatever is said', () {
      for (final scene in Scenes.all) {
        for (final words in ['blah blah', 'yes', 'no', "I don't know"]) {
          final talk = SceneTalk(scene);
          var n = 0;
          while (!talk.finished) {
            talk.answer(words);
            expect(++n, lessThan(30), reason: '${scene.id}: $words');
          }
          expect(talk.answered, greaterThanOrEqualTo(3));
        }
      }
    });
  });

  group('the screen', () {
    testWidgets('a whole conversation, with a slip put right', (tester) async {
      final app = await _show(tester, ConversationScreen(scene: _tea));
      await _tap(tester, 'talk-begin');
      expect(app.speaker.spoken.last, contains('What would you like?'));
      // Beginners see the Tamil under each line.
      expect(find.textContaining('என்ன வேண்டும்?'), findsOneWidget);

      await _say(tester, app, 'I am want one coffee');
      expect(_line(tester), contains('strong or light'));
      expect(app.speaker.spoken.last, _line(tester));
      expect(find.byKey(const Key('slip-better')), findsOneWidget);
      expect(find.text('I want one coffee'), findsOneWidget);

      await _say(tester, app, 'strong');
      await _say(tester, app, 'no thank you');
      await _say(tester, app, 'I will sit here');
      await _say(tester, app, 'cash');
      await _tap(tester, 'talk-finish');
      expect(find.text('5 of 5 understood'), findsOneWidget);
      expect(find.text('I want one coffee'), findsOneWidget);
      expect(app.progress.grammarBest(_tea.id), 5);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getInt('grammar_best_${_tea.id}'), 5);

      await _tap(tester, 'talk-again');
      expect(_line(tester), contains('What would you like?'));
      expect(find.byKey(const Key('talk-undo')), findsNothing);
    });

    testWidgets('a missed answer shows ideas and Tamil and carries on',
        (tester) async {
      final app = await _show(tester,
          ConversationScreen(scene: Scenes.byId('scene-internet')!));
      await _tap(tester, 'talk-begin');
      expect(find.textContaining('என்ன பிரச்சினை?'), findsNothing);
      await _say(tester, app, 'my uncle is a policeman');
      expect(_line(tester), startsWith('Sorry'));
      expect(find.byKey(const Key('talk-ideas')), findsOneWidget);
      expect(find.text('The internet is very slow.'), findsOneWidget);
      expect(find.textContaining('இணையம் மெதுவாக'), findsOneWidget);
      await _say(tester, app, 'blah blah blah');
      expect(_line(tester), contains('When did it start?'));
      expect(find.byKey(const Key('talk-ideas')), findsNothing);
    });

    testWidgets('an answer heard wrong can be said again', (tester) async {
      final app = await _show(tester, ConversationScreen(scene: _tea));
      await _tap(tester, 'talk-begin');
      await _say(tester, app, 'coffee');
      await _tap(tester, 'talk-undo');
      expect(_line(tester), contains('What would you like?'));
      await _say(tester, app, 'tea');
      expect(_line(tester), contains('sugar'));
    });

    testWidgets('silence asks again and keeps the same question',
        (tester) async {
      final app = await _show(tester, ConversationScreen(scene: _tea));
      await _tap(tester, 'talk-begin');
      await _say(tester, app, '');
      expect(find.textContaining("I didn't hear anything"), findsOneWidget);
      expect(_line(tester), contains('What would you like?'));
    });

    testWidgets('a phone that never finishes listening does not get stuck',
        (tester) async {
      final app = await _show(tester, ConversationScreen(scene: _tea),
          listener: _StuckListener('one tea please'));
      await _tap(tester, 'talk-begin');
      await tester.tap(find.byKey(const Key('talk-mic')));
      await tester.pump();
      expect(find.text('one tea please'), findsOneWidget);
      await tester.pump(ConversationScreen.quiet);
      await tester.pump(ConversationScreen.lastWords);
      await tester.pumpAndSettle();
      expect(_line(tester), contains('sugar'));
      expect(app.listener.starts, 1);
    });

    testWidgets('answers can be typed when the phone cannot listen',
        (tester) async {
      await _show(tester, ConversationScreen(scene: _tea),
          listener: FakeListener(available: false));
      expect(find.byKey(const Key('talk-no-mic')), findsOneWidget);
      await _tap(tester, 'talk-begin');
      expect(find.byKey(const Key('talk-mic')), findsNothing);
      await tester.enterText(
          find.byKey(const Key('talk-input')), 'a cup of tea');
      await _tap(tester, 'talk-send');
      expect(_line(tester), contains('sugar'));
    });

    testWidgets('the ones for your goal come first', (tester) async {
      await _show(tester, const ConversationsScreen(),
          prefs: {'learning_goal': 'interview'});
      expect(find.text('FOR YOUR GOAL: GET A JOB'), findsOneWidget);
      final job = tester
          .getTopLeft(find.byKey(const Key('scene-item-scene-interview')));
      final tea = tester
          .getTopLeft(find.byKey(const Key('scene-item-scene-tea-shop')));
      expect(job.dy, lessThan(tea.dy));
      for (final s in Scenes.all) {
        expect(find.byKey(Key('scene-item-${s.id}')), findsOneWidget);
      }
    });

    testWidgets('fits a small phone with large text', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      final app = await _show(tester, ConversationScreen(scene: _tea),
          size: const Size(360, 640));
      await _tap(tester, 'talk-begin');
      await _say(tester, app, 'he go to my uncle house');
      await _say(tester, app, 'I am want tea');
      await _tap(tester, 'talk-type');
      expect(tester.takeException(), isNull);
    });
  });
}

/// Hears words but never says it has finished, even when stopped.
class _StuckListener extends FakeListener {
  _StuckListener(this.words);

  final String words;

  @override
  Future<void> start({required HeardCallback onHeard}) async {
    starts++;
    onHeard(words, false);
  }

  @override
  Future<void> stop() async {}
}
