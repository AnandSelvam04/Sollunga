// The lessons themselves are in assets/data/number_lessons.json.
import '../models/grammar_lesson.dart';

/// Lessons on saying numbers, prices, phone numbers, times and dates.
class NumberLessons {
  const NumberLessons._();

  static List<GrammarLesson> _all = const [];

  /// Every numbers lesson, from counting to dates.
  static List<GrammarLesson> get all => _all;

  /// Replaces the list with the lessons in [json], from
  /// `assets/data/number_lessons.json`.
  static void load(List<dynamic> json) {
    _all = List.unmodifiable([
      for (final x in json) GrammarLesson.fromJson(x as Map<String, dynamic>),
    ]);
  }
}
