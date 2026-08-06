import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/game_mode.dart';
import '../state/progress_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/game_mode_card.dart';
import '../widgets/stat_pill.dart';
import 'game_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<ProgressController>();

    if (!progress.isReady) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _Header(progress: progress)),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              sliver: SliverGrid(
                gridDelegate:
                    const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 260,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 0.92,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final mode = GameMode.values[index];
                    return GameModeCard(
                      mode: mode,
                      best: progress.bestScore(mode),
                      locked: false,
                      onTap: () => _startGame(context, mode),
                    );
                  },
                  childCount: GameMode.values.length,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _startGame(BuildContext context, GameMode mode) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GameScreen(mode: mode),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.progress});

  final ProgressController progress;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 46,
                width: 46,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppTheme.primary, AppTheme.accent],
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.auto_awesome_rounded,
                    color: Colors.white),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Sollunga',
                      style: Theme.of(context).textTheme.headlineMedium),
                  Text(
                    'Play your way to better English',
                    style: TextStyle(
                      color: AppTheme.ink.withOpacity(0.6),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              IconButton(
                tooltip: 'Reset progress',
                onPressed: () => _confirmReset(context),
                icon: const Icon(Icons.restart_alt_rounded),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              StatPill(
                icon: Icons.military_tech_rounded,
                label: 'Level',
                value: '${progress.level}',
                color: AppTheme.primary,
              ),
              const SizedBox(width: 10),
              StatPill(
                icon: Icons.bolt_rounded,
                label: 'Total XP',
                value: '${progress.xp}',
                color: AppTheme.accent,
              ),
              const SizedBox(width: 10),
              StatPill(
                icon: Icons.local_fire_department_rounded,
                label: 'Streak',
                value: '${progress.streak}',
                color: const Color(0xFFFF8A3D),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _LevelBar(progress: progress),
        ],
      ),
    );
  }

  Future<void> _confirmReset(BuildContext context) async {
    final controller = context.read<ProgressController>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset progress?'),
        content: const Text(
            'This clears your XP, level, streak and best scores.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (confirmed ?? false) {
      await controller.resetAll();
    }
  }
}

class _LevelBar extends StatelessWidget {
  const _LevelBar({required this.progress});

  final ProgressController progress;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Level ${progress.level}',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            Text(
              '${progress.xpIntoLevel} / ${progress.xpForNextLevel} XP',
              style: TextStyle(
                color: AppTheme.ink.withOpacity(0.55),
                fontSize: 12.5,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: progress.levelProgress,
            minHeight: 12,
            backgroundColor: AppTheme.primary.withOpacity(0.12),
            valueColor:
                const AlwaysStoppedAnimation<Color>(AppTheme.primary),
          ),
        ),
      ],
    );
  }
}
