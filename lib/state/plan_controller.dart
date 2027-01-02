import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/dialogues.dart';
import '../data/grammar_lessons.dart';
import '../data/learning_goal.dart';
import '../data/level_test.dart';
import '../data/linking_lessons.dart';
import '../data/mistake_lessons.dart';
import '../data/scenes.dart';
import '../data/sentence_patterns.dart';
import '../data/sound_lessons.dart';
import '../data/verb_lessons.dart';
import '../data/work_lessons.dart';
import '../models/dialogue.dart';
import '../models/grammar_lesson.dart';
import '../models/scene.dart';
import '../models/sentence_pattern.dart';
import '../models/sound_lesson.dart';
import '../services/reminders.dart';
import 'progress_controller.dart';

/// The parts of today's path, in the order they are done: first review
/// what is fading (words, then tricky words, then lesson mistakes), then
/// learn one new lesson and one sound, then use English out loud or by ear.
enum PlanStep { words, tricky, mistakes, lesson, sound, practice }

extension PlanStepInfo on PlanStep {
  String get title {
    switch (this) {
      case PlanStep.words:
        return 'Review words';
      case PlanStep.tricky:
        return 'Tricky words';
      case PlanStep.mistakes:
        return 'Fix lesson mistakes';
      case PlanStep.lesson:
        return 'One lesson';
      case PlanStep.sound:
        return 'One sound';
      case PlanStep.practice:
        return 'Use it';
    }
  }
}

/// The ways of using English that take turns as the last step of the path,
/// one a day.
enum PracticeKind { reply, listen, pattern, speak, rolePlay, conversation }

extension PracticeKindInfo on PracticeKind {
  String get title {
    switch (this) {
      case PracticeKind.reply:
        return 'Quick replies';
      case PracticeKind.listen:
        return 'Listening';
      case PracticeKind.pattern:
        return 'Sentence pattern';
      case PracticeKind.speak:
        return 'Speak It';
      case PracticeKind.rolePlay:
        return 'Speak your part';
      case PracticeKind.conversation:
        return 'Conversation';
    }
  }
}

/// Today's path, picked once a day so it doesn't change while the learner
/// works through it.
class DailyPlan {
  const DailyPlan({
    required this.steps,
    required this.lesson,
    required this.sound,
    required this.practice,
    this.dialogue,
    this.pattern,
    this.scene,
  });

  /// The steps for today, in order.
  final List<PlanStep> steps;
  final GrammarLesson lesson;
  final SoundLesson sound;

  /// What the last step ([PlanStep.practice]) is today.
  final PracticeKind practice;

  /// The conversation, when [practice] is listening or speaking a part.
  final Dialogue? dialogue;

  /// The pattern, when [practice] is a sentence pattern.
  final SentencePattern? pattern;

  /// The conversation that changes with the answers, when [practice] is
  /// one.
  final Scene? scene;
}

/// Keeps today's 5-minute plan (one lesson, one sound, a word review and
/// quick replies), which parts are done, and the daily reminder setting.
class PlanController extends ChangeNotifier {
  PlanController({
    SharedPreferences? prefs,
    DateTime Function()? clock,
    Reminders reminders = const NoReminders(),
  })  : _prefs = prefs,
        _clock = clock ?? DateTime.now,
        _reminders = reminders {
    _load();
  }

  SharedPreferences? _prefs;
  final DateTime Function() _clock;
  final Reminders _reminders;

  static const _kDay = 'plan_day';
  static const _kDone = 'plan_done';
  static const _kLesson = 'plan_lesson';
  static const _kSound = 'plan_sound';
  static const _kSteps = 'plan_steps';
  static const _kPractice = 'plan_practice';
  static const _kPracticeItem = 'plan_practice_item';

  /// Tricky words get their own step once there are this many.
  static const int trickyStepAt = 3;

  /// The steps every day has. Tricky words and lesson mistakes are added
  /// on days they are needed.
  static const List<PlanStep> baseSteps = [
    PlanStep.words,
    PlanStep.lesson,
    PlanStep.sound,
    PlanStep.practice,
  ];
  static const _kReminderOn = 'reminder_on';
  static const _kReminderHour = 'reminder_hour';
  static const _kReminderMinute = 'reminder_minute';

  /// When the reminder rings if the learner hasn't picked a time: 7 PM.
  static const int defaultHour = 19;
  static const int defaultMinute = 0;

  bool _ready = false;
  String? _day;
  final Set<PlanStep> _done = {};
  String? _lessonId;
  String? _soundId;
  List<PlanStep> _steps = baseSteps;
  PracticeKind _practice = PracticeKind.reply;
  String? _practiceItem;
  bool _reminderOn = false;
  int _reminderHour = defaultHour;
  int _reminderMinute = defaultMinute;

  bool get isReady => _ready;
  bool get reminderOn => _reminderOn;
  int get reminderHour => _reminderHour;
  int get reminderMinute => _reminderMinute;

  /// Lessons in the order the plan offers them: grammar, verbs, common
  /// mistakes and connecting words, taking turns so each day feels different.
  static List<GrammarLesson> get lessonOrder => lessonsFor(null);

  /// The same for someone learning for [goal]: the lessons on English at
  /// work take turns too when the goal is a job or work.
  static List<GrammarLesson> lessonsFor(LearningGoal? goal) {
    final groups = [
      if (goal?.addsWorkLessons ?? false) WorkLessons.all,
      GrammarLessons.all,
      VerbLessons.all,
      MistakeLessons.all,
      LinkingLessons.all,
    ];
    final longest = groups.map((g) => g.length).reduce((a, b) => a > b ? a : b);
    return [
      for (var i = 0; i < longest; i++)
        for (final g in groups)
          if (i < g.length) g[i],
    ];
  }

  String get _today => ProgressController.dayKey(_clock());

  int get _dayNumber {
    final now = _clock();
    return DateTime.utc(now.year, now.month, now.day)
        .difference(DateTime.utc(2024))
        .inDays;
  }

  /// Reads today's saved plan again, for example after a backup was
  /// restored.
  Future<void> reload() async {
    _day = null;
    _lessonId = null;
    _soundId = null;
    _steps = baseSteps;
    _practice = PracticeKind.reply;
    _practiceItem = null;
    _done.clear();
    await _load();
  }

  Future<void> _load() async {
    _prefs ??= await SharedPreferences.getInstance();
    final p = _prefs!;
    _day = p.getString(_kDay);
    _lessonId = p.getString(_kLesson);
    _soundId = p.getString(_kSound);
    for (final name in p.getStringList(_kDone) ?? const <String>[]) {
      final step = _stepNamed(name);
      if (step != null) _done.add(step);
    }
    final steps = [
      for (final name in p.getStringList(_kSteps) ?? const <String>[])
        if (_stepNamed(name) != null) _stepNamed(name)!,
    ];
    // A plan saved before the path had its own steps uses the base steps.
    _steps = steps.isEmpty ? baseSteps : steps;
    _practice = PracticeKind.values.firstWhere(
        (k) => k.name == p.getString(_kPractice),
        orElse: () => PracticeKind.reply);
    _practiceItem = p.getString(_kPracticeItem);
    _reminderOn = p.getBool(_kReminderOn) ?? false;
    _reminderHour = p.getInt(_kReminderHour) ?? defaultHour;
    _reminderMinute = p.getInt(_kReminderMinute) ?? defaultMinute;
    _ready = true;
    notifyListeners();
    // Set the reminder again each time the app opens, so it stays right
    // after an update or a change of time zone.
    if (_reminderOn) {
      await _reminders.scheduleDaily(_reminderHour, _reminderMinute);
    }
  }

  /// Saved step names, including the old name for the last step.
  static PlanStep? _stepNamed(String name) {
    if (name == 'reply') return PlanStep.practice;
    for (final step in PlanStep.values) {
      if (step.name == name) return step;
    }
    return null;
  }

  /// Today's path. On a new day it picks the steps that are needed (tricky
  /// words once there are [trickyStepAt] of them, lesson mistakes when any
  /// are due), the first lesson and sound the learner hasn't passed yet, and
  /// one way of using English, then keeps them for the day.
  DailyPlan planFor(
    ProgressController progress, {
    int trickyCount = 0,
    int mistakesDue = 0,
  }) {
    if (_day != _today) {
      _startDay(progress, trickyCount: trickyCount, mistakesDue: mistakesDue);
    }
    final lessons = lessonsFor(goal);
    // Today's lesson stays the same even if the goal was changed today.
    final lesson = [...lessons, ...WorkLessons.all].firstWhere(
        (l) => l.id == _lessonId,
        orElse: () => lessons.first);
    final sound = SoundLessons.all.firstWhere((s) => s.id == _soundId,
        orElse: () => SoundLessons.all.first);
    Dialogue? dialogue;
    SentencePattern? pattern;
    Scene? scene;
    var practice = _practice;
    if (practice == PracticeKind.listen || practice == PracticeKind.rolePlay) {
      dialogue = _byId(Dialogues.all, (d) => d.id);
      if (dialogue == null) practice = PracticeKind.reply;
    } else if (practice == PracticeKind.pattern) {
      pattern = _byId(SentencePatterns.all, (p) => p.id);
      if (pattern == null) practice = PracticeKind.reply;
    } else if (practice == PracticeKind.conversation) {
      scene = _byId(Scenes.all, (s) => s.id);
      if (scene == null) practice = PracticeKind.reply;
    }
    return DailyPlan(
      steps: _steps,
      lesson: lesson,
      sound: sound,
      practice: practice,
      dialogue: dialogue,
      pattern: pattern,
      scene: scene,
    );
  }

  /// The lesson on today's path, or null before today's path is picked.
  GrammarLesson? get todayLesson {
    if (_day != _today) return null;
    for (final l in [...lessonOrder, ...WorkLessons.all]) {
      if (l.id == _lessonId) return l;
    }
    return null;
  }

  T? _byId<T>(List<T> all, String Function(T) id) {
    for (final item in all) {
      if (id(item) == _practiceItem) return item;
    }
    return all.isEmpty ? null : all.first;
  }

  /// The way of using English for day number [day]: they take turns.
  static PracticeKind practiceForDay(int day) =>
      PracticeKind.values[day % PracticeKind.values.length];

  void _startDay(
    ProgressController progress, {
    required int trickyCount,
    required int mistakesDue,
  }) {
    _day = _today;
    _done.clear();
    _steps = [
      PlanStep.words,
      if (trickyCount >= trickyStepAt) PlanStep.tricky,
      if (mistakesDue > 0) PlanStep.mistakes,
      PlanStep.lesson,
      PlanStep.sound,
      PlanStep.practice,
    ];
    final lessons = lessonsFor(goal);
    final day = _dayNumber;
    bool notPassed(GrammarLesson l) =>
        progress.grammarBest(l.id) < l.questions.length;
    // Start at the learner's level: the one the level check suggested, or
    // the one after the highest level test passed, whichever is higher.
    final start = startLevel;
    final lesson = lessons.firstWhere(
      (l) => l.level >= start && notPassed(l),
      orElse: () => lessons.firstWhere(
        notPassed,
        orElse: () => lessons[day % lessons.length],
      ),
    );
    final sounds = SoundLessons.all;
    final sound = sounds.firstWhere(
      (s) => s.hasListening && progress.grammarBest(s.id) < s.listenCount,
      orElse: () => sounds[day % sounds.length],
    );
    _lessonId = lesson.id;
    _soundId = sound.id;
    _practice = practiceForDay(day);
    _practiceItem = null;
    if (_practice == PracticeKind.rolePlay && Dialogues.all.isNotEmpty) {
      // Speak a part in a conversation at the learner's level, one they
      // have already listened to where there is one.
      final all = Dialogues.all;
      final atLevel = all.where((d) => d.level <= startLevel).toList();
      final pool = atLevel.isEmpty ? all : atLevel;
      final heard = pool.where((d) => progress.listenBest(d.id) > 0).toList();
      final from = heard.isEmpty ? pool : heard;
      _practiceItem = from[day % from.length].id;
    } else if (_practice == PracticeKind.listen && Dialogues.all.isNotEmpty) {
      final all = Dialogues.all;
      _practiceItem = all
          .firstWhere((d) => progress.listenBest(d.id) < d.total,
              orElse: () => all[day % all.length])
          .id;
    } else if (_practice == PracticeKind.pattern &&
        SentencePatterns.all.isNotEmpty) {
      final all = SentencePatterns.all;
      _practiceItem = all
          .firstWhere((p) => progress.patternBest(p.id) < p.prompts.length,
              orElse: () => all[day % all.length])
          .id;
    } else if (_practice == PracticeKind.conversation &&
        Scenes.all.isNotEmpty) {
      // One for the learner's goal and level, not done yet where there is
      // one.
      bool fits(Scene s) => s.level <= startLevel;
      final forGoal = Scenes.forGoal(goal).where(fits).toList();
      final others = Scenes.all.where(fits).toList();
      final pool = [
        ...forGoal,
        ...others.where((s) => !forGoal.contains(s)),
      ];
      final from = pool.isEmpty ? Scenes.all : pool;
      _practiceItem = from
          .firstWhere((s) => progress.grammarBest(s.id) == 0,
              orElse: () => from[day % from.length])
          .id;
    }
    _save();
  }

  /// The goal picked on the welcome screen, or null for someone who never
  /// picked one.
  LearningGoal? get goal {
    final p = _prefs;
    return p == null ? null : SavedGoal.read(p);
  }

  /// The level the plan's lessons start at, from 1 to 3: the one the level
  /// check suggested, or the one after the highest level test passed,
  /// whichever is higher.
  int get startLevel {
    final p = _prefs;
    return p == null ? 1 : LevelTest.startLevel(p);
  }

  /// Whether [step] is done today.
  bool isDone(PlanStep step) => _day == _today && _done.contains(step);

  /// Today's steps, in order. Before today's path is picked, the base steps.
  List<PlanStep> get steps => _day == _today ? _steps : baseSteps;

  /// How many parts of today's path are done.
  int get doneCount => steps.where(isDone).length;

  int get stepCount => steps.length;

  bool get allDone => doneCount == stepCount;

  /// The first step not done yet, or null when the path is finished.
  PlanStep? get nextStep {
    for (final step in steps) {
      if (!isDone(step)) return step;
    }
    return null;
  }

  /// Marks [step] done for today.
  Future<void> complete(PlanStep step, ProgressController progress) async {
    if (_day != _today) _startDay(progress, trickyCount: 0, mistakesDue: 0);
    if (!_done.add(step)) return;
    notifyListeners();
    await _save();
  }

  Future<void> _save() async {
    _prefs ??= await SharedPreferences.getInstance();
    final p = _prefs!;
    await p.setString(_kDay, _day ?? _today);
    await p.setStringList(_kDone, [for (final s in _done) s.name]);
    if (_lessonId != null) await p.setString(_kLesson, _lessonId!);
    if (_soundId != null) await p.setString(_kSound, _soundId!);
    await p.setStringList(_kSteps, [for (final s in _steps) s.name]);
    await p.setString(_kPractice, _practice.name);
    if (_practiceItem != null) {
      await p.setString(_kPracticeItem, _practiceItem!);
    } else {
      await p.remove(_kPracticeItem);
    }
  }

  /// Turns the daily reminder on at [hour]:[minute], or off. Returns false
  /// when the phone didn't allow the reminder, which leaves it off.
  Future<bool> setReminder(bool on, {int? hour, int? minute}) async {
    final h = hour ?? _reminderHour;
    final m = minute ?? _reminderMinute;
    var ok = true;
    if (on) {
      ok = await _reminders.scheduleDaily(h, m);
    } else {
      await _reminders.cancel();
    }
    _reminderOn = on && ok;
    _reminderHour = h;
    _reminderMinute = m;
    notifyListeners();
    _prefs ??= await SharedPreferences.getInstance();
    final p = _prefs!;
    await p.setBool(_kReminderOn, _reminderOn);
    await p.setInt(_kReminderHour, h);
    await p.setInt(_kReminderMinute, m);
    return ok;
  }
}
