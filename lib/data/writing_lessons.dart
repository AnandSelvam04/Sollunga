// The lessons themselves are in assets/data/writing_lessons.json.
import '../models/grammar_lesson.dart';

/// Writing practice: messages, emails and short notes, each with tips,
/// a box to write in, a model answer and questions.
class WritingLessons {
  const WritingLessons._();

  static List<GrammarLesson> _all = const [];

  /// Every writing task, from beginner to advanced.
  static List<GrammarLesson> get all => _all;

  /// Replaces the list with the lessons in [json], from
  /// `assets/data/writing_lessons.json`.
  static void load(List<dynamic> json) {
    _all = List.unmodifiable([
      for (final x in json) GrammarLesson.fromJson(x as Map<String, dynamic>),
    ]);
  }
}
