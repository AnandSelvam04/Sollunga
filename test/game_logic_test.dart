import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sollunga/data/question_generator.dart';
import 'package:sollunga/data/word_bank.dart';
import 'package:sollunga/models/game_mode.dart';
import 'package:sollunga/models/word_entry.dart';
import 'package:sollunga/models/word_memory.dart';
import 'package:sollunga/state/progress_controller.dart';
import 'package:sollunga/state/srs_controller.dart';

void main() {
  group('WordBank', () {
    test('has a healthy amount of content with unique ids', () {
      expect(WordBank.words.length, greaterThanOrEqualTo(60));
      final ids = WordBank.words.map((w) => w.id).toSet();
      expect(ids.length, WordBank.words.length,
          reason: 'word ids must be unique (they key spaced repetition)');
    });

    test('every word has a fillable blank', () {
      for (final w in WordBank.words) {
        expect(w.example.contains('___'), isTrue, reason: w.word);
      }
    });

    test('items that use the synonym mode actually have synonyms', () {
      for (final w in WordBank.words) {
        if (w.suitableModes.contains(GameMode.synonym)) {
          expect(w.synonyms, isNotEmpty, reason: w.word);
        }
      }
    });

    test('collocations carry targeted distractors and a fill answer', () {
      final collocations =
          WordBank.words.where((w) => w.kind == WordKind.collocation);
      expect(collocations, isNotEmpty);
      for (final w in collocations) {
        expect(w.fillAnswer, isNotNull, reason: w.word);
        expect(w.distractors.length, greaterThanOrEqualTo(3), reason: w.word);
        expect(w.completedExample.contains(w.blankAnswer), isTrue,
            reason: w.word);
      }
    });
  });

  group('QuestionGenerator', () {
    final generator = QuestionGenerator(random: Random(42));
    const pool = WordBank.words;

    test('single-mode round keeps the answer among options', () {
      final round = generator.buildRound(GameMode.meaning, pool: pool);
      expect(round.length, QuestionGenerator.questionsPerRound);
      for (final q in round) {
        expect(q.options, contains(q.answer));
        expect(q.options.length, 4);
      }
    });

    test('scramble keeps the same letters as the word', () {
      final round = generator.buildRound(GameMode.scramble, pool: pool);
      for (final q in round) {
        expect(q.answer, q.entry.word);
        final a = q.scrambled.split('')..sort();
        final b = q.entry.word.split('')..sort();
        expect(a, b);
      }
    });

    test('mixed round uses more than one game mode', () {
      final round = generator.buildMixedRound(pool: pool, count: 8);
      expect(round.length, 8);
      final modes = round.map((q) => q.mode).toSet();
      expect(modes.length, greaterThan(1));
    });

    test('a short pool still fills the round via wrap-around', () {
      final round =
          generator.buildRound(GameMode.meaning, pool: pool.take(3).toList());
      expect(round.length, QuestionGenerator.questionsPerRound);
    });

    test('scramble excludes multi-word items like idioms', () {
      final round = generator.buildRound(GameMode.scramble, pool: pool);
      for (final q in round) {
        expect(q.entry.kind, WordKind.word, reason: q.entry.word);
        expect(q.entry.word.contains(' '), isFalse);
      }
    });

    test('sentence builder shuffles the exact words of the answer', () {
      final round = generator.buildRound(GameMode.sentence, pool: pool);
      expect(round, isNotEmpty);
      for (final q in round) {
        expect(q.answer.contains(' '), isTrue, reason: q.answer);
        // Tokens are a permutation of the answer split on spaces.
        final tokensSorted = [...q.tokens]..sort();
        final answerSorted = q.answer.split(' ')..sort();
        expect(tokensSorted, answerSorted, reason: q.answer);
        // Reassembling in the right order matches the answer.
        expect(q.isCorrect(q.answer), isTrue);
      }
    });

    test('collocation fill-in keeps its answer among the options', () {
      final colls =
          WordBank.words.where((w) => w.kind == WordKind.collocation).toList();
      final round = generator.buildRound(GameMode.fillBlank, pool: colls);
      for (final q in round) {
        expect(q.options, contains(q.answer));
        expect(q.answer, q.entry.blankAnswer);
      }
    });
  });

  group('WordMemory (SM-2)', () {
    test('correct answers push the due date further out', () {
      final m = WordMemory(id: 'x');
      final start = DateTime(2026, 1, 1, 8);
      m.review(wasCorrect: true, now: start);
      final firstDue = m.due;
      m.review(wasCorrect: true, now: firstDue);
      expect(m.due.isAfter(firstDue), isTrue);
      expect(m.repetitions, 2);
    });

    test('a wrong answer resets reps and schedules it again soon', () {
      final m = WordMemory(id: 'x', repetitions: 3, intervalDays: 10);
      final now = DateTime(2026, 1, 1, 8);
      m.review(wasCorrect: false, now: now);
      expect(m.repetitions, 0);
      expect(m.due.difference(now).inMinutes, lessThanOrEqualTo(5));
    });

    test('round-trips through json', () {
      final m = WordMemory(id: 'brave', repetitions: 2, ease: 2.6);
      final copy = WordMemory.fromJson(m.toJson());
      expect(copy.id, 'brave');
      expect(copy.repetitions, 2);
      expect(copy.ease, closeTo(2.6, 0.0001));
    });
  });

  group('SrsController', () {
    test('due words come before never-seen words in a review pool', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final srs = SrsController(prefs: prefs);
      await Future<void>.delayed(const Duration(milliseconds: 10));

      // Answer one word wrong so it is overdue and weak.
      final weak = WordBank.words.first;
      await srs.recordResult(weak, correct: false);

      final review = srs.wordsForReview(count: 8);
      expect(review.first.id, weak.id,
          reason: 'the weak, overdue word should lead the review');
    });

    test('dueCount shrinks after a word is answered correctly', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final srs = SrsController(prefs: prefs);
      await Future<void>.delayed(const Duration(milliseconds: 10));

      final before = srs.dueCount();
      await srs.recordResult(WordBank.words.first, correct: true);
      expect(srs.dueCount(), lessThan(before));
    });
  });

  group('ProgressController', () {
    test('level rises as XP accumulates and streak tracks perfect rounds',
        () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final controller = ProgressController(prefs: prefs);

      expect(controller.level, 1);
      await controller.recordRound(
          mode: GameMode.meaning, correct: 8, total: 8);
      expect(controller.xp, 105); // 8*10 + 25 perfect bonus
      expect(controller.level, 2);
      expect(controller.streak, 1);

      await controller.recordRound(
          mode: GameMode.meaning, correct: 5, total: 8);
      expect(controller.streak, 0);
    });

    test('a review round (null mode) still awards XP', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final controller = ProgressController(prefs: prefs);
      final earned =
          await controller.recordRound(correct: 6, total: 8);
      expect(earned, 60);
      expect(controller.xp, 60);
    });
  });
}
