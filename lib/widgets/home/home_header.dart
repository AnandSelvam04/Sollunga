import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../screens/backup_screen.dart';
import '../../state/progress_controller.dart';
import '../../state/srs_controller.dart';
import '../../theme/app_theme.dart';

/// The top of the home page: the app name and the backup and reset buttons.
class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key, required this.progress});

  final ProgressController progress;

  @override
  Widget build(BuildContext context) {
    return Row(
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
          child: const Icon(Icons.auto_awesome_rounded, color: Colors.white),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Sollunga',
                  style: Theme.of(context).textTheme.headlineMedium),
              Text(
                'Play your way to better English',
                style: TextStyle(color: AppTheme.muted(context), fontSize: 13),
              ),
            ],
          ),
        ),
        IconButton(
          key: const Key('home-backup'),
          tooltip: 'Back up progress',
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const BackupScreen()),
          ),
          icon: const Icon(Icons.cloud_upload_outlined),
        ),
        IconButton(
          tooltip: 'Reset progress',
          onPressed: () => _confirmReset(context),
          icon: const Icon(Icons.restart_alt_rounded),
        ),
      ],
    );
  }

  Future<void> _confirmReset(BuildContext context) async {
    final progressCtrl = context.read<ProgressController>();
    final srs = context.read<SrsController>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset progress?'),
        content: const Text(
            'This clears your XP, level, streaks, daily goal, best scores and '
            'review history.'),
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
      await progressCtrl.resetAll();
      await srs.resetAll();
    }
  }
}
