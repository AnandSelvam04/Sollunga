// The last lessons added after the full-course check: short replies, words
// with fixed prepositions, should have / must have, and sentence tone.
import 'package:flutter_test/flutter_test.dart';

import 'package:sollunga/data/grammar_lessons.dart';
import 'package:sollunga/data/sound_lessons.dart';
import 'package:sollunga/data/tamil.dart';

void main() {
  test('the three new grammar lessons are there, with Tamil help', () {
    for (final id in ['short-answers', 'word-prepositions', 'should-have']) {
      final lesson = GrammarLessons.byId(id);
      expect(lesson, isNotNull, reason: id);
      expect(lesson!.questions.length, 6, reason: id);
      expect(lesson.uses.length, greaterThanOrEqualTo(3), reason: id);
      expect(Tamil.lesson(id), isNotNull, reason: id);
    }
  });

  test('the sentence tone lesson teaches stress, tone and joining', () {
    final lesson =
        SoundLessons.all.firstWhere((l) => l.id == 'sound-sentence-tone');
    final tips = lesson.tips.join(' ').toLowerCase();
    for (final word in ['stress', 'goes up', 'goes down', 'join']) {
      expect(tips, contains(word));
    }
    expect(lesson.questions.length, greaterThanOrEqualTo(8));
    expect(lesson.words.length, greaterThanOrEqualTo(8));
  });
}
