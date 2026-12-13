import 'package:flutter/material.dart';

import '../../state/progress_controller.dart';
import '../../theme/app_theme.dart';
import '../stat_pill.dart';

/// Level, total XP and day streak, side by side.
class HomeStatsRow extends StatelessWidget {
  const HomeStatsRow({super.key, required this.progress});

  final ProgressController progress;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: StatPill(
            icon: Icons.military_tech_rounded,
            label: 'Level',
            value: '${progress.level}',
            color: AppTheme.primary,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: StatPill(
            icon: Icons.bolt_rounded,
            label: 'Total XP',
            value: '${progress.xp}',
            color: AppTheme.accent,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: StatPill(
            icon: Icons.local_fire_department_rounded,
            label: 'Day streak',
            value: '${progress.dayStreak}',
            color: AppTheme.streakColor,
          ),
        ),
      ],
    );
  }
}

/// The current level and how much XP is left to reach the next one.
class LevelBar extends StatelessWidget {
  const LevelBar({super.key, required this.progress});

  final ProgressController progress;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text('Level ${progress.level}',
                  style: const TextStyle(fontWeight: FontWeight.w700)),
            ),
            const SizedBox(width: 8),
            Text(
              '${progress.xpIntoLevel} / ${progress.xpForNextLevel} XP',
              style: TextStyle(color: AppTheme.muted(context), fontSize: 13),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: progress.levelProgress),
            duration: const Duration(milliseconds: 500),
            builder: (context, value, _) => LinearProgressIndicator(
              value: value,
              minHeight: 12,
              backgroundColor: AppTheme.primary.withOpacity(0.15),
              valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primary),
            ),
          ),
        ),
      ],
    );
  }
}

/// Today's XP against the daily goal, with a note about the streak.
class DailyGoalBar extends StatelessWidget {
  const DailyGoalBar({super.key, required this.progress});

  final ProgressController progress;

  @override
  Widget build(BuildContext context) {
    final met = progress.dailyGoalMet;
    final streak = progress.dayStreak;
    final String note;
    if (met) {
      note = 'Goal met! Come back tomorrow to keep your streak.';
    } else if (!progress.playedToday && progress.freezeSavedYesterday) {
      note = 'A streak freeze saved your $streak-day streak yesterday. '
          'Play a round today to keep it going.';
    } else if (!progress.playedToday && streak > 0) {
      note = 'Play a round today to keep your $streak-day streak.';
    } else {
      note = 'Earn ${ProgressController.dailyGoalXp} XP a day to build '
          'the habit.';
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Row(
                children: [
                  Icon(
                    met ? Icons.check_circle_rounded : Icons.flag_rounded,
                    size: 18,
                    color: met ? AppTheme.correct : AppTheme.streakColor,
                  ),
                  const SizedBox(width: 6),
                  const Flexible(
                    child: Text('Daily goal',
                        style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${progress.todayXp} / ${ProgressController.dailyGoalXp} XP',
              style: TextStyle(color: AppTheme.muted(context), fontSize: 13),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: progress.dailyGoalProgress,
            minHeight: 8,
            backgroundColor: AppTheme.streakColor.withOpacity(0.15),
            valueColor: AlwaysStoppedAnimation<Color>(
                met ? AppTheme.correct : AppTheme.streakColor),
            semanticsLabel: 'Daily goal',
          ),
        ),
        const SizedBox(height: 6),
        Text(
          note,
          style: TextStyle(color: AppTheme.muted(context), fontSize: 13),
        ),
      ],
    );
  }
}
