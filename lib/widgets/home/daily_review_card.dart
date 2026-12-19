import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

/// The home card that starts a review of the words that are due.
class DailyReviewCard extends StatelessWidget {
  const DailyReviewCard({
    super.key,
    required this.dueCount,
    required this.learned,
    required this.mastered,
    required this.total,
    required this.onPlay,
    this.roundSize = 8,
  });

  /// Words in one review round.
  final int roundSize;

  final int dueCount;
  final int learned;
  final int mastered;
  final int total;
  final VoidCallback onPlay;

  /// The badge text: how many words today's review has, not every word
  /// that could be reviewed, which looks scary to a new learner.
  static String badge(int dueCount, int roundSize) {
    if (dueCount <= 0) return 'All caught up';
    final today = dueCount < roundSize ? dueCount : roundSize;
    return '$today words today';
  }

  @override
  Widget build(BuildContext context) {
    final ink = Theme.of(context).colorScheme.onSurface;
    final muted = AppTheme.muted(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPlay,
        borderRadius: BorderRadius.circular(AppTheme.radius),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppTheme.radius),
            color: AppTheme.card(context),
            border: Border.all(color: AppTheme.primary.withOpacity(0.18)),
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.psychology_rounded,
                      color: AppTheme.readable(context, AppTheme.primary),
                      size: 26),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Daily Review',
                      style: TextStyle(
                        color: ink,
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppTheme.primary.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(AppTheme.radius),
                      ),
                      child: Text(
                        badge(dueCount, roundSize),
                        key: const Key('review-badge'),
                        maxLines: 2,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppTheme.readable(context, AppTheme.primary),
                          fontWeight: FontWeight.w700,
                          fontSize: 12.5,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Smart practice that brings back the words you find '
                'trickiest, right when you are about to forget them.',
                style: TextStyle(
                  color: muted,
                  fontSize: 13,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: 20,
                      runSpacing: 8,
                      children: [
                        MiniStat(label: 'Learned', value: '$learned/$total'),
                        MiniStat(label: 'Mastered', value: '$mastered'),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  const CircleAvatar(
                    backgroundColor: AppTheme.primary,
                    radius: 22,
                    child: Icon(Icons.play_arrow_rounded,
                        color: Colors.white, size: 28),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A small number with a label under it, on the review card.
class MiniStat extends StatelessWidget {
  const MiniStat({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 16,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: AppTheme.muted(context),
            fontSize: 11.5,
          ),
        ),
      ],
    );
  }
}
