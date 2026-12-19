// The lessons themselves are in assets/data/work_lessons.json.
import '../models/grammar_lesson.dart';

/// English for work: phone calls, voice messages, video calls, meetings,
/// presentations and small talk with colleagues.
class WorkLessons {
  const WorkLessons._();

  static List<GrammarLesson> _all = const [];

  /// Every workplace lesson, from beginner to advanced.
  static List<GrammarLesson> get all => _all;

  /// Replaces the list with the lessons in [json], from
  /// `assets/data/work_lessons.json`.
  static void load(List<dynamic> json) {
    _all = List.unmodifiable([
      for (final x in json) GrammarLesson.fromJson(x as Map<String, dynamic>),
    ]);
  }
}
