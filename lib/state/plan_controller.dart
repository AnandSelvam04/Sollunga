import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/grammar_lessons.dart';
import '../data/linking_lessons.dart';
import '../data/mistake_lessons.dart';
import '../data/sound_lessons.dart';
import '../data/verb_lessons.dart';
import '../models/grammar_lesson.dart';
import '../models/sound_lesson.dart';
import '../services/reminders.dart';
import 'progress_controller.dart';

/// The four parts of today's plan, in the order they are shown.
enum PlanStep { lesson, sound, words, reply }

extension PlanStepInfo on PlanStep {
  String get title {
    switch (this) {
      case PlanStep.lesson:
        return 'One lesson';
      case PlanStep.sound:
        return 'One sound';
      case PlanStep.words:
        return 'Review words';
      case PlanStep.reply:
        return 'Quick replies';
    }
  }
}

/// Today's lesson and sound, picked once a day so they don't change while
/// the learner works through the plan.
class DailyPlan {
  const DailyPlan({required this.lesson, required this.sound});

  final GrammarLesson lesson;
  final SoundLesson sound;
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
  bool _reminderOn = false;
  int _reminderHour = defaultHour;
  int _reminderMinute = defaultMinute;

  bool get isReady => _ready;
  bool get reminderOn => _reminderOn;
  int get reminderHour => _reminderHour;
  int get reminderMinute => _reminderMinute;

  /// Lessons in the order the plan offers them: grammar, verbs, common
  /// mistakes and connecting words, taking turns so each day feels different.
  static List<GrammarLesson> get lessonOrder {
    final groups = [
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
      for (final step in PlanStep.values) {
        if (step.name == name) _done.add(step);
      }
    }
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

  /// Today's lesson and sound. On a new day it picks the first lesson and
  /// sound the learner hasn't passed yet, then keeps them for the day.
  DailyPlan planFor(ProgressController progress) {
    if (_day != _today) _startDay(progress);
    final lessons = lessonOrder;
    final lesson = lessons.firstWhere((l) => l.id == _lessonId,
        orElse: () => lessons.first);
    final sound = SoundLessons.all.firstWhere((s) => s.id == _soundId,
        orElse: () => SoundLessons.all.first);
    return DailyPlan(lesson: lesson, sound: sound);
  }

  void _startDay(ProgressController progress) {
    _day = _today;
    _done.clear();
    final lessons = lessonOrder;
    final day = _dayNumber;
    final lesson = lessons.firstWhere(
      (l) => progress.grammarBest(l.id) < l.questions.length,
      orElse: () => lessons[day % lessons.length],
    );
    final sounds = SoundLessons.all;
    final sound = sounds.firstWhere(
      (s) => s.hasListening && progress.grammarBest(s.id) < s.listenCount,
      orElse: () => sounds[day % sounds.length],
    );
    _lessonId = lesson.id;
    _soundId = sound.id;
    _save();
  }

  /// Whether [step] is done today.
  bool isDone(PlanStep step) => _day == _today && _done.contains(step);

  /// How many parts of today's plan are done.
  int get doneCount => PlanStep.values.where(isDone).length;

  int get stepCount => PlanStep.values.length;

  bool get allDone => doneCount == stepCount;

  /// Marks [step] done for today.
  Future<void> complete(PlanStep step, ProgressController progress) async {
    if (_day != _today) _startDay(progress);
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
