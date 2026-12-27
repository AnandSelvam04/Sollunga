// The content added to reach B1 and towards B2: more reading, longer
// listening, free speaking feedback, writing, pronunciation, vocabulary
// and level 3 lessons.
import 'package:flutter_test/flutter_test.dart';

import 'package:sollunga/data/dialogues.dart';
import 'package:sollunga/data/fluency_lessons.dart';
import 'package:sollunga/data/mistake_lessons.dart';
import 'package:sollunga/data/reading_lessons.dart';
import 'package:sollunga/data/sound_lessons.dart';
import 'package:sollunga/data/speaking_feedback.dart';
import 'package:sollunga/data/talk_topics.dart';
import 'package:sollunga/data/tamil.dart';
import 'package:sollunga/data/verb_lessons.dart';
import 'package:sollunga/data/word_bank.dart';
import 'package:sollunga/data/writing_lessons.dart';
import 'package:sollunga/models/topic.dart';

void main() {
  test('reading has more passages, and longer ones at level 3', () {
    expect(ReadingLessons.all.length, greaterThanOrEqualTo(34));
    final long = ReadingLessons.all.where(
        (l) => l.level == 3 && l.passage.join(' ').split(' ').length >= 150);
    expect(long.length, greaterThanOrEqualTo(6));
    for (final l in ReadingLessons.all) {
      expect(Tamil.lesson(l.id), isNotNull, reason: l.id);
    }
  });

  test('listening has longer talks', () {
    final long = Dialogues.all.where((d) => d.lines.length >= 12).toList();
    expect(long.length, greaterThanOrEqualTo(10));
    for (final d in long) {
      expect(d.questions.length, greaterThanOrEqualTo(5), reason: d.id);
    }
  });

  test('writing and speaking have more tasks and topics', () {
    expect(WritingLessons.all.length, greaterThanOrEqualTo(20));
    expect(TalkTopics.all.length, greaterThanOrEqualTo(26));
  });

  test('pronunciation covers sounds Tamil speakers find hard', () {
    final ids = SoundLessons.all.map((s) => s.id).toSet();
    expect(
        ids,
        containsAll([
          'sound-o-oa',
          'sound-endings',
          'sound-z-j',
          'sound-linked',
          'sound-weak-forms',
          'sound-stress-shift',
        ]));
  });

  test('vocabulary has B2 words and word families', () {
    expect(WordBank.words.length, greaterThanOrEqualTo(2180));
    final stronger = WordBank.byTopic(Topic.stronger);
    expect(stronger.length, greaterThanOrEqualTo(280));
    for (final w in stronger) {
      expect(Tamil.word(w.word), isNotNull, reason: w.word);
    }
    final families = WordBank.byTopic(Topic.wordFamilies);
    expect(families.length, greaterThanOrEqualTo(40));
    final decision = families.firstWhere((w) => w.word == 'decision (noun)');
    expect(decision.fillAnswer, 'decision');
    expect(decision.distractors, contains('decide'));
  });

  test('level 3 has more lessons', () {
    final ids = [
      ...VerbLessons.all,
      ...MistakeLessons.all,
      ...FluencyLessons.all,
    ].where((l) => l.level == 3).map((l) => l.id);
    expect(
        ids,
        containsAll([
          'verb-future-in-past',
          'verb-advanced-patterns',
          'mistake-advanced-verbs',
          'mistake-advanced-words',
          'fluency-hedging',
          'fluency-discussion',
        ]));
  });

  test('free talk feedback finds connecting and repeated words', () {
    const said = 'First I went to the market and then I bought very very '
        'nice vegetables. The thing is the vegetables were very cheap, '
        'because it was very late.';
    final linkers = SpeakingFeedback.connectorsUsed(said);
    expect(linkers, containsAll(['first', 'then', 'the thing is', 'because']));
    expect(SpeakingFeedback.repeated(said), contains('very'));
  });
}
