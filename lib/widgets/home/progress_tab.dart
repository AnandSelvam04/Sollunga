import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app_version.dart';
import '../../models/game_mode.dart';
import '../../models/badge.dart';
import '../../screens/backup_screen.dart';
import '../../screens/badges_screen.dart';
import '../../screens/tricky_words_screen.dart';
import '../../services/speaker.dart';
import '../../state/progress_controller.dart';
import '../../state/lesson_mistakes.dart';
import '../../state/srs_controller.dart';
import '../../state/voice_settings.dart';
import '../../theme/app_theme.dart';
import 'progress_summary.dart';
import 'badges_card.dart';
import 'fun_cards.dart';
import 'section_title.dart';
import 'streak_widgets.dart';
import 'week_chart.dart';

/// The Progress tab: the learner's numbers and best scores, backing up or
/// resetting progress, and the app's version.
class ProgressTab extends StatelessWidget {
  const ProgressTab({super.key});

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<ProgressController>();
    final srs = context.watch<SrsController>();
    final voice = context.watch<VoiceSettings?>();
    final tricky = srs.trickyCount;
    final earned = AppBadge.earnedBy(progress, srs).length;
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
        const SectionTitle(title: 'This week'),
        const SizedBox(height: 10),
        WeekChart(progress: progress),
        const SizedBox(height: 12),
        Text('Daily goal', style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 6),
        SizedBox(
          width: double.infinity,
          child: SegmentedButton<int>(
            key: const Key('goal-picker'),
            showSelectedIcon: false,
            segments: [
              for (final xp in ProgressController.dailyGoalChoices)
                ButtonSegment(
                  value: xp,
                  label: Text('$xp XP', key: Key('goal-$xp')),
                ),
            ],
            selected: {progress.dailyGoal},
            onSelectionChanged: (v) => progress.setDailyGoal(v.first),
          ),
        ),
        const SizedBox(height: 24),
        const SectionTitle(title: 'Last week'),
        const SizedBox(height: 10),
        WeeklyRecapCard(progress: progress),
        const SizedBox(height: 24),
        const SectionTitle(title: 'Your words'),
        const SizedBox(height: 10),
        _Tile(
          key: const Key('progress-tricky'),
          leading: const Icon(Icons.psychology_alt_rounded),
          title: const Text('Tricky words'),
          subtitle: Text(tricky == 0
              ? 'Words you miss will show up here'
              : '$tricky ${tricky == 1 ? 'word' : 'words'} to hear and practise'),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const TrickyWordsScreen()),
          ),
        ),
        const SizedBox(height: 24),
        SectionTitle(
          title: 'Badges',
          trailing: '$earned of ${AppBadge.all.length}',
        ),
        const SizedBox(height: 10),
        BadgesCard(progress: progress, srs: srs, limit: 6),
        const SizedBox(height: 8),
        TextButton.icon(
          key: const Key('badges-all'),
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const BadgesScreen()),
          ),
          icon: const Icon(Icons.emoji_events_rounded),
          label: Text('See all ${AppBadge.all.length} badges'),
        ),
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
        if (voice != null) ...[
          const SectionTitle(title: 'Reading voice'),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<VoiceSpeed>(
              key: const Key('speed-picker'),
              showSelectedIcon: false,
              segments: [
                for (final speed in VoiceSpeed.values)
                  ButtonSegment(
                    value: speed,
                    label: Text(speed.label, key: Key('speed-${speed.name}')),
                  ),
              ],
              selected: {voice.speed},
              onSelectionChanged: (v) async {
                await voice.setSpeed(v.first);
                if (context.mounted) {
                  context
                      .read<Speaker>()
                      .speak('This is how fast I will read.');
                }
              },
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'How fast words and sentences are read aloud. In lessons, tap '
            'any word in an example to hear it.',
            style: TextStyle(color: AppTheme.muted(context), fontSize: 13),
          ),
          const SizedBox(height: 24),
        ],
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
    final mistakes = context.read<LessonMistakes?>();
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset progress?'),
        content: const Text(
            'This clears your XP, level, streaks, best scores, review '
            'history and lesson mistakes. Your daily goal and reading speed '
            'stay. Back up first if you might want them again.'),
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
      await mistakes?.resetAll();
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
        borderRadius: BorderRadius.circular(AppTheme.radius),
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
