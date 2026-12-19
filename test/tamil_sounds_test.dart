import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:sollunga/data/fluency_lessons.dart';
import 'package:sollunga/data/grammar_lessons.dart';
import 'package:sollunga/data/linking_lessons.dart';
import 'package:sollunga/data/mistake_lessons.dart';
import 'package:sollunga/data/number_lessons.dart';
import 'package:sollunga/data/reading_lessons.dart';
import 'package:sollunga/data/sentence_lessons.dart';
import 'package:sollunga/data/sentence_patterns.dart';
import 'package:sollunga/data/sound_lessons.dart';
import 'package:sollunga/data/talk_topics.dart';
import 'package:sollunga/data/tamil.dart';
import 'package:sollunga/data/verb_lessons.dart';
import 'package:sollunga/data/word_bank.dart';
import 'package:sollunga/data/work_lessons.dart';
import 'package:sollunga/data/writing_lessons.dart';
import 'package:sollunga/models/sound_lesson.dart';
import 'package:sollunga/screens/sounds_screen.dart';

final _tamilLetters = RegExp('[஀-௿]');

void main() {
  group('Tamil meanings', () {
    test('every word has a Tamil meaning written in Tamil', () {
      for (final w in WordBank.words) {
        final ta = Tamil.word(w.word);
        expect(ta, isNotNull, reason: w.word);
        expect(ta!.contains(_tamilLetters), isTrue, reason: w.word);
      }
      expect(Tamil.words.length, WordBank.words.length);
    });

    test('every lesson and pattern has a Tamil explanation', () {
      final ids = [
        for (final l in GrammarLessons.all) l.id,
        for (final l in VerbLessons.all) l.id,
        for (final l in MistakeLessons.all) l.id,
        for (final l in LinkingLessons.all) l.id,
        for (final p in SentencePatterns.all) p.id,
        for (final l in NumberLessons.all) l.id,
        for (final l in ReadingLessons.all) l.id,
        for (final l in WritingLessons.all) l.id,
        for (final t in TalkTopics.all) t.id,
        for (final l in SentenceLessons.all) l.id,
        for (final l in WorkLessons.all) l.id,
        for (final l in FluencyLessons.all) l.id,
      ];
      for (final id in ids) {
        expect(Tamil.lesson(id), isNotNull, reason: id);
      }
      // No Tamil line is left over for a lesson that no longer exists.
      expect(Tamil.lessonIds.toSet(), ids.toSet());
    });
  });

  group('Sounds', () {
    test('lessons are well formed, with Tamil help', () {
      final ids = SoundLessons.all.map((l) => l.id).toList();
      expect(ids.toSet().length, ids.length);
      expect(ids, containsAll(['sound-v-w', 'sound-z-s', 'sound-th-t']));
      for (final l in SoundLessons.all) {
        expect(l.tips.length, greaterThanOrEqualTo(3), reason: l.id);
        expect(l.tamil.contains(_tamilLetters), isTrue, reason: l.id);
        for (final p in l.pairs) {
          expect(p.length, 2, reason: l.id);
          expect(p[0], isNot(p[1]), reason: l.id);
        }
        for (final q in l.questions) {
          expect(q.options, contains(q.answer), reason: '${l.id} ${q.speak}');
        }
      }
    });

    test('rounds have the right number of fair questions and words', () {
      for (final l in SoundLessons.all) {
        final round = l.listenRound(Random(1));
        expect(round.length, l.listenCount, reason: l.id);
        for (final q in round) {
          expect(q.options, contains(q.answer));
          expect(q.speak, q.answer == q.speak ? q.answer : q.speak);
        }
        expect(l.sayRound(Random(2)).length, SoundLesson.roundSize,
            reason: l.id);
      }
      expect(SoundsScreen.mixedRound(Random(3)).length, 10);
    });

    test('the word check needs the word itself, not its partner', () {
      expect(SoundCheck.said('thin', 'Thin.'), isTrue);
      expect(SoundCheck.said('thin', 'tin'), isFalse);
      expect(SoundCheck.said('thank you', 'thank you so much'), isTrue);
      expect(SoundCheck.said('thank you', 'thank'), isFalse);
      expect(SoundCheck.said('vine', ''), isFalse);
    });
  });
}
