import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sollunga/data/grammar_lessons.dart';
import 'package:sollunga/data/question_generator.dart';
import 'package:sollunga/data/speech_check.dart';
import 'package:sollunga/data/word_bank.dart';
import 'package:sollunga/models/game_mode.dart';
import 'package:sollunga/models/topic.dart';
import 'package:sollunga/state/progress_controller.dart';

void main() {
  group('SpeechCheck', () {
    test('reading the exact sentence scores 100, ignoring case and commas', () {
      expect(
        SpeechCheck.sentenceScore(
            "Sorry, I'm busy right now.", 'sorry im busy right now'),
        100,
      );
    });

    test('missing half the words fails, and silence scores 0', () {
      const target = 'Please wait here for five minutes.';
      final half = SpeechCheck.sentenceScore(target, 'please wait');
      expect(half, lessThan(SpeechCheck.passScore));
      expect(SpeechCheck.sentenceScore(target, ''), 0);
    });

    test('a small slip in what the phone heard still counts', () {
      expect(
        SpeechCheck.sentenceScore(
            'My favourite colour is blue.', 'my favorite color is blue'),
        100,
      );
    });

    test('marks which words were missed', () {
      expect(
        SpeechCheck.matchedWords('I like hot tea', 'I like tea'),
        [true, true, false, true],
      );
    });

    test('own sentences may use other forms of the word or phrase', () {
      expect(
          SpeechCheck.usesItem(
              'make a mistake', 'yesterday I made a big mistake at work'),
          isTrue);
      expect(
          SpeechCheck.usesItem(
              'look after', 'she looks after her grandmother every day'),
          isTrue);
      expect(SpeechCheck.usesItem('hungry', 'I am so hungry today'), isTrue);
      expect(
          SpeechCheck.usesItem('hurry', 'we hurried to the station'), isTrue);
    });

    test('saying only the word, or not using it, does not count', () {
      expect(SpeechCheck.usesItem('hungry', 'hungry'), isFalse);
      expect(SpeechCheck.usesItem('hungry', 'I am very tired today'), isFalse);
      expect(SpeechCheck.usesItem('look after', 'look at the sky after rain'),
          isFalse);
    });
  });

  group('More words', () {
    test('the bank has about 1,000 items, with the everyday topics', () {
      expect(WordBank.words.length, greaterThanOrEqualTo(1000));
      for (final t in [Topic.food, Topic.travel, Topic.work, Topic.health]) {
        expect(WordBank.byTopic(t).length, greaterThanOrEqualTo(30),
            reason: t.name);
      }
      expect(WordBank.byTopic(Topic.everyday).length, greaterThanOrEqualTo(50));
      expect(WordBank.byTopic(Topic.phrases).length, greaterThanOrEqualTo(40));
      // Words and phrases for everyday conversation.
      expect(WordBank.byTopic(Topic.daily).length, greaterThanOrEqualTo(90));
      expect(
          WordBank.byTopic(Topic.situations).length, greaterThanOrEqualTo(60));
    });

    test('every item has a unique word and id', () {
      final words = WordBank.words.map((w) => w.word.toLowerCase()).toList();
      expect(words.toSet().length, words.length);
      final ids = WordBank.words.map((w) => w.id).toList();
      expect(ids.toSet().length, ids.length);
    });

    test('every completed example starts with a capital letter', () {
      for (final w in WordBank.words) {
        final text = w.completedExample.replaceFirst(RegExp(r'^"'), '');
        expect(text[0], text[0].toUpperCase(),
            reason: '${w.word}: ${w.completedExample}');
      }
    });

    test('every item has a level label', () {
      for (final w in WordBank.words) {
        expect(w.levelLabel, isNotEmpty);
      }
    });

    test('synonym options never include another right answer', () {
      final generator = QuestionGenerator();
      for (final entry in WordBank.words
          .where((w) => w.suitableModes.contains(GameMode.synonym))) {
        final own =
            {entry.word, ...entry.synonyms}.map((x) => x.toLowerCase()).toSet();
        final q = generator.buildQuestion(GameMode.synonym, entry);
        for (final option in q.options.where((o) => o != q.answer)) {
          expect(own, isNot(contains(option.toLowerCase())),
              reason: '${entry.word}: "$option" is also right');
          // A wrong option that is itself a headword must not share a
          // meaning with this item.
          for (final other in WordBank.words
              .where((o) => o.word.toLowerCase() == option.toLowerCase())) {
            final theirs = {other.word, ...other.synonyms}
                .map((x) => x.toLowerCase())
                .toSet();
            expect(theirs.intersection(own), isEmpty,
                reason: '${entry.word}: "$option" means the same');
          }
        }
      }
    });
  });

  group('Grammar', () {
    test('lessons are well formed', () {
      expect(GrammarLessons.all.length, greaterThanOrEqualTo(10));
      final ids = <String>{};
      for (final lesson in GrammarLessons.all) {
        expect(ids.add(lesson.id), isTrue, reason: lesson.id);
        expect(lesson.rules, isNotEmpty);
        expect(lesson.uses.length, greaterThanOrEqualTo(3), reason: lesson.id);
        expect(lesson.questions.length, greaterThanOrEqualTo(5));
        for (final q in lesson.questions) {
          expect('___'.allMatches(q.prompt).length, 1, reason: q.prompt);
          expect(q.options, contains(q.answer), reason: q.prompt);
          expect(q.options.toSet().length, q.options.length, reason: q.prompt);
        }
      }
    });

    test('the newer lessons teach where to use them', () {
      const ids = [
        'prepositions-place',
        'pronouns',
        'adverbs',
        'some-any-too-enough',
        'agreement',
        'might-could-would',
        'have-to',
        'question-tags',
        'second-conditional',
      ];
      for (final id in ids) {
        final lesson = GrammarLessons.byId(id);
        expect(lesson, isNotNull, reason: id);
        expect(lesson!.uses.length, greaterThanOrEqualTo(3), reason: id);
        expect(lesson.questions.length, 6, reason: id);
      }
    });

    test('lessons go from beginner to advanced', () {
      final levels = GrammarLessons.all.map((l) => l.level).toList();
      expect(levels, List.of(levels)..sort());
    });

    test('grammar keeps the best score, gives XP and resets', () async {
      SharedPreferences.setMockInitialValues({});
      final progress = ProgressController();
      await Future<void>.delayed(Duration.zero);
      final lesson = GrammarLessons.all.first;

      final xp = await progress.recordGrammar(lesson.id, correct: 4, total: 6);
      expect(xp, 40);
      await progress.recordGrammar(lesson.id, correct: 2, total: 6);
      expect(progress.grammarBest(lesson.id), 4);

      final restarted = ProgressController();
      await Future<void>.delayed(Duration.zero);
      expect(restarted.grammarBest(lesson.id), 4);

      await restarted.resetAll();
      expect(restarted.grammarBest(lesson.id), 0);
    });
  });
}
