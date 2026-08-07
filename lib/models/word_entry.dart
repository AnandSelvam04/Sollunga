import 'game_mode.dart';
import 'topic.dart';

/// What sort of lexical item this is. Multi-word items (idioms, phrasal verbs,
/// collocations) don't suit letter-level games, so each kind declares which
/// [GameMode]s make sense for it.
enum WordKind { word, idiom, phrasalVerb, collocation }

extension WordKindInfo on WordKind {
  Set<GameMode> get suitableModes {
    switch (this) {
      case WordKind.word:
        return const {
          GameMode.meaning,
          GameMode.synonym,
          GameMode.scramble,
          GameMode.fillBlank,
          GameMode.spelling,
          GameMode.sentence,
        };
      case WordKind.idiom:
      case WordKind.phrasalVerb:
        return const {
          GameMode.meaning,
          GameMode.synonym,
          GameMode.fillBlank,
          GameMode.sentence,
        };
      case WordKind.collocation:
        return const {
          GameMode.meaning,
          GameMode.fillBlank,
          GameMode.sentence,
        };
    }
  }

  String get label {
    switch (this) {
      case WordKind.word:
        return 'word';
      case WordKind.idiom:
        return 'idiom';
      case WordKind.phrasalVerb:
        return 'phrasal verb';
      case WordKind.collocation:
        return 'collocation';
    }
  }
}

/// A single vocabulary item used across the different game modes.
class WordEntry {
  const WordEntry({
    required this.word,
    required this.meaning,
    required this.synonyms,
    required this.example,
    required this.topic,
    this.kind = WordKind.word,
    this.difficulty = 1,
    this.fillAnswer,
    this.distractors = const [],
  });

  /// The headword or phrase being taught, e.g. "brave" or "on the fence".
  final String word;

  /// A short, learner-friendly definition.
  final String meaning;

  /// A few synonyms used by the synonym game mode.
  final List<String> synonyms;

  /// A sentence with the blank word replaced by `___` for the fill-in game.
  final String example;

  /// The thematic group this word belongs to.
  final Topic topic;

  /// The lexical kind, which decides the suitable game modes.
  final WordKind kind;

  /// 1 = easy, 2 = medium, 3 = hard. Drives level progression.
  final int difficulty;

  /// The exact token that fills the blank in [example]. Defaults to [word];
  /// collocations override it (e.g. "make" within "make a decision").
  final String? fillAnswer;

  /// Targeted wrong options for the fill-in game (e.g. do / take / have for a
  /// collocation). Falls back to same-kind decoys when empty.
  final List<String> distractors;

  /// Stable identifier used as the persistence key for spaced repetition.
  String get id => word.toLowerCase();

  /// The token expected in the fill-in-the-blank game.
  String get blankAnswer => fillAnswer ?? word;

  /// Game modes appropriate for this item.
  Set<GameMode> get suitableModes => kind.suitableModes;

  /// The example sentence with the blank filled back in.
  String get completedExample => example.replaceAll('___', blankAnswer);
}
