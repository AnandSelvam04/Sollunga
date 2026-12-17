// The parts of the course added after the review: first words, numbers,
// reading, writing, more conversations, talking for a minute and the last
// grammar lessons.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sollunga/data/dialogues.dart';
import 'package:sollunga/data/grammar_lessons.dart';
import 'package:sollunga/data/number_lessons.dart';
import 'package:sollunga/data/reading_lessons.dart';
import 'package:sollunga/data/sentence_lessons.dart';
import 'package:sollunga/data/talk_topics.dart';
import 'package:sollunga/data/tamil.dart';
import 'package:sollunga/data/word_bank.dart';
import 'package:sollunga/data/writing_lessons.dart';
import 'package:sollunga/models/game_mode.dart';
import 'package:sollunga/models/grammar_lesson.dart';
import 'package:sollunga/models/talk_topic.dart';
import 'package:sollunga/models/topic.dart';
import 'package:sollunga/screens/numbers_screen.dart';
import 'package:sollunga/screens/reading_screen.dart';
import 'package:sollunga/screens/sentences_screen.dart';
import 'package:sollunga/screens/talk_screen.dart';
import 'package:sollunga/screens/writing_screen.dart';
import 'package:sollunga/services/listener.dart';
import 'package:sollunga/services/speaker.dart';
import 'package:sollunga/state/progress_controller.dart';

import 'fake_listener.dart';
import 'fake_speaker.dart';

/// Shows [screen] with the providers it needs. Returns the progress.
Future<ProgressController> _show(WidgetTester tester, Widget screen,
    {SpeechListener? listener}) async {
  SharedPreferences.setMockInitialValues({});
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final progress = ProgressController();
  await tester.pumpWidget(MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: progress),
      Provider<Speaker>.value(value: FakeSpeaker()),
      Provider<SpeechListener>.value(value: listener ?? FakeListener()),
    ],
    child: MaterialApp(home: screen),
  ));
  await tester.pumpAndSettle();
  return progress;
}

/// Checks a set of lessons like the other lesson books.
void _wellFormed(List<GrammarLesson> lessons, {int questions = 6}) {
  for (final l in lessons) {
    expect(l.rules.length, greaterThanOrEqualTo(3), reason: l.id);
    expect(l.examples.length, greaterThanOrEqualTo(3), reason: l.id);
    expect(l.uses.length, greaterThanOrEqualTo(3), reason: l.id);
    expect(l.questions.length, greaterThanOrEqualTo(questions), reason: l.id);
    expect(Tamil.lesson(l.id), isNotNull, reason: l.id);
    for (final q in l.questions) {
      expect(q.prompt.contains('___') || q.prompt.endsWith('?'), isTrue,
          reason: q.prompt);
      expect(q.options, contains(q.answer), reason: q.prompt);
      expect(q.options.toSet().length, q.options.length, reason: q.prompt);
      expect(q.why, isNotEmpty, reason: q.prompt);
    }
  }
  final levels = lessons.map((l) => l.level).toList();
  expect(levels, List.of(levels)..sort());
}

void main() {
  group('first words', () {
    test('cover numbers, days, months, colours, family, body, clothes, food',
        () {
      final words = {
        for (final w in WordBank.byTopic(Topic.basics)) w.word.toLowerCase()
      };
      expect(words.length, greaterThanOrEqualTo(100));
      for (final w in [
        'seven',
        'monday',
        'december',
        'blue',
        'grandmother',
        'knee',
        'saree',
        'rice',
      ]) {
        expect(words, contains(w));
      }
      for (final w in WordBank.byTopic(Topic.basics)) {
        expect(Tamil.word(w.word), isNotNull, reason: w.word);
      }
    });

    test('words without synonyms leave out the synonym game', () {
      final seven = WordBank.words.firstWhere((w) => w.word == 'seven');
      expect(seven.synonyms, isEmpty);
      expect(seven.suitableModes, isNot(contains(GameMode.synonym)));
      expect(seven.suitableModes, contains(GameMode.meaning));
    });
  });

  group('lessons', () {
    test('numbers cover prices, phone numbers, time and dates', () {
      expect(NumberLessons.all.length, greaterThanOrEqualTo(5));
      _wellFormed(NumberLessons.all);
      final titles = NumberLessons.all.map((l) => l.title).join(' ');
      expect(titles, contains('Telling the time'));
      expect(titles, contains('Prices'));
    });

    test('reading lessons each have a text to read', () {
      expect(ReadingLessons.all.length, greaterThanOrEqualTo(10));
      _wellFormed(ReadingLessons.all);
      for (final l in ReadingLessons.all) {
        expect(l.isReading, isTrue, reason: l.id);
        expect(l.passage.length, greaterThanOrEqualTo(3), reason: l.id);
      }
    });

    test('writing lessons each have a task and a model answer', () {
      expect(WritingLessons.all.length, greaterThanOrEqualTo(8));
      _wellFormed(WritingLessons.all);
      for (final l in WritingLessons.all) {
        expect(l.isWriting, isTrue, reason: l.id);
        expect(l.model, isNotEmpty, reason: l.id);
      }
      final json = WritingLessons.all.first.toJson();
      expect(GrammarLesson.fromJson(json).task, WritingLessons.all.first.task);
    });

    test('build a sentence covers word order and present, past and future', () {
      expect(SentenceLessons.all.length, greaterThanOrEqualTo(5));
      _wellFormed(SentenceLessons.all, questions: 8);
      final rules = SentenceLessons.all
          .expand((l) => [...l.rules, ...l.examples])
          .join(' ');
      for (final form in [
        "I don't eat",
        'Do you eat?',
        "I didn't eat",
        'Did you eat?',
        "I won't eat",
        'Will you eat?',
        'going to',
      ]) {
        expect(rules, contains(form));
      }
      expect(sentenceChart.map((r) => r.time),
          containsAll(['Present', 'Past', 'Future, will']));
    });

    test('the last grammar lessons are there', () {
      for (final id in ['third-conditional', 'wish', 'future-perfect']) {
        final l = GrammarLessons.byId(id);
        expect(l, isNotNull, reason: id);
        expect(l!.level, 3);
        expect(l.uses.length, greaterThanOrEqualTo(3));
      }
    });

    test('no lesson id is used twice across the lesson books', () {
      final ids = [
        for (final l in GrammarLessons.all) l.id,
        for (final l in NumberLessons.all) l.id,
        for (final l in ReadingLessons.all) l.id,
        for (final l in WritingLessons.all) l.id,
        for (final t in TalkTopics.all) t.id,
        for (final l in SentenceLessons.all) l.id,
      ];
      expect(ids.toSet().length, ids.length);
    });

    test('the new conversations are there', () {
      final ids = Dialogues.all.map((d) => d.id).toSet();
      for (final id in [
        'pharmacy',
        'auto-ride',
        'delivery-call',
        'school-meeting',
        'government-office',
        'emergency-call',
      ]) {
        expect(ids, contains(id));
      }
    });

    test('talk topics have ideas, phrases and an example answer', () {
      expect(TalkTopics.all.length, greaterThanOrEqualTo(10));
      for (final t in TalkTopics.all) {
        expect(t.ideas.length, greaterThanOrEqualTo(4), reason: t.id);
        expect(t.phrases.length, greaterThanOrEqualTo(4), reason: t.id);
        expect(t.uses.length, greaterThanOrEqualTo(3), reason: t.id);
        expect(Tamil.lesson(t.id), isNotNull, reason: t.id);
        // An example answer is about a minute long.
        final words = t.model.split(' ').length;
        expect(words, inInclusiveRange(80, 160), reason: t.id);
      }
      expect(TalkTopic.scoreFor(0), 0);
      expect(TalkTopic.scoreFor(45), 4);
      expect(TalkTopic.scoreFor(300), TalkTopic.maxScore);
    });
  });

  group('screens', () {
    testWidgets('a reading lesson shows the text, also while practising',
        (tester) async {
      await _show(tester, const ReadingScreen());
      final lesson = ReadingLessons.all.first;
      await tester.tap(find.byKey(Key('lesson-item-${lesson.id}')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('reading-passage')), findsOneWidget);
      await tester.ensureVisible(find.textContaining('Practise ('));
      await tester.tap(find.textContaining('Practise ('));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('reading-again')), findsOneWidget);
    });

    testWidgets('a writing lesson shows the model answer after writing',
        (tester) async {
      await _show(tester, const WritingScreen());
      final lesson = WritingLessons.all.first;
      await tester.tap(find.byKey(Key('lesson-item-${lesson.id}')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('writing-box')));
      await tester.enterText(
          find.byKey(const Key('writing-box')), 'Hi Suresh! Come on Sunday.');
      expect(find.byKey(const Key('writing-model')), findsNothing);
      await tester.ensureVisible(find.byKey(const Key('writing-show-model')));
      await tester.tap(find.byKey(const Key('writing-show-model')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('writing-model')), findsOneWidget);
    });

    testWidgets('build a sentence opens the chart and a lesson',
        (tester) async {
      await _show(tester, const SentencesScreen());
      await tester.tap(find.byKey(const Key('sentences-chart')));
      await tester.pumpAndSettle();
      expect(find.text("I didn't eat."), findsOneWidget);
      expect(find.text('Will you eat?'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      final lesson = SentenceLessons.all.first;
      await tester.ensureVisible(find.byKey(Key('lesson-item-${lesson.id}')));
      await tester.tap(find.byKey(Key('lesson-item-${lesson.id}')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('lesson-uses')), findsOneWidget);
    });

    testWidgets('the numbers book lists every lesson', (tester) async {
      await _show(tester, const NumbersScreen());
      for (final l in NumberLessons.all) {
        await tester.ensureVisible(find.byKey(Key('lesson-item-${l.id}')));
        expect(find.byKey(Key('lesson-item-${l.id}')), findsOneWidget);
      }
    });

    testWidgets('talking for a minute counts the words and saves the score',
        (tester) async {
      final listener = FakeListener();
      var said = false;
      listener.reply = () {
        if (said) return '';
        said = true;
        return 'My name is Ravi and I live in Salem with my parents. '
            'I work as a teacher in a school near my house and I like it.';
      };
      final topic = TalkTopics.all.first;
      final progress = await _show(tester, TalkTopicScreen(topic: topic),
          listener: listener);
      expect(find.byKey(const Key('talk-start')), findsOneWidget);
      await tester.ensureVisible(find.byKey(const Key('talk-start')));
      await tester.tap(find.byKey(const Key('talk-start')));
      await tester.pump();
      expect(find.byKey(const Key('talk-seconds-left')), findsOneWidget);
      // A second passes on the clock.
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('59'), findsOneWidget);
      await tester.ensureVisible(find.byKey(const Key('talk-stop')));
      await tester.tap(find.byKey(const Key('talk-stop')));
      await tester.pumpAndSettle();
      expect(find.text('27 words'), findsOneWidget);
      expect(progress.grammarBest(topic.id), 2);
      // My name is… and I work as… were used.
      expect(find.text('My name is…'), findsOneWidget);
    });

    testWidgets('the minute ends by itself', (tester) async {
      final topic = TalkTopics.all.first;
      await _show(tester, TalkTopicScreen(topic: topic, seconds: 3),
          listener: FakeListener(finishes: false));
      await tester.ensureVisible(find.byKey(const Key('talk-start')));
      await tester.tap(find.byKey(const Key('talk-start')));
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('talk-words')), findsOneWidget);
      expect(find.textContaining("I didn't hear anything"), findsOneWidget);
    });

    testWidgets('the talk list opens a topic', (tester) async {
      await _show(tester, const TalkScreen());
      final topic = TalkTopics.all.first;
      await tester.tap(find.byKey(Key('talk-item-${topic.id}')));
      await tester.pumpAndSettle();
      expect(find.text(topic.prompt), findsOneWidget);
    });
  });
}
