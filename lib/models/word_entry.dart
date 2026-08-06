import 'topic.dart';

/// A single vocabulary item used across the different game modes.
class WordEntry {
  const WordEntry({
    required this.word,
    required this.meaning,
    required this.synonyms,
    required this.example,
    required this.topic,
    this.difficulty = 1,
  });

  /// The English word being taught, e.g. "brave".
  final String word;

  /// A short, learner-friendly definition.
  final String meaning;

  /// A few synonyms used by the synonym game mode.
  final List<String> synonyms;

  /// A sentence with the word replaced by `___` for the fill-in game.
  final String example;

  /// The thematic group this word belongs to.
  final Topic topic;

  /// 1 = easy, 2 = medium, 3 = hard. Drives level progression.
  final int difficulty;

  /// Stable identifier used as the persistence key for spaced repetition.
  String get id => word.toLowerCase();

  /// The example sentence with the blank filled back in.
  String get completedExample => example.replaceAll('___', word);
}
