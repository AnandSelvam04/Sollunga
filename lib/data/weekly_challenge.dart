import '../state/progress_controller.dart';

/// A goal for the week, Monday to Sunday. One of a few kinds, taking turns
/// week by week.
class WeeklyChallenge {
  const WeeklyChallenge({
    required this.id,
    required this.title,
    required this.tamil,
    required this.target,
    required this.measure,
  });

  final String id;
  final String title;

  /// The same goal in Tamil.
  final String tamil;

  final int target;

  /// How far the learner has got this week, from Monday to [now].
  final int Function(ProgressController progress, DateTime monday, DateTime now)
      measure;

  static final List<WeeklyChallenge> all = [
    WeeklyChallenge(
      id: 'xp-300',
      title: 'Earn 300 XP this week',
      tamil: 'இந்த வாரம் 300 XP பெறுங்கள்',
      target: 300,
      measure: (p, monday, now) =>
          _days(monday, now).fold(0, (sum, d) => sum + p.xpOn(d)),
    ),
    WeeklyChallenge(
      id: 'days-5',
      title: 'Practise on 5 days this week',
      tamil: 'இந்த வாரம் 5 நாட்கள் பயிற்சி செய்யுங்கள்',
      target: 5,
      measure: (p, monday, now) =>
          _days(monday, now).where((d) => p.xpOn(d) > 0).length,
    ),
    WeeklyChallenge(
      id: 'story-3',
      title: 'Finish 3 story chapters this week',
      tamil: 'இந்த வாரம் கதையின் 3 அத்தியாயங்களை முடியுங்கள்',
      target: 3,
      measure: (p, monday, now) => p.storyChaptersBetween(monday, now),
    ),
    WeeklyChallenge(
      id: 'goal-4',
      title: 'Reach your daily goal on 4 days this week',
      tamil: 'இந்த வாரம் 4 நாட்கள் தினசரி இலக்கை அடையுங்கள்',
      target: 4,
      measure: (p, monday, now) =>
          _days(monday, now).where((d) => p.xpOn(d) >= p.dailyGoal).length,
    ),
  ];

  /// The Monday that starts the week of [t].
  static DateTime mondayOf(DateTime t) =>
      DateTime(t.year, t.month, t.day - (t.weekday - 1));

  /// Each day from [monday] to [now], both included.
  static List<DateTime> _days(DateTime monday, DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    return [
      for (var d = monday;
          !d.isAfter(today);
          d = DateTime(d.year, d.month, d.day + 1))
        d,
    ];
  }

  /// This week's challenge. The kinds take turns, so each week differs from
  /// the last.
  static WeeklyChallenge forWeek(DateTime t) {
    final weeks =
        mondayOf(t).difference(DateTime(2024, 1, 1)).inDays ~/ 7; // a Monday
    return all[weeks % all.length];
  }

  /// How far along this week's challenge is, up to its target.
  static int progressNow(ProgressController p) {
    final now = p.now;
    final c = forWeek(now);
    return c.measure(p, mondayOf(now), now).clamp(0, c.target);
  }

  /// Whether this week's challenge is met. [ProgressController] calls this
  /// after each round to keep count of challenges done.
  static bool met(ProgressController p, DateTime now) {
    final c = forWeek(now);
    return c.measure(p, mondayOf(now), now) >= c.target;
  }
}

/// What happened in one week, for the Monday recap.
class WeekRecap {
  const WeekRecap({
    required this.monday,
    required this.xp,
    required this.activeDays,
    required this.goalDays,
    required this.chapters,
    required this.bestDay,
    required this.bestDayXp,
  });

  final DateTime monday;
  final int xp;
  final int activeDays;
  final int goalDays;
  final int chapters;
  final DateTime? bestDay;
  final int bestDayXp;

  /// Last week, Monday to Sunday, before the week of [now].
  static WeekRecap lastWeek(ProgressController p) {
    final thisMonday = WeeklyChallenge.mondayOf(p.now);
    final monday =
        DateTime(thisMonday.year, thisMonday.month, thisMonday.day - 7);
    final sunday = DateTime(monday.year, monday.month, monday.day + 6);
    var xp = 0, active = 0, goal = 0, best = 0;
    DateTime? bestDay;
    for (var i = 0; i < 7; i++) {
      final d = DateTime(monday.year, monday.month, monday.day + i);
      final x = p.xpOn(d);
      xp += x;
      if (x > 0) active++;
      if (x >= p.dailyGoal) goal++;
      if (x > best) {
        best = x;
        bestDay = d;
      }
    }
    return WeekRecap(
      monday: monday,
      xp: xp,
      activeDays: active,
      goalDays: goal,
      chapters: p.storyChaptersBetween(monday, sunday),
      bestDay: bestDay,
      bestDayXp: best,
    );
  }

  static const List<String> _weekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  /// The best day's name, like Tuesday.
  String? get bestDayName =>
      bestDay == null ? null : _weekdays[bestDay!.weekday - 1];
}
