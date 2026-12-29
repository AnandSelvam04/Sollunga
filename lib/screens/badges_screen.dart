import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/badge.dart';
import '../state/progress_controller.dart';
import '../state/srs_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/home/badges_card.dart';

/// Every badge on one page: the ones earned, and how far along the rest are.
class BadgesScreen extends StatelessWidget {
  const BadgesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<ProgressController>();
    final srs = context.watch<SrsController>();
    final earned = AppBadge.earnedBy(progress, srs).length;
    return Scaffold(
      appBar: AppBar(title: const Text('Badges')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          Text('$earned of ${AppBadge.all.length} earned',
              key: const Key('badges-count'),
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(
              'Practise every day, finish lessons and the story, and beat '
              'your speed round score to earn more.',
              style: TextStyle(color: AppTheme.muted(context))),
          const SizedBox(height: 16),
          BadgesCard(progress: progress, srs: srs),
        ],
      ),
    );
  }
}
