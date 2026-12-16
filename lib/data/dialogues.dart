// Short everyday conversations for listening practice. The
// conversations themselves are in assets/data/dialogues.json.
import '../models/dialogue.dart';

/// Everyday conversations, from beginner to advanced.
class Dialogues {
  Dialogues._();

  static List<Dialogue> _all = const [];

  /// Every conversation, from beginner to advanced.
  static List<Dialogue> get all => _all;

  /// Replaces the list with the items in [json], from
  /// `assets/data/dialogues.json`.
  static void load(List<dynamic> json) {
    _all = List.unmodifiable([
      for (final x in json) Dialogue.fromJson(x as Map<String, dynamic>),
    ]);
  }

  static Dialogue? byId(String id) {
    for (final d in all) {
      if (d.id == id) return d;
    }
    return null;
  }
}
