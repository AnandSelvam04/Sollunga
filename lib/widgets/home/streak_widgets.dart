import 'package:flutter/material.dart';

import '../../state/progress_controller.dart';
import '../../theme/app_theme.dart';

/// On the Today tab: a button that counts today for the day streak without
/// finishing a round, with a confirm step. Once today counts, it shows that
/// instead.
class MarkTodayDone extends StatelessWidget {
  const MarkTodayDone({super.key, required this.progress});

  final ProgressController progress;

  @override
  Widget build(BuildContext context) {
    if (progress.playedToday) {
      return Row(
        key: const Key('today-done'),
        children: [
          const Icon(Icons.check_circle_rounded,
              size: 18, color: AppTheme.correct),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              'Today counts for your streak.',
              style: TextStyle(color: AppTheme.muted(context), fontSize: 13),
            ),
          ),
        ],
      );
    }
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: TextButton.icon(
        key: const Key('today-mark-done'),
        onPressed: () => _confirm(context),
        icon: const Icon(Icons.task_alt_rounded),
        label: const Text('Mark today as done'),
      ),
    );
  }

  Future<void> _confirm(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Mark today as done?'),
        content: const Text(
          'Use this on a day you practised English another way. '
          'Today will count for your streak, but you won\'t earn XP.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const Key('mark-done-confirm'),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Mark as done'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    await progress.markTodayComplete();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text('Today is done. Your streak is ${progress.dayStreak} '
            '${progress.dayStreak == 1 ? 'day' : 'days'}.'),
      ));
  }
}

/// On the Progress tab: how many streak freezes are left this week.
class StreakFreezeCard extends StatelessWidget {
  const StreakFreezeCard({super.key, required this.progress});

  final ProgressController progress;

  @override
  Widget build(BuildContext context) {
    final left = progress.freezesLeft;
    final color = AppTheme.readable(context, AppTheme.primary);
    return Container(
      key: const Key('streak-freeze'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.card(context),
        borderRadius: BorderRadius.circular(AppTheme.radius),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.ac_unit_rounded, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  left > 0
                      ? 'Streak freeze: $left left this week'
                      : 'Streak freeze: used this week',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  'If you miss one day, a streak freeze keeps your streak '
                  'going. You get ${ProgressController.freezesPerWeek} each '
                  'week, and it is used by itself.',
                  style:
                      TextStyle(color: AppTheme.muted(context), fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
