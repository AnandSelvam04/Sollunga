import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/grammar_lesson.dart';

/// A lesson question the learner got wrong, kept so it comes back in
/// Daily Review until it is answered right twice.
class LessonMistake {
  LessonMistake({
    required this.question,
    required this.from,
    required this.due,
    this.rightAnswers = 0,
  });

  final GrammarQuestion question;

  /// The lesson it came from, shown with the question.
  final String from;

  /// When it next comes back.
  DateTime due;

  /// Right answers since it was last missed.
  int rightAnswers;

  String get id => mistakeId(question);

  static String mistakeId(GrammarQuestion q) => '${q.prompt}|${q.answer}';

  Map<String, dynamic> toJson() => {
        'q': question.toJson(),
        'f': from,
        'd': due.millisecondsSinceEpoch,
        'r': rightAnswers,
      };

  factory LessonMistake.fromJson(Map<String, dynamic> json) => LessonMistake(
        question: GrammarQuestion.fromJson(json['q'] as Map<String, dynamic>),
        from: json['f'] as String? ?? '',
        due: DateTime.fromMillisecondsSinceEpoch(
            (json['d'] as num?)?.toInt() ?? 0),
        rightAnswers: (json['r'] as num?)?.toInt() ?? 0,
      );
}

/// Keeps the lesson questions the learner got wrong (grammar, common
/// mistakes, connecting words and verbs) and brings them back in Daily
/// Review. A missed question is due straight away; one right answer brings
/// it back the next day, and a second right answer clears it.
class LessonMistakes extends ChangeNotifier {
  LessonMistakes({SharedPreferences? prefs, DateTime Function()? clock})
      : _prefs = prefs,
        _clock = clock ?? DateTime.now {
    _load();
  }

  static const key = 'lesson_slips_v1';

  /// Right answers in a row that clear a mistake.
  static const int rightToClear = 2;

  /// The most mistakes kept; the oldest go first.
  static const int maxKept = 100;

  /// Questions in one review.
  static const int reviewSize = 10;

  /// The id of the made-up lesson that reviews mistakes.
  static const reviewLessonId = 'lesson-mistakes-review';

  SharedPreferences? _prefs;
  final DateTime Function() _clock;

  /// In the order they were first missed, oldest first.
  final List<LessonMistake> _items = [];

  int get count => _items.length;

  List<LessonMistake> get all => List.unmodifiable(_items);

  /// Mistakes that are due now, oldest first.
  List<LessonMistake> due() {
    final now = _clock();
    return [
      for (final m in _items)
        if (!m.due.isAfter(now)) m
    ];
  }

  int get dueCount => due().length;

  bool contains(GrammarQuestion q) =>
      _items.any((m) => m.id == LessonMistake.mistakeId(q));

  /// Notes an answer to a lesson question: a wrong answer keeps the
  /// question for review, a right one moves a kept question toward being
  /// cleared.
  Future<void> record(GrammarQuestion q,
      {required String from, required bool correct}) async {
    _prefs ??= await SharedPreferences.getInstance();
    final now = _clock();
    final id = LessonMistake.mistakeId(q);
    final index = _items.indexWhere((m) => m.id == id);
    if (!correct) {
      if (index >= 0) {
        _items[index]
          ..rightAnswers = 0
          ..due = now;
      } else {
        _items.add(LessonMistake(question: q, from: from, due: now));
        while (_items.length > maxKept) {
          _items.removeAt(0);
        }
      }
    } else {
      if (index < 0) return;
      final m = _items[index];
      m.rightAnswers++;
      if (m.rightAnswers >= rightToClear) {
        _items.removeAt(index);
      } else {
        m.due = DateTime(now.year, now.month, now.day + 1);
      }
    }
    await _save();
    notifyListeners();
  }

  /// A practice round of the mistakes that are due, as a lesson the
  /// lesson screen can show.
  GrammarLesson reviewLesson() => GrammarLesson(
        id: reviewLessonId,
        title: 'Lesson mistakes',
        level: 1,
        summary: 'Questions you missed in lessons',
        rules: const [],
        examples: const [],
        questions: [
          for (final m in due().take(reviewSize)) m.question,
        ],
      );

  /// Which lesson a question came from, if it is a kept mistake.
  String? fromFor(GrammarQuestion q) {
    final id = LessonMistake.mistakeId(q);
    for (final m in _items) {
      if (m.id == id) return m.from;
    }
    return null;
  }

  Future<void> reload() async {
    _items.clear();
    await _load();
  }

  Future<void> resetAll() async {
    _prefs ??= await SharedPreferences.getInstance();
    _items.clear();
    await _prefs!.remove(key);
    notifyListeners();
  }

  Future<void> _load() async {
    _prefs ??= await SharedPreferences.getInstance();
    final raw = _prefs!.getString(key);
    if (raw != null && raw.isNotEmpty) {
      try {
        for (final item in jsonDecode(raw) as List) {
          _items.add(LessonMistake.fromJson(item as Map<String, dynamic>));
        }
      } catch (_) {
        _items.clear(); // Damaged: start fresh rather than crash.
      }
    }
    notifyListeners();
  }

  Future<void> _save() async {
    await _prefs!
        .setString(key, jsonEncode([for (final m in _items) m.toJson()]));
  }
}
