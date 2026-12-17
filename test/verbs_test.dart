import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:sollunga/data/grammar_lessons.dart';
import 'package:sollunga/data/linking_lessons.dart';
import 'package:sollunga/data/mistake_lessons.dart';
import 'package:sollunga/data/verb_lessons.dart';
import 'package:sollunga/screens/linking_screen.dart';
import 'package:sollunga/screens/mistakes_screen.dart';
import 'package:sollunga/screens/verbs_screen.dart';

void main() {
  test('verb lessons cover helping verbs, tenses and mixed-up verbs', () {
    expect(VerbLessons.helpers.length, greaterThanOrEqualTo(6));
    expect(VerbLessons.tenses.length, greaterThanOrEqualTo(10));
    expect(VerbLessons.pairs.length, greaterThanOrEqualTo(10));
    final titles = VerbLessons.all.map((l) => l.title.toLowerCase()).join(' ');
    for (final word in [
      'was',
      'had',
      'has been',
      'make or do',
      'used to',
      'passive',
      'reported speech',
    ]) {
      expect(titles, contains(word));
    }
  });

  test('the have, has, had lesson says where to use have', () {
    final have = VerbLessons.all.firstWhere((l) => l.id == 'verb-have-has-had');
    expect(have.uses.join(' '), allOf(contains('lunch'), contains('fever')));
    for (final id in [
      'verb-used-to',
      'verb-passive',
      'verb-reported-speech',
    ]) {
      final l = VerbLessons.all.firstWhere((l) => l.id == id);
      expect(l.uses.length, greaterThanOrEqualTo(3), reason: id);
    }
  });

  test('every verb lesson is well formed', () {
    final ids = <String>{for (final l in GrammarLessons.all) l.id};
    for (final l in [
      ...VerbLessons.all,
      ...MistakeLessons.all,
      ...LinkingLessons.all,
    ]) {
      expect(ids.add(l.id), isTrue, reason: 'duplicate id ${l.id}');
      expect(l.rules.length, greaterThanOrEqualTo(3));
      expect(l.examples.length, greaterThanOrEqualTo(3));
      expect(l.questions, hasLength(6));
      expect(l.uses.length, greaterThanOrEqualTo(3), reason: l.id);
      for (final q in l.questions) {
        if (!q.prompt.contains('___')) {
          // A which-is-correct question: the options are whole sentences.
          expect(q.prompt, matches(RegExp(r'[?:]$')), reason: q.prompt);
        }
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

  test('common-mistake lessons are all shown, in groups', () {
    expect(MistakeLessons.all.length, greaterThanOrEqualTo(14));
    final shown = [
      for (final s in MistakesScreen.sections()) ...s.lessons.map((l) => l.id),
    ];
    expect(shown.toSet(), MistakeLessons.all.map((l) => l.id).toSet());
    expect(shown.length, MistakeLessons.all.length);
    expect(MistakesScreen.mixedQuiz(Random(2)).questions,
        hasLength(MistakesScreen.quizSize));
  });

  test('connecting-word lessons are all shown, in groups', () {
    expect(LinkingLessons.all.length, greaterThanOrEqualTo(12));
    final titles =
        LinkingLessons.all.map((l) => l.title).join(' ').toLowerCase();
    for (final word in [
      'although',
      'since',
      'unless',
      'however',
      'therefore',
      'whereas',
      'due to',
      'instead of',
      'in conclusion',
    ]) {
      expect(titles, contains(word));
    }
    final shown = [
      for (final s in LinkingScreen.sections()) ...s.lessons.map((l) => l.id),
    ];
    expect(shown.toSet(), LinkingLessons.all.map((l) => l.id).toSet());
    expect(shown.length, LinkingLessons.all.length);
    expect(LinkingScreen.mixedQuiz().questions.length, LinkingScreen.quizSize);
  });
}
