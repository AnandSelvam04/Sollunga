// The advanced set: grammar, verbs, connecting words, word choice,
// conversations and speaking topics.
import 'package:flutter_test/flutter_test.dart';

import 'package:sollunga/data/dialogues.dart';
import 'package:sollunga/data/grammar_lessons.dart';
import 'package:sollunga/data/level_test.dart';
import 'package:sollunga/data/linking_lessons.dart';
import 'package:sollunga/data/mistake_lessons.dart';
import 'package:sollunga/data/talk_topics.dart';
import 'package:sollunga/data/tamil.dart';
import 'package:sollunga/data/verb_lessons.dart';

void main() {
  const grammar = [
    'mixed-conditional',
    'advanced-passive',
    'reported-questions',
    'cleft-emphasis',
    'inversion',
    'participle-clauses',
  ];
  const others = [
    'verb-causative',
    'verb-gerund-infinitive-meaning',
    'link-advanced-contrast',
    'mistake-word-choice',
  ];

  test('the advanced lessons are there, at level 3, with Tamil help', () {
    final all = [
      ...GrammarLessons.all,
      ...VerbLessons.all,
      ...LinkingLessons.all,
      ...MistakeLessons.all,
    ];
    for (final id in [...grammar, ...others]) {
      final lesson = all.where((l) => l.id == id).firstOrNull;
      expect(lesson, isNotNull, reason: id);
      expect(lesson!.level, 3, reason: id);
      expect(lesson.questions.length, 6, reason: id);
      expect(lesson.uses.length, greaterThanOrEqualTo(3), reason: id);
      expect(Tamil.lesson(id), isNotNull, reason: id);
    }
  });

  test('the advanced level has enough lessons for its test', () {
    expect(LevelTest.lessonsAt(3).length,
        greaterThanOrEqualTo(LevelTest.testSize));
  });

  test('advanced conversations and speaking topics are there', () {
    final dialogues = Dialogues.all.map((d) => d.id).toSet();
    expect(dialogues,
        containsAll(['salary-talk', 'giving-feedback', 'handling-complaint']));
    final topics = TalkTopics.all.map((t) => t.id).toSet();
    expect(topics, containsAll(['talk-work-from-home', 'talk-problem-solved']));
    expect(Dialogues.all.where((d) => d.level == 3).length,
        greaterThanOrEqualTo(9));
  });
}
