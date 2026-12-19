import 'package:flutter/material.dart';

import '../../state/progress_controller.dart';
import '../../theme/app_theme.dart';

/// Bars of XP for the last seven days, with a line at the daily goal.
class WeekChart extends StatelessWidget {
  const WeekChart({super.key, required this.progress});

  final ProgressController progress;

  static const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const double _barArea = 96;

  @override
  Widget build(BuildContext context) {
    final days = progress.xpByDay();
    final goal = progress.dailyGoal;
    final top = [goal, for (final d in days) d.$2]
        .reduce((a, b) => a > b ? a : b)
        .toDouble();
    final goalY = _barArea * goal / top;
    final met = progress.goalDaysThisWeek;
    return Semantics(
      label: 'XP in the last 7 days: '
          '${[
        for (final d in days) '${_days[d.$1.weekday - 1]} ${d.$2}'
      ].join(', ')}. '
          'Goal met on $met of 7 days.',
      excludeSemantics: true,
      child: Container(
        key: const Key('week-chart'),
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
        decoration: BoxDecoration(
          color: AppTheme.card(context),
          borderRadius: BorderRadius.circular(AppTheme.radius),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Goal met on $met of the last 7 days',
                style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            SizedBox(
              height: _barArea,
              child: Stack(
                children: [
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: goalY,
                    child: Container(
                        height: 1.5,
                        color: AppTheme.streakColor.withOpacity(0.7)),
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (final d in days)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 5),
                            child: Container(
                              height: d.$2 == 0
                                  ? 3
                                  : (_barArea * d.$2 / top).clamp(3, _barArea),
                              decoration: BoxDecoration(
                                color: d.$2 >= goal
                                    ? AppTheme.correct
                                    : AppTheme.primary
                                        .withOpacity(d.$2 == 0 ? 0.2 : 0.75),
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                for (final d in days)
                  Expanded(
                    child: Text(
                      _days[d.$1.weekday - 1],
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.clip,
                      style: TextStyle(
                          color: AppTheme.muted(context), fontSize: 12),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
