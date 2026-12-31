// Topics found missing when every screen was checked: grammar, mistakes,
// numbers, work, patterns and words for describing people.
import 'package:flutter_test/flutter_test.dart';

import 'package:sollunga/data/grammar_lessons.dart';
import 'package:sollunga/data/mistake_lessons.dart';
import 'package:sollunga/data/number_lessons.dart';
import 'package:sollunga/data/sentence_patterns.dart';
import 'package:sollunga/data/tamil.dart';
import 'package:sollunga/data/word_bank.dart';
import 'package:sollunga/data/work_lessons.dart';

void main() {
  test('the missing lessons are there, with Tamil help', () {
    final ids = {
      for (final l in [
        ...GrammarLessons.all,
        ...MistakeLessons.all,
        ...NumberLessons.all,
        ...WorkLessons.all,
      ])
        l.id: l,
    };
    const added = [
      'as-as',
      'future-plans',
      'zero-conditional',
      'be-able-to',
      'quantifiers',
      'possessive-s',
      'someone-anyone',
      'subject-questions',
      'so-such',
      'adjective-order',
      'prepositions-movement',
      'relative-extra',
      'may-or-might',
      'imperatives',
      'this-that',
      'plural-spelling',
      'frequency-adverbs',
      'already-yet-still',
      'perfect-continuous',
      'no-article',
      'it-subject',
      'want-someone-to',
      'by-until-during',
      'the-more-the-better',
      'each-other',
      'mistake-look-alike',
      'mistake-meaning-pairs',
      'mistake-indian-phrases-2',
      'mistake-punctuation',
      'numbers-fractions',
      'work-interviews',
      'work-customers',
    ];
    for (final id in added) {
      final l = ids[id];
      expect(l, isNotNull, reason: id);
      expect(l!.questions, hasLength(6), reason: id);
      expect(l.examples.length, greaterThanOrEqualTo(6), reason: id);
      expect(Tamil.lesson(id), isNotNull, reason: id);
    }
    final levels = GrammarLessons.all.map((l) => l.level).toList();
    expect(levels, List.of(levels)..sort());
  });

  test('patterns for invitations and introductions, and words for looks', () {
    final patterns = SentencePatterns.all.map((p) => p.id);
    expect(patterns, containsAll(['love-to-but', 'let-me-introduce']));
    for (final w in ['curly', 'bald', 'beard', 'moustache', 'middle-aged']) {
      expect(WordBank.words.any((x) => x.word == w), isTrue, reason: w);
      expect(Tamil.word(w), isNotNull, reason: w);
    }
  });
}
