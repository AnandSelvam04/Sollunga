// The lessons themselves are in assets/data/mistake_lessons.json.
import '../models/grammar_lesson.dart';

/// Lessons on the small mistakes learners make most, with what to say
/// instead.
class MistakeLessons {
  const MistakeLessons._();

  static List<GrammarLesson> _all = const [];

  /// Common mistakes, each with what to say instead.
  static List<GrammarLesson> get all => _all;

  /// Replaces the list with the lessons in [json], from
  /// `assets/data/mistake_lessons.json`.
  static void load(List<dynamic> json) {
    _all = List.unmodifiable([
      for (final x in json) GrammarLesson.fromJson(x as Map<String, dynamic>),
    ]);
  }
}
