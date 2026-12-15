import 'package:flutter/material.dart';

import '../state/progress_controller.dart';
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

  static final List<AppBadge> all = [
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
  ];

  int progressFor(ProgressController p, SrsController s) =>
      measure(p, s).clamp(0, target);

  bool earned(ProgressController p, SrsController s) => measure(p, s) >= target;

  /// The badges earned so far.
  static List<AppBadge> earnedBy(ProgressController p, SrsController s) => [
        for (final b in all)
          if (b.earned(p, s)) b
      ];
}
