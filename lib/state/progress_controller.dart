import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/game_mode.dart';

/// Holds the player's persistent progress — XP, level, streak and per-mode
/// best scores — and saves it with [SharedPreferences].
class ProgressController extends ChangeNotifier {
  ProgressController({SharedPreferences? prefs}) : _prefs = prefs {
    _load();
  }

  SharedPreferences? _prefs;

  static const _kXp = 'xp';
  static const _kStreak = 'streak';
  static const _kBestPrefix = 'best_';

  int _xp = 0;
  int _streak = 0;
  final Map<GameMode, int> _bestScores = {};
  bool _ready = false;

  bool get isReady => _ready;
  int get xp => _xp;
  int get streak => _streak;

  /// XP needed for each additional level grows a little each time.
  static int xpForLevel(int level) => 100 + (level - 1) * 50;

  int get level {
    var lvl = 1;
    var remaining = _xp;
    while (remaining >= xpForLevel(lvl)) {
      remaining -= xpForLevel(lvl);
      lvl++;
    }
    return lvl;
  }

  /// XP accumulated within the current level.
  int get xpIntoLevel {
    var lvl = 1;
    var remaining = _xp;
    while (remaining >= xpForLevel(lvl)) {
      remaining -= xpForLevel(lvl);
      lvl++;
    }
    return remaining;
  }

  int get xpForNextLevel => xpForLevel(level);

  double get levelProgress =>
      xpForNextLevel == 0 ? 0 : xpIntoLevel / xpForNextLevel;

  /// How many words the player can face — unlocks harder words with level.
  int get unlockedDifficulty {
    if (level >= 6) return 3;
    if (level >= 3) return 2;
    return 1;
  }

  int bestScore(GameMode mode) => _bestScores[mode] ?? 0;

  Future<void> _load() async {
    _prefs ??= await SharedPreferences.getInstance();
    _xp = _prefs!.getInt(_kXp) ?? 0;
    _streak = _prefs!.getInt(_kStreak) ?? 0;
    for (final mode in GameMode.values) {
      _bestScores[mode] = _prefs!.getInt('$_kBestPrefix${mode.name}') ?? 0;
    }
    _ready = true;
    notifyListeners();
  }

  /// Records the result of a finished round and returns the XP earned.
  ///
  /// Pass [mode] for a single-mode game to track its best score; leave it null
  /// for a mixed Daily Review round (XP and streak still apply).
  Future<int> recordRound({
    GameMode? mode,
    required int correct,
    required int total,
  }) async {
    _prefs ??= await SharedPreferences.getInstance();

    final earned = correct * 10 + (correct == total ? 25 : 0);
    _xp += earned;

    if (correct == total && total > 0) {
      _streak += 1;
    } else {
      _streak = 0;
    }

    if (mode != null && correct > bestScore(mode)) {
      _bestScores[mode] = correct;
      await _prefs!.setInt('$_kBestPrefix${mode.name}', correct);
    }

    await _prefs!.setInt(_kXp, _xp);
    await _prefs!.setInt(_kStreak, _streak);
    notifyListeners();
    return earned;
  }

  Future<void> resetAll() async {
    _prefs ??= await SharedPreferences.getInstance();
    _xp = 0;
    _streak = 0;
    for (final mode in GameMode.values) {
      _bestScores[mode] = 0;
      await _prefs!.remove('$_kBestPrefix${mode.name}');
    }
    await _prefs!.remove(_kXp);
    await _prefs!.remove(_kStreak);
    notifyListeners();
  }
}
