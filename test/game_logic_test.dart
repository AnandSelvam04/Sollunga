import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sollunga/data/question_generator.dart';
import 'package:sollunga/data/word_bank.dart';
import 'package:sollunga/models/game_mode.dart';
import 'package:sollunga/models/topic.dart';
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

    test('every word has exactly one fillable blank', () {
      for (final w in WordBank.words) {
        expect('___'.allMatches(w.example).length, 1, reason: w.word);
      }
    });

    test('every topic has enough items for a full round', () {
      for (final topic in Topic.values) {
        expect(WordBank.byTopic(topic).length,
            greaterThanOrEqualTo(QuestionGenerator.questionsPerRound),
            reason: topic.name);
      }
    });

    test('single words are spellable: lowercase letters only', () {
      for (final w in WordBank.words.where((w) => w.kind == WordKind.word)) {
        expect(RegExp(r'^[a-z]+$').hasMatch(w.word), isTrue, reason: w.word);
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

    test('a short pool makes a shorter round instead of repeating words', () {
      final round =
          generator.buildRound(GameMode.meaning, pool: pool.take(3).toList());
      expect(round.length, 3);
      expect(round.map((q) => q.entry.id).toSet().length, 3);
    });

    test('no game mode ever repeats a word within a round', () {
      for (final mode in GameMode.values) {
        final round = generator.buildRound(mode, pool: pool);
        final ids = round.map((q) => q.entry.id).toList();
        expect(ids.toSet().length, ids.length, reason: mode.name);
      }
      // Duplicates in the pool itself are dropped too.
      final doubled = [...pool.take(4), ...pool.take(4)];
      final round = generator.buildMixedRound(pool: doubled);
      expect(round.length, 4);
    });

    test('mixed review only uses the modes it is allowed', () {
      const allowed = {GameMode.meaning, GameMode.fillBlank};
      final round = generator.buildMixedRound(
          pool: pool, count: 8, allowedModes: allowed);
      expect(round.length, 8);
      for (final q in round) {
        expect(allowed, contains(q.mode));
      }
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

    test('a mode-filtered review pool gives 8 distinct playable words',
        () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final srs = SrsController(prefs: prefs);
      await Future<void>.delayed(const Duration(milliseconds: 10));

      // Before the fix, Word Scramble at level 1 could repeat words because
      // the 8-word pool was picked before idioms etc. were filtered out.
      for (final mode in GameMode.values) {
        final pool = srs.wordsForReview(count: 8, maxDifficulty: 3, mode: mode);
        expect(pool.length, 8, reason: mode.name);
        expect(pool.every((w) => w.suitableModes.contains(mode)), isTrue,
            reason: mode.name);
        final round =
            QuestionGenerator(random: Random(1)).buildRound(mode, pool: pool);
        expect(round.length, 8, reason: mode.name);
        expect(round.map((q) => q.entry.id).toSet().length, 8,
            reason: mode.name);
      }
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
      expect(controller.perfectStreak, 1);

      await controller.recordRound(
          mode: GameMode.meaning, correct: 5, total: 8);
      expect(controller.perfectStreak, 0);
    });

    test('day streak grows on consecutive days and breaks after a gap',
        () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      var now = DateTime(2026, 12, 1, 20);
      final c = ProgressController(prefs: prefs, clock: () => now);
      await Future<void>.delayed(Duration.zero);

      expect(c.dayStreak, 0);
      await c.recordRound(correct: 3, total: 8);
      expect(c.dayStreak, 1);

      // Two rounds on one day still count once.
      await c.recordRound(correct: 3, total: 8);
      expect(c.dayStreak, 1);

      now = DateTime(2026, 12, 2, 7);
      // Not played yet today, but the streak is still alive until midnight.
      expect(c.dayStreak, 1);
      expect(c.playedToday, isFalse);
      await c.recordRound(correct: 3, total: 8);
      expect(c.dayStreak, 2);
      expect(c.bestDayStreak, 2);

      // Skipping a whole day breaks it.
      now = DateTime(2026, 12, 4, 9);
      expect(c.dayStreak, 0);
      await c.recordRound(correct: 3, total: 8);
      expect(c.dayStreak, 1);
      expect(c.bestDayStreak, 2);
    });

    test('daily goal fills with today\'s XP and resets the next day', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      var now = DateTime(2026, 12, 1, 10);
      final c = ProgressController(prefs: prefs, clock: () => now);
      await Future<void>.delayed(Duration.zero);

      await c.recordRound(correct: 3, total: 8); // 30 XP
      expect(c.todayXp, 30);
      expect(c.dailyGoalMet, isFalse);
      await c.recordRound(correct: 2, total: 8); // 20 XP
      expect(c.dailyGoalMet, isTrue);

      now = DateTime(2026, 12, 2, 10);
      expect(c.todayXp, 0);
      expect(c.dailyGoalMet, isFalse);
    });

    test('streak and goal survive an app restart', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final now = DateTime(2026, 12, 1, 10);
      final first = ProgressController(prefs: prefs, clock: () => now);
      await Future<void>.delayed(Duration.zero);
      await first.recordRound(correct: 8, total: 8);

      final second = ProgressController(prefs: prefs, clock: () => now);
      await Future<void>.delayed(Duration.zero);
      expect(second.dayStreak, 1);
      expect(second.todayXp, 105);
      expect(second.perfectStreak, 1);
    });

    test('game modes unlock as the player levels up', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final c = ProgressController(prefs: prefs);
      await Future<void>.delayed(Duration.zero);

      expect(c.level, 1);
      expect(c.unlockedModes, {GameMode.meaning, GameMode.fillBlank});
      expect(c.isModeUnlocked(GameMode.spelling), isFalse);

      // 105 XP -> level 2.
      await c.recordRound(correct: 8, total: 8);
      expect(c.isModeUnlocked(GameMode.synonym), isTrue);
      expect(c.isModeUnlocked(GameMode.scramble), isTrue);
      expect(c.isModeUnlocked(GameMode.sentence), isFalse);

      // Every mode opens by level 4.
      for (final mode in GameMode.values) {
        expect(mode.isUnlockedAt(4), isTrue, reason: mode.name);
      }
    });

    test('a review round (null mode) still awards XP', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final controller = ProgressController(prefs: prefs);
      final earned = await controller.recordRound(correct: 6, total: 8);
      expect(earned, 60);
      expect(controller.xp, 60);
    });
  });
}
