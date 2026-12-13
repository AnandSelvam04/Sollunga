import '../models/topic.dart';
import '../models/word_entry.dart';

/// The offline vocabulary used to generate every question. Words are grouped
/// by [Topic] and loosely by difficulty (1 easy → 3 hard) so lessons and
/// levels can scale up. The words live in `assets/data/word_bank.json`,
/// which ships inside the app, so it still works fully offline.
class WordBank {
  const WordBank._();

  static List<WordEntry> _words = const [];

  /// Every item in the word bank, from `assets/data/word_bank.json`.
  static List<WordEntry> get words => _words;

  /// Replaces the word bank with the entries in [json], a list of
  /// [WordEntry.toJson] maps.
  static void load(List<dynamic> json) {
    _words = List.unmodifiable([
      for (final w in json) WordEntry.fromJson(w as Map<String, dynamic>),
    ]);
  }

  /// Every distinct meaning, used as decoy options in the meaning game.
  static List<String> get allMeanings =>
      words.map((w) => w.meaning).toList(growable: false);

  static List<WordEntry> byTopic(Topic topic) =>
      words.where((w) => w.topic == topic).toList(growable: false);

  /// Looks up an entry by its [WordEntry.id]; null if not found.
  static WordEntry? byId(String id) {
    for (final w in words) {
      if (w.id == id) return w;
    }
    return null;
  }
}
