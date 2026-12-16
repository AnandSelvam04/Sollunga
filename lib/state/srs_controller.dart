import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/word_bank.dart';
import '../models/game_mode.dart';
import '../models/topic.dart';
import '../models/word_entry.dart';
import '../models/word_memory.dart';

/// Owns every word's spaced-repetition [WordMemory], decides which words are
/// due, and persists the schedule with [SharedPreferences].
class SrsController extends ChangeNotifier {
  SrsController({SharedPreferences? prefs}) : _prefs = prefs {
    _load();
  }

  SharedPreferences? _prefs;
  static const _kKey = 'srs_memories_v1';

  final Map<String, WordMemory> _memories = {};
  bool _ready = false;

  bool get isReady => _ready;

  WordMemory memoryFor(String id) =>
      _memories[id] ?? WordMemory(id: id, due: DateTime(2000));

  double masteryFor(String id) => _memories[id]?.mastery ?? 0;

  /// Words whose schedule has come due (or that have never been seen).
  int dueCount({DateTime? now}) {
    final at = now ?? DateTime.now();
    var count = 0;
    for (final w in WordBank.words) {
      final m = _memories[w.id];
      if (m == null || m.isDue(at)) count++;
    }
    return count;
  }

  /// How many distinct words the learner has answered at least once.
  int get learnedCount =>
      _memories.values.where((m) => m.correct > 0 || m.wrong > 0).length;

  int get masteredCount =>
      _memories.values.where((m) => m.repetitions >= 3).length;

  /// A word counts as tricky once it has been missed and isn't mastered
  /// again yet.
  static bool isTricky(WordMemory m) => m.wrong > 0 && m.repetitions < 3;

  /// The words the learner misses most: most misses first, then the
  /// hardest (lowest ease), then the most recently seen.
  List<WordEntry> trickyWords({int limit = 30}) {
    final byId = {for (final w in WordBank.words) w.id: w};
    final tricky = _memories.values
        .where((m) => isTricky(m) && byId.containsKey(m.id))
        .toList()
      ..sort((a, b) {
        final byWrong = b.wrong.compareTo(a.wrong);
        if (byWrong != 0) return byWrong;
        final byEase = a.ease.compareTo(b.ease);
        if (byEase != 0) return byEase;
        return b.lastSeen.compareTo(a.lastSeen);
      });
    return [for (final m in tricky.take(limit)) byId[m.id]!];
  }

  int get trickyCount => _memories.values.where(isTricky).length;

  /// Builds the pool for a review session: overdue words first (weakest at the
  /// front), then brand-new words, padded with the least-recently-seen words.
  ///
  /// Pass [mode] to keep only items that suit that game, so a single-mode
  /// round gets [count] distinct, playable words.
  List<WordEntry> wordsForReview({
    int count = 8,
    int maxDifficulty = 3,
    Topic? topic,
    GameMode? mode,
  }) {
    final now = DateTime.now();
    final pool = WordBank.words
        .where((w) => w.difficulty <= maxDifficulty)
        .where((w) => topic == null || w.topic == topic)
        .where((w) => mode == null || w.suitableModes.contains(mode))
        .toList();

    final due = <WordEntry>[];
    final fresh = <WordEntry>[];
    final later = <WordEntry>[];

    for (final w in pool) {
      final m = _memories[w.id];
      if (m == null) {
        fresh.add(w);
      } else if (m.isDue(now)) {
        due.add(w);
      } else {
        later.add(w);
      }
    }

    // Weakest (lowest mastery, most overdue) due words first.
    due.sort((a, b) {
      final ma = _memories[a.id]!;
      final mb = _memories[b.id]!;
      final byMastery = ma.mastery.compareTo(mb.mastery);
      if (byMastery != 0) return byMastery;
      return ma.due.compareTo(mb.due);
    });
    later.sort((a, b) => _memories[a.id]!.due.compareTo(_memories[b.id]!.due));
    fresh.shuffle();

    final ordered = <WordEntry>[...due, ...fresh, ...later];
    return ordered.take(count).toList();
  }

  Future<void> recordResult(WordEntry entry, {required bool correct}) async {
    _prefs ??= await SharedPreferences.getInstance();
    final memory = _memories.putIfAbsent(
      entry.id,
      () => WordMemory(id: entry.id, due: DateTime.now()),
    );
    memory.review(wasCorrect: correct);
    await _save();
    notifyListeners();
  }

  /// Reads the saved review history again, for example after a backup was
  /// restored.
  Future<void> reload() async {
    _memories.clear();
    await _load();
  }

  Future<void> _load() async {
    _prefs ??= await SharedPreferences.getInstance();
    final raw = _prefs!.getString(_kKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        decoded.forEach((key, value) {
          _memories[key] = WordMemory.fromJson(value as Map<String, dynamic>);
        });
      } catch (_) {
        // Corrupt data — start fresh rather than crash.
        _memories.clear();
      }
    }
    _ready = true;
    notifyListeners();
  }

  Future<void> _save() async {
    _prefs ??= await SharedPreferences.getInstance();
    final map = _memories.map((k, v) => MapEntry(k, v.toJson()));
    await _prefs!.setString(_kKey, jsonEncode(map));
  }

  Future<void> resetAll() async {
    _prefs ??= await SharedPreferences.getInstance();
    _memories.clear();
    await _prefs!.remove(_kKey);
    notifyListeners();
  }
}
