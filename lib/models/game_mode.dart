import 'package:flutter/material.dart';

/// The six ways to play. Each one turns the shared word bank into a
/// different kind of challenge.
enum GameMode {
  meaning,
  synonym,
  scramble,
  fillBlank,
  spelling,
  sentence,
}

extension GameModeInfo on GameMode {
  String get title {
    switch (this) {
      case GameMode.meaning:
        return 'Word Match';
      case GameMode.synonym:
        return 'Synonyms';
      case GameMode.scramble:
        return 'Word Scramble';
      case GameMode.fillBlank:
        return 'Fill the Blank';
      case GameMode.spelling:
        return 'Spell It';
      case GameMode.sentence:
        return 'Sentence Builder';
    }
  }

  String get description {
    switch (this) {
      case GameMode.meaning:
        return 'Pick the correct meaning of the word';
      case GameMode.synonym:
        return 'Choose a word that means the same';
      case GameMode.scramble:
        return 'Unscramble the jumbled letters';
      case GameMode.fillBlank:
        return 'Complete the sentence';
      case GameMode.spelling:
        return 'Listen to the word and spell it right';
      case GameMode.sentence:
        return 'Arrange the words into a correct sentence';
    }
  }

  /// The player level at which this mode opens up. Recognition modes come
  /// first; modes where you produce the word yourself unlock as you level up,
  /// the same easy-to-hard path good courses follow.
  int get unlockLevel {
    switch (this) {
      case GameMode.meaning:
      case GameMode.fillBlank:
        return 1;
      case GameMode.synonym:
      case GameMode.scramble:
        return 2;
      case GameMode.sentence:
        return 3;
      case GameMode.spelling:
        return 4;
    }
  }

  bool isUnlockedAt(int level) => level >= unlockLevel;

  IconData get icon {
    switch (this) {
      case GameMode.meaning:
        return Icons.menu_book_rounded;
      case GameMode.synonym:
        return Icons.compare_arrows_rounded;
      case GameMode.scramble:
        return Icons.shuffle_rounded;
      case GameMode.fillBlank:
        return Icons.edit_note_rounded;
      case GameMode.spelling:
        return Icons.spellcheck_rounded;
      case GameMode.sentence:
        return Icons.reorder_rounded;
    }
  }

  List<Color> get gradient {
    switch (this) {
      case GameMode.meaning:
        return const [Color(0xFF6D5EF6), Color(0xFF9C8BFF)];
      case GameMode.synonym:
        return const [Color(0xFF1FB6A6), Color(0xFF52E0C4)];
      case GameMode.scramble:
        return const [Color(0xFFFF8A3D), Color(0xFFFFB26B)];
      case GameMode.fillBlank:
        return const [Color(0xFFEF5DA8), Color(0xFFF89ECB)];
      case GameMode.spelling:
        return const [Color(0xFF3D8BFF), Color(0xFF6BB6FF)];
      case GameMode.sentence:
        return const [Color(0xFF8E44AD), Color(0xFFB57BE0)];
    }
  }
}
