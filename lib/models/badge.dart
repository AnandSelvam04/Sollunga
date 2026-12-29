import 'package:flutter/material.dart';

import '../data/fluency_lessons.dart';
import '../data/grammar_lessons.dart';
import '../data/linking_lessons.dart';
import '../data/mistake_lessons.dart';
import '../data/sentence_lessons.dart';
import '../data/story.dart';
import '../data/verb_lessons.dart';
import '../data/work_lessons.dart';
import '../state/progress_controller.dart';
import '../widgets/lesson_book.dart';
import 'grammar_lesson.dart';
import '../state/srs_controller.dart';

/// A milestone the learner can reach. Badges are worked out from progress
/// that is already saved, so a backup or a reset covers them too.
class AppBadge {
  const AppBadge({
    required this.id,
    required this.title,
    required this.goal,
    required this.icon,
    required this.target,
    required this.measure,
  });

  final String id;
  final String title;

  /// What it takes, e.g. "Keep a 7-day streak".
  final String goal;
  final IconData icon;

  /// The number to reach.
  final int target;

  /// How far the learner has got toward [target].
  final int Function(ProgressController progress, SrsController srs) measure;

  /// Every badge. Built each time, so targets that depend on the loaded
  /// lessons and story are always up to date.
  static List<AppBadge> get all => [
        AppBadge(
          id: 'first-round',
          title: 'First steps',
          goal: 'Finish your first round',
          icon: Icons.emoji_events_rounded,
          target: 1,
          measure: (p, _) => p.xp > 0 ? 1 : 0,
        ),
        AppBadge(
          id: 'streak-3',
          title: 'On a roll',
          goal: 'Keep a 3-day streak',
          icon: Icons.local_fire_department_rounded,
          target: 3,
          measure: (p, _) => p.bestDayStreak,
        ),
        AppBadge(
          id: 'streak-7',
          title: 'One full week',
          goal: 'Keep a 7-day streak',
          icon: Icons.local_fire_department_rounded,
          target: 7,
          measure: (p, _) => p.bestDayStreak,
        ),
        AppBadge(
          id: 'streak-30',
          title: 'Month of practice',
          goal: 'Keep a 30-day streak',
          icon: Icons.whatshot_rounded,
          target: 30,
          measure: (p, _) => p.bestDayStreak,
        ),
        AppBadge(
          id: 'level-5',
          title: 'Level 5',
          goal: 'Reach level 5',
          icon: Icons.military_tech_rounded,
          target: 5,
          measure: (p, _) => p.level,
        ),
        AppBadge(
          id: 'level-10',
          title: 'Level 10',
          goal: 'Reach level 10',
          icon: Icons.workspace_premium_rounded,
          target: 10,
          measure: (p, _) => p.level,
        ),
        AppBadge(
          id: 'words-50',
          title: 'Word explorer',
          goal: 'Practise 50 words',
          icon: Icons.menu_book_rounded,
          target: 50,
          measure: (_, s) => s.learnedCount,
        ),
        AppBadge(
          id: 'mastered-10',
          title: 'Word keeper',
          goal: 'Master 10 words',
          icon: Icons.star_rounded,
          target: 10,
          measure: (_, s) => s.masteredCount,
        ),
        AppBadge(
          id: 'mastered-100',
          title: 'Word master',
          goal: 'Master 100 words',
          icon: Icons.auto_awesome_rounded,
          target: 100,
          measure: (_, s) => s.masteredCount,
        ),
        AppBadge(
          id: 'streak-100',
          title: '100 days strong',
          goal: 'Keep a 100-day streak',
          icon: Icons.local_fire_department_rounded,
          target: 100,
          measure: (p, _) => p.bestDayStreak,
        ),
        AppBadge(
          id: 'level-20',
          title: 'Level 20',
          goal: 'Reach level 20',
          icon: Icons.diamond_rounded,
          target: 20,
          measure: (p, _) => p.level,
        ),
        AppBadge(
          id: 'words-500',
          title: 'Word collector',
          goal: 'Practise 500 words',
          icon: Icons.collections_bookmark_rounded,
          target: 500,
          measure: (_, s) => s.learnedCount,
        ),
        AppBadge(
          id: 'story-1',
          title: 'Story begins',
          goal: 'Finish the first story chapter',
          icon: Icons.auto_stories_rounded,
          target: 1,
          measure: (p, _) => p.storyChaptersDone,
        ),
        AppBadge(
          id: 'story-all',
          title: "Ravi's whole story",
          goal: 'Finish every story chapter',
          icon: Icons.menu_book_rounded,
          target: Story.all.isEmpty ? 10 : Story.all.length,
          measure: (p, _) => p.storyChaptersDone,
        ),
        AppBadge(
          id: 'speed-15',
          title: 'Quick thinker',
          goal: 'Get 15 right in a speed round',
          icon: Icons.timer_rounded,
          target: 15,
          measure: (p, _) => p.speedBest,
        ),
        AppBadge(
          id: 'speed-30',
          title: 'Lightning fast',
          goal: 'Get 30 right in a speed round',
          icon: Icons.bolt_rounded,
          target: 30,
          measure: (p, _) => p.speedBest,
        ),
        AppBadge(
          id: 'challenge-1',
          title: 'Challenge met',
          goal: 'Meet a weekly challenge',
          icon: Icons.flag_rounded,
          target: 1,
          measure: (p, _) => p.weeklyChallengesDone,
        ),
        AppBadge(
          id: 'challenge-5',
          title: 'Challenge champion',
          goal: 'Meet 5 weekly challenges',
          icon: Icons.sports_score_rounded,
          target: 5,
          measure: (p, _) => p.weeklyChallengesDone,
        ),
        AppBadge(
          id: 'lessons-10',
          title: 'Lesson learner',
          goal: 'Finish 10 lessons',
          icon: Icons.school_rounded,
          target: 10,
          measure: (p, _) => _lessonsDone(p, _allLessons()),
        ),
        AppBadge(
          id: 'lessons-50',
          title: 'Grammar star',
          goal: 'Finish 50 lessons',
          icon: Icons.stars_rounded,
          target: 50,
          measure: (p, _) => _lessonsDone(p, _allLessons()),
        ),
        AppBadge(
          id: 'verb-master',
          title: 'Verb master',
          goal: 'Finish every verb lesson',
          icon: Icons.bolt_rounded,
          target: VerbLessons.all.isEmpty ? 30 : VerbLessons.all.length,
          measure: (p, _) => _lessonsDone(p, VerbLessons.all),
        ),
      ];

  /// The lessons whose practice counts toward the lesson badges.
  static List<GrammarLesson> _allLessons() => [
        ...GrammarLessons.all,
        ...VerbLessons.all,
        ...LinkingLessons.all,
        ...MistakeLessons.all,
        ...SentenceLessons.all,
        ...WorkLessons.all,
        ...FluencyLessons.all,
      ];

  static int _lessonsDone(ProgressController p, List<GrammarLesson> lessons) =>
      lessons
          .where((l) => lessonDone(p.grammarBest(l.id), l.questions.length))
          .length;

  int progressFor(ProgressController p, SrsController s) =>
      measure(p, s).clamp(0, target);

  bool earned(ProgressController p, SrsController s) => measure(p, s) >= target;

  /// The badges earned so far.
  static List<AppBadge> earnedBy(ProgressController p, SrsController s) => [
        for (final b in all)
          if (b.earned(p, s)) b
      ];
}
