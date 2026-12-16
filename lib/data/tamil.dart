// Tamil meanings for the words, lessons and sentence patterns.
// Written as short, everyday Tamil so learners can check they understood.
// The text itself is in assets/data/tamil.json.

/// Tamil help: a short meaning for each word and a line for each lesson.
class Tamil {
  const Tamil._();

  /// The Tamil meaning of an English word or phrase, if there is one.
  static String? word(String english) => _words[english.toLowerCase()];

  /// The Tamil explanation of a lesson or sentence pattern, by its id.
  static String? lesson(String id) => _lessons[id];

  /// Every word that has a Tamil meaning, lowercased.
  static Iterable<String> get words => _words.keys;

  /// Every lesson or pattern id that has a Tamil explanation.
  static Iterable<String> get lessonIds => _lessons.keys;

  static Map<String, String> _words = const {};

  static Map<String, String> _lessons = const {};

  /// Replaces the Tamil help with what is in [json], from
  /// `assets/data/tamil.json`: a map of words and a map of lesson ids.
  static void load(Map<String, dynamic> json) {
    Map<String, String> read(String key) => Map.unmodifiable({
          for (final e in (json[key] as Map<String, dynamic>).entries)
            e.key: e.value as String,
        });
    _words = read('words');
    _lessons = read('lessons');
  }
}
