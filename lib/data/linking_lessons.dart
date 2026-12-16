// The lessons themselves are in assets/data/linking_lessons.json.
import '../models/grammar_lesson.dart';

/// Lessons on connecting words: how to join ideas with because,
/// although, unless, however and the rest.
class LinkingLessons {
  const LinkingLessons._();

  static List<GrammarLesson> _all = const [];

  /// Connecting words, from and and but to although and unless.
  static List<GrammarLesson> get all => _all;

  /// Replaces the list with the lessons in [json], from
  /// `assets/data/linking_lessons.json`.
  static void load(List<dynamic> json) {
    _all = List.unmodifiable([
      for (final x in json) GrammarLesson.fromJson(x as Map<String, dynamic>),
    ]);
  }
}
