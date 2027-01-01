// The mistake spotter: it must catch the common slips, put them right, and
// above all never mark a right sentence wrong.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:sollunga/data/dialogues.dart';
import 'package:sollunga/data/fluency_lessons.dart';
import 'package:sollunga/data/grammar_lessons.dart';
import 'package:sollunga/data/linking_lessons.dart';
import 'package:sollunga/data/mistake_lessons.dart';
import 'package:sollunga/data/number_lessons.dart';
import 'package:sollunga/data/quick_replies.dart';
import 'package:sollunga/data/reading_lessons.dart';
import 'package:sollunga/data/scenes.dart';
import 'package:sollunga/data/sentence_lessons.dart';
import 'package:sollunga/data/sentence_patterns.dart';
import 'package:sollunga/data/slip_check.dart';
import 'package:sollunga/data/story.dart';
import 'package:sollunga/data/talk_topics.dart';
import 'package:sollunga/data/verb_lessons.dart';
import 'package:sollunga/data/word_bank.dart';
import 'package:sollunga/data/work_lessons.dart';
import 'package:sollunga/data/writing_lessons.dart';
import 'package:sollunga/services/speaker.dart';
import 'package:sollunga/widgets/slip_notes.dart';

import 'fake_speaker.dart';

/// Every sentence the app teaches as right.
List<String> _rightSentences() {
  final out = <String>[];
  for (final d in Dialogues.all) {
    out.addAll(d.lines.map((l) => l.text));
  }
  for (final c in Story.all) {
    out.addAll(c.dialogue.lines.map((l) => l.text));
  }
  for (final l in [
    ...GrammarLessons.all,
    ...VerbLessons.all,
    ...MistakeLessons.all,
    ...LinkingLessons.all,
    ...SentenceLessons.all,
    ...NumberLessons.all,
    ...ReadingLessons.all,
    ...WritingLessons.all,
    ...WorkLessons.all,
    ...FluencyLessons.all,
  ]) {
    out
      ..addAll(l.examples)
      ..addAll(l.passage)
      ..addAll([
        for (final q in l.questions)
          if (q.prompt.contains('___')) q.completed,
      ]);
    if (l.model != null) out.add(l.model!);
  }
  for (final p in SentencePatterns.all) {
    out.addAll(p.examples);
  }
  for (final q in QuickReplies.all) {
    out
      ..add(q.say)
      ..addAll(q.answers);
  }
  out.addAll(TalkTopics.all.map((t) => t.model));
  out.addAll(WordBank.words.map((w) => w.completedExample));
  for (final s in Scenes.all) {
    for (final n in s.nodes.values) {
      out
        ..add(n.say.text)
        ..addAll(n.ideas)
        ..addAll(n.paths.map((p) => p.reply.text));
    }
  }
  // A few examples show the wrong form on purpose: "(not I'm ...)".
  return out.where((s) => !s.contains('(not ')).toList();
}

/// How the phone writes speech: no capitals, commas or full stops.
String _asHeard(String s) =>
    s.replaceAll(RegExp(r'[.,?!;:"]'), '').toLowerCase();

void main() {
  final examples =
      jsonDecode(File('test/data/slip_examples.json').readAsStringSync())
          as Map<String, dynamic>;

  test('catches each slip and gives the right sentence', () {
    final wrong = (examples['wrong'] as List).cast<Map<String, dynamic>>();
    expect(wrong.length, greaterThan(150));
    for (final x in wrong) {
      final said = x['said'] as String;
      final r = SlipCheck.check(said);
      expect(r.better, x['right'], reason: said);
      expect(r.notes.map((n) => n.id), contains(x['note']), reason: said);
      // The right sentence is left alone.
      expect(SlipCheck.check(r.better).hasSlips, isFalse, reason: r.better);
    }
  });

  test('every kind of slip has an example, Tamil help and a lesson', () {
    final covered = {
      for (final x in examples['wrong'] as List)
        (x as Map<String, dynamic>)['note'],
    };
    expect(SlipCheck.ruleCount, greaterThan(100));
    for (final n in SlipCheck.notes) {
      expect(covered, contains(n.id));
      expect(n.title, isNotEmpty);
      expect(n.why, isNotEmpty);
      expect(n.tamil, matches(RegExp('[\u0B80-\u0BFF]')), reason: n.id);
      expect(SlipNotes.lessonFor(n), isNotNull, reason: n.lessonId);
    }
  });

  test('right sentences that look like slips are left alone', () {
    final right = (examples['right'] as List).cast<String>();
    expect(right.length, greaterThan(500));
    for (final s in right) {
      final r = SlipCheck.check(s);
      expect(r.hasSlips, isFalse, reason: '$s -> ${r.better}');
      expect(r.better, r.said);
    }
  });

  test('no sentence the app teaches is marked wrong', () {
    final all = _rightSentences();
    expect(all.length, greaterThan(5000));
    for (final s in all) {
      for (final text in [s, _asHeard(s)]) {
        final r = SlipCheck.check(text);
        expect(r.hasSlips, isFalse, reason: '$text -> ${r.better}');
      }
    }
  });

  test('puts several slips right at once, and leaves the rest as it was', () {
    final r = SlipCheck.check(
        'My father don’t like tea. He drinks coffee. I didnt went there.');
    expect(r.better,
        "My father doesn't like tea. He drinks coffee. I didn't go there.");
    expect(r.notes.map((n) => n.id), ['doesnt', 'didnt-base']);
    expect(SlipCheck.check('').hasSlips, isFalse);
    expect(SlipCheck.check('...').hasSlips, isFalse);
  });

  test('a long talk shows only the part that changed', () {
    final r = SlipCheck.check('on Sunday I got up at six and went to the '
        'market with my wife and then we discussed about the trip with my '
        'brother and his family over lunch');
    expect(r.short, startsWith('… '));
    expect(r.short, contains('we discussed the trip'));
    expect(r.short.split(' ').length, lessThan(16));
  });

  test('the same slip said twice is shown once', () {
    expect(SlipCheck.checkAll(['he don\'t know', "he don't know", 'I know']),
        hasLength(1));
  });

  testWidgets('shows the right sentence, the reason and Tamil, and opens '
      'the lesson', (tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final speaker = FakeSpeaker();
    await tester.pumpWidget(Provider<Speaker>.value(
      value: speaker,
      child: const MaterialApp(
        home: Scaffold(body: SlipNotes(["let's discuss about the plan"])),
      ),
    ));
    expect(find.text("Let's discuss the plan"), findsOneWidget);
    expect(find.byKey(const Key('tamil-hint')), findsOneWidget);
    await tester.tap(find.byIcon(Icons.volume_up_rounded));
    expect(speaker.spoken.last, "Let's discuss the plan");
    expect(find.byKey(const Key('slip-lesson-extra-about')), findsOneWidget);
  });

  testWidgets('shows nothing for a right sentence', (tester) async {
    await tester.pumpWidget(Provider<Speaker>.value(
      value: FakeSpeaker(),
      child: const MaterialApp(
        home: Scaffold(body: SlipNotes(["let's discuss the plan"])),
      ),
    ));
    expect(find.byKey(const Key('slip-notes')), findsNothing);
  });
}
