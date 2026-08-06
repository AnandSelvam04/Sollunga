import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sollunga/data/question_generator.dart';
import 'package:sollunga/models/game_mode.dart';
import 'package:sollunga/state/progress_controller.dart';

void main() {
  group('QuestionGenerator', () {
    final generator = QuestionGenerator(random: Random(42));

    test('builds a full round with a valid answer among options', () {
      final round = generator.buildRound(GameMode.meaning);
      expect(round, isNotEmpty);
      for (final q in round) {
        expect(q.options, contains(q.answer));
        expect(q.options.length, 4);
        expect(q.isCorrect(q.answer), isTrue);
      }
    });

    test('scramble answer equals the word and letters are rearranged', () {
      final round = generator.buildRound(GameMode.scramble);
      for (final q in round) {
        expect(q.answer, q.entry.word);
        // Same letters, so sorted characters must match.
        final a = q.scrambled.split('')..sort();
        final b = q.entry.word.split('')..sort();
        expect(a, b);
      }
    });

    test('synonym answer is one of the entry synonyms', () {
      final round = generator.buildRound(GameMode.synonym);
      for (final q in round) {
        expect(q.entry.synonyms, contains(q.answer));
        expect(q.options, contains(q.answer));
      }
    });

    test('respects the max difficulty limit', () {
      final round = generator.buildRound(GameMode.meaning, maxDifficulty: 1);
      for (final q in round) {
        expect(q.entry.difficulty, lessThanOrEqualTo(1));
      }
    });
  });

  group('ProgressController', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('level rises as XP accumulates', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final controller = ProgressController(prefs: prefs);

      expect(controller.level, 1);
      await controller.recordRound(
          mode: GameMode.meaning, correct: 8, total: 8);
      // 8 * 10 + 25 perfect bonus = 105 XP -> level 2.
      expect(controller.xp, 105);
      expect(controller.level, 2);
      expect(controller.streak, 1);
      expect(controller.bestScore(GameMode.meaning), 8);
    });

    test('an imperfect round resets the streak', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final controller = ProgressController(prefs: prefs);

      await controller.recordRound(
          mode: GameMode.meaning, correct: 8, total: 8);
      expect(controller.streak, 1);
      await controller.recordRound(
          mode: GameMode.meaning, correct: 5, total: 8);
      expect(controller.streak, 0);
    });
  });
}
