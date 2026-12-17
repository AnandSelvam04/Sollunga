import 'game_mode.dart';
import 'topic.dart';

/// What sort of lexical item this is. Multi-word items (idioms, phrasal verbs,
/// collocations) don't suit letter-level games, so each kind declares which
/// [GameMode]s make sense for it.
enum WordKind { word, phrase, idiom, phrasalVerb, collocation }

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
      case WordKind.phrase:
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
      case WordKind.phrase:
        return 'phrase';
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

  /// Reads an entry from the word bank's JSON. Fields left out take their
  /// defaults, so the file stays short.
  factory WordEntry.fromJson(Map<String, dynamic> json) => WordEntry(
        word: json['word'] as String,
        meaning: json['meaning'] as String,
        synonyms: _strings(json['synonyms']),
        example: json['example'] as String,
        topic: Topic.values.byName(json['topic'] as String),
        kind: json['kind'] == null
            ? WordKind.word
            : WordKind.values.byName(json['kind'] as String),
        difficulty: (json['difficulty'] as num?)?.toInt() ?? 1,
        fillAnswer: json['fillAnswer'] as String?,
        distractors: _strings(json['distractors']),
      );

  /// The entry as JSON, leaving out fields that have their default value.
  Map<String, dynamic> toJson() => {
        'word': word,
        'meaning': meaning,
        'synonyms': synonyms,
        'example': example,
        'topic': topic.name,
        if (kind != WordKind.word) 'kind': kind.name,
        if (difficulty != 1) 'difficulty': difficulty,
        if (fillAnswer != null) 'fillAnswer': fillAnswer,
        if (distractors.isNotEmpty) 'distractors': distractors,
      };

  /// Stable identifier used as the persistence key for spaced repetition.
  String get id => word.toLowerCase();

  /// The token expected in the fill-in-the-blank game.
  String get blankAnswer => fillAnswer ?? word;

  /// The game modes that work for this item. Beginner words like colours and
  /// numbers have no synonyms, so they leave out the synonym game.
  Set<GameMode> get suitableModes => synonyms.isEmpty
      ? kind.suitableModes.difference(const {GameMode.synonym})
      : kind.suitableModes;

  /// The example sentence with the blank filled back in. When the blank
  /// starts a sentence (or a quoted line), the answer gets a capital letter.
  String get completedExample {
    final at = example.indexOf('___');
    if (at < 0) return example;
    final before = example.substring(0, at);
    final startsSentence =
        before.trim().isEmpty || RegExp(r'([.!?]\s+|"\s*)$').hasMatch(before);
    final answer = blankAnswer;
    final filled = startsSentence && answer.isNotEmpty
        ? answer[0].toUpperCase() + answer.substring(1)
        : answer;
    return example.replaceFirst('___', filled);
  }

  /// A learner-friendly level name for [difficulty].
  String get levelLabel {
    switch (difficulty) {
      case 1:
        return 'Beginner (A1–A2)';
      case 2:
        return 'Intermediate (B1–B2)';
      default:
        return 'Advanced (C1–C2)';
    }
  }
}

List<String> _strings(Object? json) =>
    [for (final s in (json as List? ?? const [])) s as String];
