// The verb lessons themselves are in assets/data/verb_lessons.json.
import '../models/grammar_lesson.dart';

/// Lessons on choosing the right verb: which tense fits the time you
/// mean, and verbs that are easy to mix up.
class VerbLessons {
  const VerbLessons._();

  static List<GrammarLesson> _helpers = const [];

  /// Helping verbs: is, was, have, had, has been and the rest.
  static List<GrammarLesson> get helpers => _helpers;

  static List<GrammarLesson> _modals = const [];

  /// Can, could, will, would, shall, should and let: every use.
  static List<GrammarLesson> get modals => _modals;

  static List<GrammarLesson> _tenses = const [];

  /// Which tense or verb form to use.
  static List<GrammarLesson> get tenses => _tenses;

  static List<GrammarLesson> _pairs = const [];

  /// Verbs that are easy to mix up, like make and do.
  static List<GrammarLesson> get pairs => _pairs;

  static List<GrammarLesson> _phrasal = const [];

  /// Phrasal verbs, like turn off and give up.
  static List<GrammarLesson> get phrasal => _phrasal;

  static List<GrammarLesson> get all =>
      [...helpers, ...modals, ...tenses, ...pairs, ...phrasal];

  /// Replaces the lessons with those in [json], from
  /// `assets/data/verb_lessons.json`.
  static void load(Map<String, dynamic> json) {
    List<GrammarLesson> read(String key) => List.unmodifiable([
          for (final x in json[key] as List)
            GrammarLesson.fromJson(x as Map<String, dynamic>),
        ]);
    _helpers = read('helpers');
    _modals = read('modals');
    _tenses = read('tenses');
    _pairs = read('pairs');
    _phrasal = read('phrasal');
  }
}
