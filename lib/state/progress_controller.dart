import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/weekly_challenge.dart';
import '../models/game_mode.dart';

/// Holds the player's persistent progress — XP, level, the daily streak and
/// goal, perfect-round combo and per-mode best scores — and saves it with
/// [SharedPreferences].
class ProgressController extends ChangeNotifier {
  ProgressController({
    SharedPreferences? prefs,
    DateTime Function()? clock,
  })  : _prefs = prefs,
        _clock = clock ?? DateTime.now {
    _load();
  }

  SharedPreferences? _prefs;
  final DateTime Function() _clock;

  static const _kXp = 'xp';
  // Kept as 'streak' so existing installs keep their perfect-round count.
  static const _kPerfectStreak = 'streak';
  static const _kDayStreak = 'day_streak';
  static const _kBestDayStreak = 'best_day_streak';
  static const _kLastActiveDay = 'last_active_day';
  static const _kTodayXp = 'today_xp';
  static const _kTodayXpDay = 'today_xp_day';
  static const _kBestPrefix = 'best_';
  static const _kGrammarPrefix = 'grammar_best_';
  static const _kListenPrefix = 'listen_best_';
  static const _kPatternPrefix = 'pattern_best_';
  static const _kFreezeWeek = 'streak_freeze_week';
  static const _kDailyGoal = 'daily_goal';
  static const _kXpHistory = 'xp_history';
  static const _kFrozenDay = 'streak_frozen_day';
  static const _kSpeedBest = 'speed_best';
  static const _kStoryPrefix = 'story_done_';
  static const _kChallengesDone = 'weekly_challenges_done';

  /// Streak freezes given each week (Monday to Sunday). One is used by
  /// itself when a single day is missed, so the day streak carries on.
  static const int freezesPerWeek = 1;

  /// XP to earn each day to meet the daily goal, unless the learner picks
  /// another (about one good round).
  static const int defaultDailyGoal = 50;

  /// The daily goals the learner can pick from.
  static const List<int> dailyGoalChoices = [20, 50, 100];

  /// Days of XP kept for the chart on the Progress tab.
  static const int historyDays = 14;

  int _xp = 0;
  int _perfectStreak = 0;
  int _dayStreak = 0;
  int _bestDayStreak = 0;
  String? _lastActiveDay;
  int _todayXp = 0;
  String? _todayXpDay;
  int _dailyGoal = defaultDailyGoal;
  Map<String, int> _xpHistory = {}; // day key -> XP earned that day
  int _speedBest = 0;
  final Map<String, String> _storyDone = {}; // chapter id -> day finished
  Set<String> _challengesDone = {}; // week keys whose challenge was met
  String? _freezeWeek; // the week whose freeze was used
  String? _frozenDay; // the last day a freeze covered
  final Map<GameMode, int> _bestScores = {};
  final Map<String, int> _grammarBest = {};
  final Map<String, int> _listenBest = {};
  final Map<String, int> _patternBest = {};
  bool _ready = false;

  bool get isReady => _ready;
  int get xp => _xp;

  /// Perfect rounds in a row; one mistake resets it.
  int get perfectStreak => _perfectStreak;

  /// Days in a row with at least one finished round. It still shows
  /// yesterday's count today (you have until midnight to keep it going) and
  /// drops to 0 once a whole day is missed.
  ///
  /// If exactly one day was missed and this week's streak freeze is unused,
  /// the streak still counts: the freeze covers the missed day.
  int get dayStreak {
    final last = _lastActiveDay;
    if (last == null) return 0;
    final today = _clock();
    if (last == dayKey(today) ||
        last == dayKey(today.subtract(const Duration(days: 1))) ||
        _freezeCanCover(today)) {
      return _dayStreak;
    }
    return 0;
  }

  /// The Monday that starts the week of [t], as a [dayKey].
  static String weekKey(DateTime t) =>
      dayKey(DateTime(t.year, t.month, t.day - (t.weekday - 1)));

  /// Streak freezes left this week: 1, or 0 once this week's is used.
  int get freezesLeft => _freezeWeek == weekKey(_clock()) ? 0 : freezesPerWeek;

  /// The last day a streak freeze covered, or null if none has been used.
  String? get frozenDay => _frozenDay;

  /// True when a streak freeze covered yesterday.
  bool get freezeSavedYesterday =>
      _frozenDay != null &&
      _frozenDay == dayKey(_clock().subtract(const Duration(days: 1)));

  /// Whether a freeze would cover yesterday: the last active day was the
  /// day before yesterday and the freeze for yesterday's week is unused.
  bool _freezeCanCover(DateTime now) {
    final yesterday = now.subtract(const Duration(days: 1));
    return _dayStreak > 0 &&
        _lastActiveDay == dayKey(now.subtract(const Duration(days: 2))) &&
        _freezeWeek != weekKey(yesterday);
  }

  /// Uses a streak freeze for yesterday when it is needed. Returns true if
  /// one was used.
  bool _useFreezeIfNeeded(DateTime now) {
    if (!_freezeCanCover(now)) return false;
    final yesterday = now.subtract(const Duration(days: 1));
    _freezeWeek = weekKey(yesterday);
    _frozenDay = dayKey(yesterday);
    _lastActiveDay = _frozenDay;
    return true;
  }

  Future<void> _saveFreeze() async {
    final p = _prefs!;
    await p.setString(_kFreezeWeek, _freezeWeek!);
    await p.setString(_kFrozenDay, _frozenDay!);
    await p.setString(_kLastActiveDay, _lastActiveDay!);
  }

  /// Counts today for the day streak (using a freeze first if yesterday was
  /// missed).
  void _countToday(DateTime now) {
    _useFreezeIfNeeded(now);
    final today = dayKey(now);
    if (_lastActiveDay == today) return;
    final yesterday = dayKey(now.subtract(const Duration(days: 1)));
    _dayStreak = _lastActiveDay == yesterday ? _dayStreak + 1 : 1;
    _lastActiveDay = today;
    if (_dayStreak > _bestDayStreak) _bestDayStreak = _dayStreak;
  }

  /// Counts today for the day streak without finishing a round, for a day
  /// the learner practised English some other way. Gives no XP.
  Future<void> markTodayComplete() async {
    _prefs ??= await SharedPreferences.getInstance();
    final p = _prefs!;
    final now = _clock();
    if (_lastActiveDay == dayKey(now)) return;
    final usedFreeze = _freezeCanCover(now);
    _countToday(now);
    if (usedFreeze) await _saveFreeze();
    await p.setInt(_kDayStreak, _dayStreak);
    await p.setInt(_kBestDayStreak, _bestDayStreak);
    await p.setString(_kLastActiveDay, _lastActiveDay!);
    notifyListeners();
  }

  int get bestDayStreak => _bestDayStreak;

  /// True once a round has been finished today.
  bool get playedToday => _lastActiveDay == dayKey(_clock());

  /// XP earned today (resets at local midnight).
  int get todayXp => _todayXpDay == dayKey(_clock()) ? _todayXp : 0;

  /// XP to earn each day to meet the daily goal.
  int get dailyGoal => _dailyGoal;

  double get dailyGoalProgress => (todayXp / _dailyGoal).clamp(0.0, 1.0);

  bool get dailyGoalMet => todayXp >= _dailyGoal;

  /// Sets the daily goal to one of [dailyGoalChoices].
  Future<void> setDailyGoal(int xp) async {
    if (!dailyGoalChoices.contains(xp)) {
      throw ArgumentError.value(xp, 'xp', 'not one of $dailyGoalChoices');
    }
    _prefs ??= await SharedPreferences.getInstance();
    _dailyGoal = xp;
    await _prefs!.setInt(_kDailyGoal, xp);
    notifyListeners();
  }

  /// XP earned on each of the last [days] days, oldest first, ending today.
  List<(DateTime, int)> xpByDay({int days = 7}) {
    final now = _clock();
    final today = DateTime(now.year, now.month, now.day);
    return [
      for (var i = days - 1; i >= 0; i--)
        () {
          final d = DateTime(today.year, today.month, today.day - i);
          final key = dayKey(d);
          // Today's XP is also kept on its own, so use whichever is larger.
          final xp = _xpHistory[key] ?? 0;
          return (d, i == 0 && todayXp > xp ? todayXp : xp);
        }(),
    ];
  }

  /// Days in the last week on which the daily goal was met.
  int get goalDaysThisWeek => xpByDay().where((d) => d.$2 >= _dailyGoal).length;

  static Map<String, int> _readHistory(String? raw) {
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return {
        for (final e in decoded.entries)
          if (e.value is num) e.key: (e.value as num).toInt(),
      };
    } catch (_) {
      return {}; // Damaged history: start a new chart rather than crash.
    }
  }

  /// Drops days older than [historyDays].
  void _trimHistory(DateTime now) {
    final oldest =
        dayKey(DateTime(now.year, now.month, now.day - (historyDays - 1)));
    _xpHistory.removeWhere((day, _) => day.compareTo(oldest) < 0);
  }

  /// A calendar-day key in local time, e.g. "2026-12-11".
  static String dayKey(DateTime t) => '${t.year.toString().padLeft(4, '0')}-'
      '${t.month.toString().padLeft(2, '0')}-'
      '${t.day.toString().padLeft(2, '0')}';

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

  /// How hard the words in the "All topics" pool can be — unlocks harder
  /// words with level.
  int get unlockedDifficulty {
    if (level >= 6) return 3;
    if (level >= 3) return 2;
    return 1;
  }

  /// Whether [mode] is open at the player's current level.
  bool isModeUnlocked(GameMode mode) => mode.isUnlockedAt(level);

  /// Every mode open at the current level.
  Set<GameMode> get unlockedModes =>
      GameMode.values.where(isModeUnlocked).toSet();

  int bestScore(GameMode mode) => _bestScores[mode] ?? 0;

  /// Best number of right answers in the grammar lesson with [lessonId].
  int grammarBest(String lessonId) => _grammarBest[lessonId] ?? 0;

  /// Best number of right answers in the conversation with [dialogueId].
  int listenBest(String dialogueId) => _listenBest[dialogueId] ?? 0;

  /// Best number of own sentences said with a sentence pattern.
  int patternBest(String patternId) => _patternBest[patternId] ?? 0;

  /// Right answers in a speed round that earn XP.
  static const int speedXpCap = 12;

  /// The most right answers in one 60-second speed round.
  int get speedBest => _speedBest;

  /// The day a story chapter was finished, as a [dayKey], or null.
  String? storyDoneDay(String chapterId) => _storyDone[chapterId];

  /// How many story chapters are finished.
  int get storyChaptersDone => _storyDone.length;

  /// Story chapters finished on the days from [from] to [to], both included.
  int storyChaptersBetween(DateTime from, DateTime to) {
    final a = dayKey(from), b = dayKey(to);
    return _storyDone.values
        .where((d) => d.compareTo(a) >= 0 && d.compareTo(b) <= 0)
        .length;
  }

  /// How many weeks' challenges have been met.
  int get weeklyChallengesDone => _challengesDone.length;

  /// Whether this week's challenge has been met.
  bool get weeklyChallengeDoneThisWeek =>
      _challengesDone.contains(weekKey(_clock()));

  /// Today, from the controller's clock.
  DateTime get now => _clock();

  /// XP earned on one calendar day.
  int xpOn(DateTime day) {
    final key = dayKey(day);
    final xp = _xpHistory[key] ?? 0;
    if (key == dayKey(_clock()) && todayXp > xp) return todayXp;
    return xp;
  }

  /// Marks a story chapter as finished today. Finishing it again keeps the
  /// first day.
  Future<void> finishStoryChapter(String chapterId) async {
    _prefs ??= await SharedPreferences.getInstance();
    if (_storyDone.containsKey(chapterId)) return;
    final today = dayKey(_clock());
    _storyDone[chapterId] = today;
    await _prefs!.setString('$_kStoryPrefix$chapterId', today);
    await checkWeeklyChallenge();
    notifyListeners();
  }

  /// Records a finished speed round: [correct] right out of [answered]. It
  /// gives XP like any other round and keeps the best score. Returns the XP
  /// earned.
  Future<int> recordSpeedRound({
    required int correct,
    required int answered,
  }) async {
    _prefs ??= await SharedPreferences.getInstance();
    if (correct > _speedBest) {
      _speedBest = correct;
      await _prefs!.setInt(_kSpeedBest, correct);
    }
    // XP counts up to [speedXpCap] right answers, so one fast minute can't
    // outweigh a day's practice. A wrong answer still ends a perfect run.
    return recordRound(correct: min(correct, speedXpCap), total: answered);
  }

  /// Notes that this week's challenge is met, once it is.
  Future<void> checkWeeklyChallenge() async {
    final now = _clock();
    final week = weekKey(now);
    if (_challengesDone.contains(week) || !WeeklyChallenge.met(this, now)) {
      return;
    }
    _prefs ??= await SharedPreferences.getInstance();
    _challengesDone = {..._challengesDone, week};
    await _prefs!
        .setStringList(_kChallengesDone, _challengesDone.toList()..sort());
  }

  /// Reads the saved progress again, for example after a backup was
  /// restored.
  Future<void> reload() async {
    _bestScores.clear();
    _grammarBest.clear();
    _listenBest.clear();
    _patternBest.clear();
    _storyDone.clear();
    await _load();
  }

  Future<void> _load() async {
    _prefs ??= await SharedPreferences.getInstance();
    final p = _prefs!;
    _xp = p.getInt(_kXp) ?? 0;
    _perfectStreak = p.getInt(_kPerfectStreak) ?? 0;
    _dayStreak = p.getInt(_kDayStreak) ?? 0;
    _bestDayStreak = p.getInt(_kBestDayStreak) ?? 0;
    _lastActiveDay = p.getString(_kLastActiveDay);
    _todayXp = p.getInt(_kTodayXp) ?? 0;
    _todayXpDay = p.getString(_kTodayXpDay);
    _freezeWeek = p.getString(_kFreezeWeek);
    _frozenDay = p.getString(_kFrozenDay);
    final goal = p.getInt(_kDailyGoal);
    _dailyGoal = dailyGoalChoices.contains(goal) ? goal! : defaultDailyGoal;
    _xpHistory = _readHistory(p.getString(_kXpHistory));
    _speedBest = p.getInt(_kSpeedBest) ?? 0;
    _challengesDone = (p.getStringList(_kChallengesDone) ?? const []).toSet();
    // A missed day is covered as soon as the app opens, so the freeze shows
    // as used straight away.
    if (_useFreezeIfNeeded(_clock())) await _saveFreeze();
    for (final mode in GameMode.values) {
      _bestScores[mode] = p.getInt('$_kBestPrefix${mode.name}') ?? 0;
    }
    for (final key in p.getKeys()) {
      if (key.startsWith(_kGrammarPrefix)) {
        _grammarBest[key.substring(_kGrammarPrefix.length)] =
            p.getInt(key) ?? 0;
      } else if (key.startsWith(_kListenPrefix)) {
        _listenBest[key.substring(_kListenPrefix.length)] = p.getInt(key) ?? 0;
      } else if (key.startsWith(_kPatternPrefix)) {
        _patternBest[key.substring(_kPatternPrefix.length)] =
            p.getInt(key) ?? 0;
      } else if (key.startsWith(_kStoryPrefix)) {
        final day = p.getString(key);
        if (day != null) _storyDone[key.substring(_kStoryPrefix.length)] = day;
      }
    }
    _ready = true;
    notifyListeners();
  }

  /// Records the result of a finished round and returns the XP earned.
  ///
  /// Pass [mode] for a single-mode game to track its best score; leave it null
  /// for a mixed Daily Review round (XP and streaks still apply).
  Future<int> recordRound({
    GameMode? mode,
    required int correct,
    required int total,
  }) async {
    _prefs ??= await SharedPreferences.getInstance();
    final p = _prefs!;
    final now = _clock();
    final today = dayKey(now);

    final perfect = correct == total && total > 0;
    final earned = correct * 10 + (perfect ? 25 : 0);
    _xp += earned;

    _perfectStreak = perfect ? _perfectStreak + 1 : 0;

    // Daily streak: any finished round counts for the day.
    if (_useFreezeIfNeeded(now)) await _saveFreeze();
    _countToday(now);

    // Daily goal.
    if (_todayXpDay != today) {
      _todayXpDay = today;
      _todayXp = 0;
    }
    _todayXp += earned;
    _xpHistory[today] = _todayXp;
    _trimHistory(now);

    if (mode != null && correct > bestScore(mode)) {
      _bestScores[mode] = correct;
      await p.setInt('$_kBestPrefix${mode.name}', correct);
    }

    await p.setInt(_kXp, _xp);
    await p.setInt(_kPerfectStreak, _perfectStreak);
    await p.setInt(_kDayStreak, _dayStreak);
    await p.setInt(_kBestDayStreak, _bestDayStreak);
    await p.setString(_kLastActiveDay, today);
    await p.setInt(_kTodayXp, _todayXp);
    await p.setString(_kTodayXpDay, today);
    await p.setString(_kXpHistory, jsonEncode(_xpHistory));
    await checkWeeklyChallenge();
    notifyListeners();
    return earned;
  }

  /// Records a finished grammar practice round: keeps the lesson's best
  /// score and gives XP like any other round. Returns the XP earned.
  Future<int> recordGrammar(
    String lessonId, {
    required int correct,
    required int total,
  }) async {
    _prefs ??= await SharedPreferences.getInstance();
    if (correct > grammarBest(lessonId)) {
      _grammarBest[lessonId] = correct;
      await _prefs!.setInt('$_kGrammarPrefix$lessonId', correct);
    }
    return recordRound(correct: correct, total: total);
  }

  /// Records a finished listening practice: keeps the conversation's best
  /// score and gives XP like any other round. Returns the XP earned.
  Future<int> recordListening(
    String dialogueId, {
    required int correct,
    required int total,
  }) async {
    _prefs ??= await SharedPreferences.getInstance();
    if (correct > listenBest(dialogueId)) {
      _listenBest[dialogueId] = correct;
      await _prefs!.setInt('$_kListenPrefix$dialogueId', correct);
    }
    return recordRound(correct: correct, total: total);
  }

  /// Records a finished sentence-pattern practice: keeps the pattern's
  /// best score and gives XP like any other round. Returns the XP earned.
  Future<int> recordPattern(
    String patternId, {
    required int correct,
    required int total,
  }) async {
    _prefs ??= await SharedPreferences.getInstance();
    if (correct > patternBest(patternId)) {
      _patternBest[patternId] = correct;
      await _prefs!.setInt('$_kPatternPrefix$patternId', correct);
    }
    return recordRound(correct: correct, total: total);
  }

  Future<void> resetAll() async {
    _prefs ??= await SharedPreferences.getInstance();
    final p = _prefs!;
    _xp = 0;
    _perfectStreak = 0;
    _dayStreak = 0;
    _bestDayStreak = 0;
    _lastActiveDay = null;
    _todayXp = 0;
    _todayXpDay = null;
    _freezeWeek = null;
    _frozenDay = null;
    _xpHistory = {};
    _speedBest = 0;
    _storyDone.clear();
    _challengesDone = {};
    for (final mode in GameMode.values) {
      _bestScores[mode] = 0;
      await p.remove('$_kBestPrefix${mode.name}');
    }
    _grammarBest.clear();
    _listenBest.clear();
    _patternBest.clear();
    for (final key in p.getKeys().toList()) {
      if (key.startsWith(_kGrammarPrefix) ||
          key.startsWith(_kListenPrefix) ||
          key.startsWith(_kPatternPrefix) ||
          key.startsWith(_kStoryPrefix)) {
        await p.remove(key);
      }
    }
    for (final key in [
      _kXp,
      _kPerfectStreak,
      _kDayStreak,
      _kBestDayStreak,
      _kLastActiveDay,
      _kTodayXp,
      _kTodayXpDay,
      _kFreezeWeek,
      _kFrozenDay,
      _kXpHistory,
      _kSpeedBest,
      _kChallengesDone,
    ]) {
      await p.remove(key);
    }
    notifyListeners();
  }
}
