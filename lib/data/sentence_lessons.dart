// The lessons themselves are in assets/data/sentence_lessons.json.
import '../models/grammar_lesson.dart';

/// Lessons on building a sentence: word order, then positive, negative and
/// question forms in the present, past and future.
class SentenceLessons {
  const SentenceLessons._();

  static List<GrammarLesson> _all = const [];

  /// Every sentence lesson, from word order to changing a sentence.
  static List<GrammarLesson> get all => _all;

  /// Replaces the list with the lessons in [json], from
  /// `assets/data/sentence_lessons.json`.
  static void load(List<dynamic> json) {
    _all = List.unmodifiable([
      for (final x in json) GrammarLesson.fromJson(x as Map<String, dynamic>),
    ]);
  }
}
