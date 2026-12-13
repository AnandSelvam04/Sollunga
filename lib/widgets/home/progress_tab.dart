import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app_version.dart';
import '../../models/game_mode.dart';
import '../../screens/backup_screen.dart';
import '../../state/progress_controller.dart';
import '../../state/srs_controller.dart';
import '../../theme/app_theme.dart';
import 'progress_summary.dart';
import 'section_title.dart';
import 'streak_widgets.dart';

/// The Progress tab: the learner's numbers and best scores, backing up or
/// resetting progress, and the app's version.
class ProgressTab extends StatelessWidget {
  const ProgressTab({super.key});

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<ProgressController>();
    final srs = context.watch<SrsController>();
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: [
        Text('Your progress',
            style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 16),
        HomeStatsRow(progress: progress),
        const SizedBox(height: 16),
        LevelBar(progress: progress),
        const SizedBox(height: 20),
        _FactsCard(facts: [
          ('Best day streak', '${progress.bestDayStreak} days'),
          ('Words practised', '${srs.learnedCount}'),
          ('Words mastered', '${srs.masteredCount}'),
          ("Today's XP", '${progress.todayXp}'),
        ]),
        const SizedBox(height: 12),
        StreakFreezeCard(progress: progress),
        const SizedBox(height: 24),
        const SectionTitle(title: 'Best scores'),
        const SizedBox(height: 10),
        _FactsCard(facts: [
          for (final mode in GameMode.values)
            (
              mode.title,
              progress.isModeUnlocked(mode)
                  ? '${progress.bestScore(mode)}'
                  : 'Level ${mode.unlockLevel}',
            ),
        ]),
        const SizedBox(height: 24),
        const SectionTitle(title: 'Your data'),
        const SizedBox(height: 10),
        _Tile(
          key: const Key('home-backup'),
          leading: const Icon(Icons.cloud_upload_outlined),
          title: const Text('Back up progress'),
          subtitle: const Text('Copy it as text, or restore it on a new phone'),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const BackupScreen()),
          ),
        ),
        const SizedBox(height: 10),
        _Tile(
          key: const Key('progress-reset'),
          leading: const Icon(Icons.restart_alt_rounded),
          title: const Text('Reset progress'),
          subtitle: const Text('Start again from level 1'),
          onTap: () => _confirmReset(context),
        ),
        const SizedBox(height: 24),
        const SectionTitle(title: 'About'),
        const SizedBox(height: 10),
        _Tile(
          key: const Key('about-version'),
          leading: const Icon(Icons.info_outline_rounded),
          title: const Text('Sollunga'),
          subtitle:
              const Text('${AppVersion.label} (build ${AppVersion.build})'),
          onTap: () => showLicensePage(
            context: context,
            applicationName: 'Sollunga',
            applicationVersion: AppVersion.label,
          ),
        ),
      ],
    );
  }

  Future<void> _confirmReset(BuildContext context) async {
    final progressCtrl = context.read<ProgressController>();
    final srs = context.read<SrsController>();
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset progress?'),
        content: const Text(
            'This clears your XP, level, streaks, daily goal, best scores and '
            'review history. Back up first if you might want them again.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const Key('reset-confirm'),
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.wrong,
              minimumSize: const Size(0, 44),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (confirmed ?? false) {
      await progressCtrl.resetAll();
      await srs.resetAll();
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Progress reset.')));
    }
  }
}

/// A card of label and value rows.
class _FactsCard extends StatelessWidget {
  const _FactsCard({required this.facts});

  final List<(String, String)> facts;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.card(context),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          for (final (i, (label, value)) in facts.indexed) ...[
            if (i > 0) Divider(height: 1, color: AppTheme.divider(context)),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                children: [
                  Expanded(child: Text(label)),
                  Text(value,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// A tappable row on a card, with an icon and a chevron.
class _Tile extends StatelessWidget {
  const _Tile({
    super.key,
    required this.leading,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final Widget leading;
  final Widget title;
  final Widget subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: IconTheme.merge(
          data: IconThemeData(
              color: AppTheme.readable(context, AppTheme.primary)),
          child: leading,
        ),
        title: DefaultTextStyle.merge(
          style: const TextStyle(fontWeight: FontWeight.w600),
          child: title,
        ),
        subtitle: subtitle,
        trailing: const Icon(Icons.chevron_right_rounded),
        minVerticalPadding: 12,
        onTap: onTap,
      ),
    );
  }
}
