import 'game_mode.dart';
import 'word_entry.dart';

/// A single ready-to-render challenge produced by the [QuestionGenerator].
///
/// [options] holds the tappable answers for multiple-choice modes. For typed
/// modes (scramble / spelling) it may be empty and [scrambled] is used instead.
class Question {
  const Question({
    required this.mode,
    required this.entry,
    required this.prompt,
    required this.answer,
    this.options = const [],
    this.scrambled = '',
    this.tokens = const [],
    this.hint = '',
  });

  final GameMode mode;
  final WordEntry entry;

  /// The text shown to the player (word, sentence, or clue).
  final String prompt;

  /// The correct answer, compared case-insensitively.
  final String answer;

  /// Multiple-choice options (already shuffled). Empty for typed modes.
  final List<String> options;

  /// Jumbled letters for the scramble mode.
  final String scrambled;

  /// Shuffled words for the sentence-builder mode (a permutation of [answer]
  /// split on spaces).
  final List<String> tokens;

  /// An extra clue shown under the prompt.
  final String hint;

  bool isCorrect(String value) =>
      value.trim().toLowerCase() == answer.trim().toLowerCase();
}
