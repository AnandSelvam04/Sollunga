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

  /// One round of a single [mode] built from [pool]. Words that don't suit the
  /// mode (e.g. idioms in "Word Scramble") are skipped, and no word appears
  /// twice: a small pool makes a shorter round rather than a repetitive one.
  List<Question> buildRound(
    GameMode mode, {
    required List<WordEntry> pool,
    int count = questionsPerRound,
  }) {
    final suitable = pool.where((w) => w.suitableModes.contains(mode)).toList();
    final words = _take(suitable, count);
    return words.map((w) => buildQuestion(mode, w)).toList();
  }

  /// A review round that mixes a suitable random mode per word — used by
  /// Daily Review. Only modes in [allowedModes] are used (e.g. the ones the
  /// player has unlocked); a word with no allowed mode falls back to
  /// "Word Match", which suits every item.
  List<Question> buildMixedRound({
    required List<WordEntry> pool,
    int count = questionsPerRound,
    Set<GameMode>? allowedModes,
  }) {
    final words = _take(pool, count);
    return words.map((w) {
      var modes = w.suitableModes
          .where((m) => allowedModes == null || allowedModes.contains(m))
          .toList();
      if (modes.isEmpty) modes = [GameMode.meaning];
      final mode = modes[_random.nextInt(modes.length)];
      return buildQuestion(mode, w);
    }).toList();
  }

  /// The first [count] distinct words of [pool], keeping the caller's order
  /// (review pools put the weakest words first).
  List<WordEntry> _take(List<WordEntry> pool, int count) {
    final seen = <String>{};
    final result = <WordEntry>[];
    for (final w in pool) {
      if (result.length >= count) break;
      if (seen.add(w.id)) result.add(w);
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
      case GameMode.sentence:
        return _sentenceQuestion(entry);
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
    // Leave out any item that shares a meaning with this one (it lists this
    // word or one of its synonyms), so no decoy is secretly also correct.
    final own = {entry.word.toLowerCase(), ...entry.synonyms.map(_lower)};
    final otherWords = <String>[];
    // Words of items that share a meaning with this one. Another item may
    // still list one of them as its own synonym, so they are left out too.
    final blocked = <String>{...own};
    for (final w in WordBank.words) {
      if (w.id == entry.id) continue;
      final theirs = {w.word.toLowerCase(), ...w.synonyms.map(_lower)};
      if (theirs.intersection(own).isNotEmpty) {
        blocked.addAll(theirs);
        continue;
      }
      otherWords.add(w.word);
      otherWords.addAll(w.synonyms);
    }
    otherWords.removeWhere((x) => blocked.contains(x.toLowerCase()));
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
    final answer = entry.blankAnswer;
    final decoys = <String>[];

    // Prefer the item's own targeted distractors (used by collocations).
    final targeted = entry.distractors.where((d) => d != answer).toList()
      ..shuffle(_random);
    decoys.addAll(targeted.take(3));

    // Pad first with decoys of the same kind, then any word, so the options
    // stay visually consistent (phrases with phrases, words with words).
    if (decoys.length < 3) {
      decoys.addAll(_pickDistinct(
        source: WordBank.words
            .where((w) => w.kind == entry.kind && w.id != entry.id)
            .map((w) => w.blankAnswer)
            .toList(),
        exclude: {answer, ...decoys},
        count: 3 - decoys.length,
      ));
    }
    if (decoys.length < 3) {
      decoys.addAll(_pickDistinct(
        source: WordBank.words.map((w) => w.blankAnswer).toList(),
        exclude: {answer, ...decoys},
        count: 3 - decoys.length,
      ));
    }

    final options = [answer, ...decoys]..shuffle(_random);
    return Question(
      mode: GameMode.fillBlank,
      entry: entry,
      prompt: entry.example,
      answer: answer,
      options: options,
      hint: entry.kind == WordKind.collocation
          ? 'Which word goes with this one?'
          : 'Choose the word that fits the sentence',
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

  Question _sentenceQuestion(WordEntry entry) {
    final sentence = entry.completedExample;
    final words = sentence.split(' ');
    final shuffled = List<String>.from(words);
    if (words.length > 1) {
      var attempts = 0;
      while (_listEquals(shuffled, words) && attempts < 12) {
        shuffled.shuffle(_random);
        attempts++;
      }
    }
    return Question(
      mode: GameMode.sentence,
      entry: entry,
      prompt: sentence,
      answer: sentence,
      tokens: shuffled,
      hint: 'Meaning: ${entry.meaning}',
    );
  }

  static String _lower(String s) => s.toLowerCase();

  bool _listEquals(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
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
    final pool = source.where((s) => !exclude.contains(s)).toSet().toList()
      ..shuffle(_random);
    return pool.take(count).toList();
  }
}
