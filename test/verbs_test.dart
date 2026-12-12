import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:sollunga/data/grammar_lessons.dart';
import 'package:sollunga/data/verb_lessons.dart';
import 'package:sollunga/screens/verbs_screen.dart';

void main() {
  test('verb lessons cover helping verbs, tenses and mixed-up verbs', () {
    expect(VerbLessons.helpers.length, greaterThanOrEqualTo(6));
    expect(VerbLessons.tenses.length, greaterThanOrEqualTo(7));
    expect(VerbLessons.pairs.length, greaterThanOrEqualTo(10));
    final titles = VerbLessons.all.map((l) => l.title.toLowerCase()).join(' ');
    for (final word in ['was', 'had', 'has been', 'make or do']) {
      expect(titles, contains(word));
    }
  });

  test('every verb lesson is well formed', () {
    final ids = <String>{for (final l in GrammarLessons.all) l.id};
    for (final l in VerbLessons.all) {
      expect(ids.add(l.id), isTrue, reason: 'duplicate id ${l.id}');
      expect(l.rules.length, greaterThanOrEqualTo(3));
      expect(l.examples.length, greaterThanOrEqualTo(3));
      expect(l.questions, hasLength(6));
      for (final q in l.questions) {
        expect(q.prompt, contains('___'), reason: q.prompt);
        expect(q.options, contains(q.answer), reason: q.prompt);
        expect(q.options.toSet().length, q.options.length);
        expect(q.why, isNotEmpty);
      }
    }
  });

  test('the mixed verb quiz draws 10 different questions', () {
    final quiz = VerbsScreen.mixedQuiz(Random(3));
    expect(quiz.questions, hasLength(VerbsScreen.quizSize));
    expect(quiz.questions.map((q) => q.prompt).toSet().length,
        VerbsScreen.quizSize);
  });
}
