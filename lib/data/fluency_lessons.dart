// The lessons themselves are in assets/data/fluency_lessons.json.
import '../models/grammar_lesson.dart';

/// Tricks to speak without struggle: word order, ready openers, short
/// sentences, easy words, buying time and Tamil thoughts in English.
class FluencyLessons {
  const FluencyLessons._();

  static List<GrammarLesson> _all = const [];

  /// Every fluency lesson, from beginner to advanced.
  static List<GrammarLesson> get all => _all;

  /// Replaces the list with the lessons in [json], from
  /// `assets/data/fluency_lessons.json`.
  static void load(List<dynamic> json) {
    _all = List.unmodifiable([
      for (final x in json) GrammarLesson.fromJson(x as Map<String, dynamic>),
    ]);
  }
}
