import 'dart:math';

/// The spaced-repetition memory state for a single word, based on a
/// simplified SM-2 algorithm. Correct answers push the next review further
/// into the future; wrong answers bring the word back almost immediately.
class WordMemory {
  WordMemory({
    required this.id,
    this.repetitions = 0,
    this.ease = 2.5,
    this.intervalDays = 0,
    DateTime? due,
    this.correct = 0,
    this.wrong = 0,
    DateTime? lastSeen,
  })  : due = due ?? DateTime.now(),
        lastSeen = lastSeen ?? DateTime.fromMillisecondsSinceEpoch(0);

  final String id;

  /// Number of consecutive correct answers.
  int repetitions;

  /// Ease factor — higher means the word is "easier" and spaced out faster.
  double ease;

  /// Current interval between reviews, in days.
  double intervalDays;

  /// When this word is next due for review.
  DateTime due;

  int correct;
  int wrong;
  DateTime lastSeen;

  static const double _minEase = 1.3;

  bool isDue(DateTime now) => !due.isAfter(now);

  /// A 0–1 measure of how well the word is known, for UI display.
  double get mastery => (repetitions / 5).clamp(0.0, 1.0);

  /// Updates the schedule after the player answers.
  void review({required bool wasCorrect, DateTime? now}) {
    final at = now ?? DateTime.now();
    lastSeen = at;

    if (wasCorrect) {
      correct++;
      repetitions++;
      if (repetitions == 1) {
        intervalDays = 1;
      } else if (repetitions == 2) {
        intervalDays = 3;
      } else {
        intervalDays = (intervalDays * ease).clamp(1, 365);
      }
      ease = min(ease + 0.1, 3.0);
      due = at.add(Duration(hours: (intervalDays * 24).round()));
    } else {
      wrong++;
      repetitions = 0;
      intervalDays = 0;
      ease = max(_minEase, ease - 0.2);
      // A lapsed word becomes due immediately, so it keeps coming back in the
      // same session until the learner answers it correctly.
      due = at;
    }
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'r': repetitions,
        'e': ease,
        'i': intervalDays,
        'd': due.millisecondsSinceEpoch,
        'c': correct,
        'w': wrong,
        'l': lastSeen.millisecondsSinceEpoch,
      };

  factory WordMemory.fromJson(Map<String, dynamic> json) => WordMemory(
        id: json['id'] as String,
        repetitions: (json['r'] as num?)?.toInt() ?? 0,
        ease: (json['e'] as num?)?.toDouble() ?? 2.5,
        intervalDays: (json['i'] as num?)?.toDouble() ?? 0,
        due: DateTime.fromMillisecondsSinceEpoch(
            (json['d'] as num?)?.toInt() ?? 0),
        correct: (json['c'] as num?)?.toInt() ?? 0,
        wrong: (json['w'] as num?)?.toInt() ?? 0,
        lastSeen: DateTime.fromMillisecondsSinceEpoch(
            (json['l'] as num?)?.toInt() ?? 0),
      );
}
