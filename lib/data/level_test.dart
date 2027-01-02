import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/grammar_lesson.dart';
import 'grammar_lessons.dart';
import 'linking_lessons.dart';
import 'mistake_lessons.dart';
import 'sentence_lessons.dart';
import 'verb_lessons.dart';

/// One question in a level test, with the level and lesson it came from.
class LevelQuestion {
  const LevelQuestion(this.level, this.lesson, this.question);

  final int level;
  final GrammarLesson lesson;
  final GrammarQuestion question;
}

/// The level check (where to start) and the end-of-level tests, built from
/// the questions in the grammar, verb, common-mistake, connecting-word and
/// sentence lessons.
class LevelTest {
  const LevelTest._();

  /// The three levels, by number.
  static const Map<int, String> names = {
    1: 'Beginner',
    2: 'Intermediate',
    3: 'Advanced',
  };

  /// Questions from each level in the level check.
  static const int checkPerLevel = 6;

  /// Right answers out of [checkPerLevel] that show a level is known.
  static const int checkPassMark = 4;

  /// Questions in one end-of-level test.
  static const int testSize = 12;

  /// Right answers out of [testSize] needed to pass a level test.
  static const int testPassMark = 9;

  static const String _kPlaced = 'level_placed';
  static const String _kPassedPrefix = 'level_passed_';

  /// Every lesson whose questions can be used in a test.
  static List<GrammarLesson> get _lessons => [
        ...GrammarLessons.all,
        ...VerbLessons.all,
        ...MistakeLessons.all,
        ...LinkingLessons.all,
        ...SentenceLessons.all,
      ];

  /// The lessons at [level].
  static List<GrammarLesson> lessonsAt(int level) => _lessons
      .where((l) => l.level == level && l.questions.isNotEmpty)
      .toList();

  /// [count] questions from [level], each from a different lesson where
  /// there are enough lessons.
  static List<LevelQuestion> _pick(int level, int count, Random r) {
    final lessons = lessonsAt(level)..shuffle(r);
    final picked = <LevelQuestion>[];
    final used = <GrammarQuestion>{};
    while (picked.length < count && lessons.isNotEmpty) {
      var added = false;
      for (final lesson in lessons) {
        if (picked.length >= count) break;
        final left = lesson.questions.where((q) => !used.contains(q)).toList();
        if (left.isEmpty) continue;
        final q = left[r.nextInt(left.length)];
        used.add(q);
        picked.add(LevelQuestion(level, lesson, q));
        added = true;
      }
      if (!added) break;
    }
    return picked;
  }

  /// The level check: [checkPerLevel] questions from each level, easiest
  /// first.
  static List<LevelQuestion> check([Random? random]) {
    final r = random ?? Random();
    return [for (final level in names.keys) ..._pick(level, checkPerLevel, r)];
  }

  /// The end-of-level test for [level].
  static List<LevelQuestion> levelTest(int level, [Random? random]) {
    final r = random ?? Random();
    return _pick(level, testSize, r)..shuffle(r);
  }

  /// Where to start after the level check, from the right answers at each
  /// level. Each level that is known moves the start up one, until a level
  /// is not known.
  static int placement(Map<int, int> correctByLevel) {
    var start = 1;
    for (final level in names.keys) {
      if ((correctByLevel[level] ?? 0) >= checkPassMark && start < 3) {
        start = level + 1;
      } else {
        break;
      }
    }
    return start;
  }

  /// Whether a level test with [correct] right answers is passed.
  static bool passed(int correct) => correct >= testPassMark;

  /// The level the check suggested, or null before it is taken.
  static int? placed(SharedPreferences prefs) => prefs.getInt(_kPlaced);

  static Future<void> savePlaced(SharedPreferences prefs, int level) =>
      prefs.setInt(_kPlaced, level);

  /// Whether the end-of-level test for [level] has been passed.
  static bool hasPassed(SharedPreferences prefs, int level) =>
      prefs.getBool('$_kPassedPrefix$level') ?? false;

  static Future<void> savePassed(SharedPreferences prefs, int level) =>
      prefs.setBool('$_kPassedPrefix$level', true);

  /// Whether the learner has taken the level check or passed a level test,
  /// so their level is more than a guess.
  static bool isKnown(SharedPreferences prefs) =>
      placed(prefs) != null || highestPassed(prefs) > 0;

  /// The level to work at, from 1 to 3: the one the level check suggested,
  /// or the one after the highest level test passed, whichever is higher.
  static int startLevel(SharedPreferences prefs) =>
      max(placed(prefs) ?? 1, highestPassed(prefs) + 1).clamp(1, 3);

  /// The highest level passed, or 0 when none is.
  static int highestPassed(SharedPreferences prefs) {
    var best = 0;
    for (final level in names.keys) {
      if (hasPassed(prefs, level)) best = level;
    }
    return best;
  }
}
