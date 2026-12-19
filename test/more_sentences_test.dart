// More example sentences in every lesson, and more words, phrases and
// replies across the app.
import 'package:flutter_test/flutter_test.dart';

import 'package:sollunga/data/dialogues.dart';
import 'package:sollunga/data/fluency_lessons.dart';
import 'package:sollunga/data/grammar_lessons.dart';
import 'package:sollunga/data/linking_lessons.dart';
import 'package:sollunga/data/mistake_lessons.dart';
import 'package:sollunga/data/number_lessons.dart';
import 'package:sollunga/data/quick_replies.dart';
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

void main() {
  test('every lesson has at least six example sentences', () {
    final lessons = [
      ...GrammarLessons.all,
      ...VerbLessons.all,
      ...LinkingLessons.all,
      ...MistakeLessons.all,
      ...NumberLessons.all,
      ...ReadingLessons.all,
      ...SentenceLessons.all,
      ...WorkLessons.all,
      ...WritingLessons.all,
      ...FluencyLessons.all,
    ];
    expect(lessons.length, greaterThanOrEqualTo(140));
    for (final l in lessons) {
      expect(l.examples.length, greaterThanOrEqualTo(6), reason: l.id);
      expect(l.examples.toSet().length, l.examples.length, reason: l.id);
    }
  });

  test('speak without struggle has many ready sentences', () {
    final tamil =
        FluencyLessons.all.firstWhere((l) => l.id == 'fluency-tamil-thoughts');
    expect(tamil.examples.length, greaterThanOrEqualTo(20));
    expect(tamil.examples, contains('Saapteengala? → Have you eaten?'));
    final openers =
        FluencyLessons.all.firstWhere((l) => l.id == 'fluency-openers');
    expect(openers.examples.length, greaterThanOrEqualTo(15));
    final buyTime =
        FluencyLessons.all.firstWhere((l) => l.id == 'fluency-buy-time');
    expect(buyTime.examples.length, greaterThanOrEqualTo(15));
  });

  test('patterns, talk topics, replies and sounds have more to practise', () {
    for (final p in SentencePatterns.all) {
      expect(p.examples.length, 5, reason: p.id);
    }
    for (final t in TalkTopics.all) {
      expect(t.phrases.length, greaterThanOrEqualTo(8), reason: t.id);
    }
    expect(QuickReplies.all.length, greaterThanOrEqualTo(55));
    for (final s in SoundLessons.all.where((s) => s.pairs.isNotEmpty)) {
      expect(s.words.length, greaterThanOrEqualTo(12), reason: s.id);
    }
  });

  test('the new everyday words are in the bank with Tamil meanings', () {
    expect(WordBank.words.length, greaterThanOrEqualTo(1850));
    const sample = [
      'coconut',
      'turmeric',
      'scissors',
      'toothbrush',
      'tablet',
      'conductor',
      'waiting list',
      'grandson',
      'withdraw',
      'chores',
      'over the moon',
      'take notes',
      'set off',
      'sustainable',
      'museum',
      'forgive',
      'tearful',
      'earthquake',
    ];
    final words = WordBank.words.map((w) => w.word.toLowerCase()).toSet();
    for (final w in sample) {
      expect(words, contains(w));
      expect(Tamil.word(w), isNotNull, reason: w);
    }
  });

  test('there are more conversations at every level', () {
    expect(Dialogues.all.length, greaterThanOrEqualTo(40));
    for (final level in [1, 2, 3]) {
      expect(Dialogues.all.where((d) => d.level == level).length,
          greaterThanOrEqualTo(12),
          reason: 'level $level');
    }
  });
}
