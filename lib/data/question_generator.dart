import 'dart:math';

import '../models/game_mode.dart';
import '../models/question.dart';
import '../models/word_entry.dart';
import 'word_bank.dart';

/// Turns the [WordBank] into a shuffled list of [Question]s for a round.
class QuestionGenerator {
  QuestionGenerator({Random? random}) : _random = random ?? Random();

  final Random _random;

  static const int questionsPerRound = 8;

  /// Builds one round of questions for [mode], optionally limited to words at
  /// or below [maxDifficulty] so early levels stay approachable.
  List<Question> buildRound(GameMode mode, {int maxDifficulty = 3}) {
    final pool = WordBank.words
        .where((w) => w.difficulty <= maxDifficulty)
        .toList()
      ..shuffle(_random);

    final count = min(questionsPerRound, pool.length);
    return List.generate(count, (i) => _build(mode, pool[i]));
  }

  Question _build(GameMode mode, WordEntry entry) {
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
    // Decoys are words/synonyms from *other* entries.
    final otherWords = <String>[];
    for (final w in WordBank.words) {
      if (w.word == entry.word) continue;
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
    String result = word;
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
