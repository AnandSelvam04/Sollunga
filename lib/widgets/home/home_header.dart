import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

/// The top of the Today tab: the app's mark and name, and a greeting for
/// the time of day.
class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key, this.now});

  /// The time used for the greeting; the current time when null.
  final DateTime? now;

  /// "Good morning", "Good afternoon" or "Good evening" for [time].
  static String greetingFor(DateTime time) {
    if (time.hour < 12) return 'Good morning';
    if (time.hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        ExcludeSemantics(
          child: Container(
            height: 48,
            width: 48,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.primary, AppTheme.accent],
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.auto_awesome_rounded, color: Colors.white),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Sollunga',
                  style: Theme.of(context).textTheme.headlineMedium),
              Text(
                '${greetingFor(now ?? DateTime.now())}! Play your way to '
                'better English.',
                style: TextStyle(color: AppTheme.muted(context), fontSize: 14),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
