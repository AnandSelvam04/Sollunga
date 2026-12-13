// The prompts themselves are in assets/data/quick_replies.json.
import '../models/quick_prompt.dart';

/// Everyday things people say to you, to answer out loud straight away.
class QuickReplies {
  const QuickReplies._();

  static List<QuickPrompt> _all = const [];

  /// Every quick-reply prompt.
  static List<QuickPrompt> get all => _all;

  /// Replaces the list with the items in [json], from
  /// `assets/data/quick_replies.json`.
  static void load(List<dynamic> json) {
    _all = List.unmodifiable([
      for (final x in json) QuickPrompt.fromJson(x as Map<String, dynamic>),
    ]);
  }
}
