// The lessons themselves are in assets/data/reading_lessons.json.
import '../models/grammar_lesson.dart';

/// Short texts to read, like notices, messages and stories, each with
/// questions about what it says.
class ReadingLessons {
  const ReadingLessons._();

  static List<GrammarLesson> _all = const [];

  /// Every reading text, from beginner to advanced.
  static List<GrammarLesson> get all => _all;

  /// Replaces the list with the lessons in [json], from
  /// `assets/data/reading_lessons.json`.
  static void load(List<dynamic> json) {
    _all = List.unmodifiable([
      for (final x in json) GrammarLesson.fromJson(x as Map<String, dynamic>),
    ]);
  }
}
