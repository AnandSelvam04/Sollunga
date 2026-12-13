// The lessons themselves are in assets/data/grammar_lessons.json.
import '../models/grammar_lesson.dart';

/// Short offline grammar lessons, ordered from beginner to advanced.
class GrammarLessons {
  const GrammarLessons._();

  static List<GrammarLesson> _all = const [];

  /// Every grammar lesson, from beginner to advanced.
  static List<GrammarLesson> get all => _all;

  /// Replaces the list with the items in [json], from
  /// `assets/data/grammar_lessons.json`.
  static void load(List<dynamic> json) {
    _all = List.unmodifiable([
      for (final x in json) GrammarLesson.fromJson(x as Map<String, dynamic>),
    ]);
  }

  static GrammarLesson? byId(String id) {
    for (final l in all) {
      if (l.id == id) return l;
    }
    return null;
  }
}
