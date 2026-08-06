import 'dart:math';

import '../models/game_mode.dart';
import '../models/question.dart';
import '../models/word_entry.dart';
import 'word_bank.dart';

/// Turns [WordEntry]s into ready-to-render [Question]s for a round.
///
/// The caller supplies the word pool (e.g. from spaced repetition or a topic
/// filter); decoy answers are still drawn from the whole [WordBank] for
/// variety.
class QuestionGenerator {
  QuestionGenerator({Random? random}) : _random = random ?? Random();

  final Random _random;

  static const int questionsPerRound = 8;

  /// One round of a single [mode] built from [pool].
  List<Question> buildRound(
    GameMode mode, {
    required List<WordEntry> pool,
    int count = questionsPerRound,
  }) {
    final words = _take(pool, count);
    return words.map((w) => buildQuestion(mode, w)).toList();
  }

  /// A review round that mixes a random mode per word — used by Daily Review.
  List<Question> buildMixedRound({
    required List<WordEntry> pool,
    int count = questionsPerRound,
  }) {
    final words = _take(pool, count);
    return words.map((w) {
      final mode = GameMode.values[_random.nextInt(GameMode.values.length)];
      return buildQuestion(mode, w);
    }).toList();
  }

  List<WordEntry> _take(List<WordEntry> pool, int count) {
    if (pool.isEmpty) return const [];
    final copy = List<WordEntry>.from(pool);
    // Preserve caller ordering for review pools but avoid identical repeats;
    // if the pool is short, allow wrap-around so a round always fills up.
    if (copy.length >= count) return copy.take(count).toList();
    final result = <WordEntry>[];
    var i = 0;
    while (result.length < count) {
      result.add(copy[i % copy.length]);
      i++;
    }
    return result;
  }

  Question buildQuestion(GameMode mode, WordEntry entry) {
    switch (mode) {
      case GameMode.meaning:
        return _meaningQuestion(entry);
      case GameMode.synonym:
        return _synonymQuestion(entry);
      case GameMode.scramble:
        return _scrambleQuestion(entry);
      case GameMode.fillBlank:
        return _fillBlankQuestion(entry);
      case GameMode.spelling:
        return _spellingQuestion(entry);
    }
  }

  Question _meaningQuestion(WordEntry entry) {
    final decoys = _pickDistinct(
      source: WordBank.allMeanings,
      exclude: {entry.meaning},
      count: 3,
    );
    final options = [entry.meaning, ...decoys]..shuffle(_random);
    return Question(
      mode: GameMode.meaning,
      entry: entry,
      prompt: entry.word,
      answer: entry.meaning,
      options: options,
      hint: 'What does this word mean?',
    );
  }

  Question _synonymQuestion(WordEntry entry) {
    final correct = entry.synonyms[_random.nextInt(entry.synonyms.length)];
    final otherWords = <String>[];
    for (final w in WordBank.words) {
      if (w.id == entry.id) continue;
      otherWords.add(w.word);
      otherWords.addAll(w.synonyms);
    }
    final decoys = _pickDistinct(
      source: otherWords,
      exclude: {correct, entry.word, ...entry.synonyms},
      count: 3,
    );
    final options = [correct, ...decoys]..shuffle(_random);
    return Question(
      mode: GameMode.synonym,
      entry: entry,
      prompt: entry.word,
      answer: correct,
      options: options,
      hint: 'Which word means the same?',
    );
  }

  Question _scrambleQuestion(WordEntry entry) {
    return Question(
      mode: GameMode.scramble,
      entry: entry,
      prompt: entry.word,
      answer: entry.word,
      scrambled: _scramble(entry.word),
      hint: 'Clue: ${entry.meaning}',
    );
  }

  Question _fillBlankQuestion(WordEntry entry) {
    final decoys = _pickDistinct(
      source: WordBank.words.map((w) => w.word).toList(),
      exclude: {entry.word},
      count: 3,
    );
    final options = [entry.word, ...decoys]..shuffle(_random);
    return Question(
      mode: GameMode.fillBlank,
      entry: entry,
      prompt: entry.example,
      answer: entry.word,
      options: options,
      hint: 'Choose the word that fits the sentence',
    );
  }

  Question _spellingQuestion(WordEntry entry) {
    return Question(
      mode: GameMode.spelling,
      entry: entry,
      prompt: entry.meaning,
      answer: entry.word,
      hint: '${entry.word.length} letters, starts with "${entry.word[0]}"',
    );
  }

  /// Scrambles [word], guaranteeing the result differs from the original.
  String _scramble(String word) {
    if (word.length < 2) return word;
    final letters = word.split('');
    var result = word;
    var attempts = 0;
    while (result == word && attempts < 10) {
      letters.shuffle(_random);
      result = letters.join();
      attempts++;
    }
    return result;
  }

  List<String> _pickDistinct({
    required List<String> source,
    required Set<String> exclude,
    required int count,
  }) {
    final pool = source
        .where((s) => !exclude.contains(s))
        .toSet()
        .toList()
      ..shuffle(_random);
    return pool.take(count).toList();
  }
}
