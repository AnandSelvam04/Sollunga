import 'package:flutter/material.dart';

import '../../screens/today_plan_screen.dart';
import '../../theme/app_theme.dart';

/// The home card for today's plan, with how many parts are done.
class TodayPlanCard extends StatelessWidget {
  const TodayPlanCard({
    super.key,
    required this.done,
    required this.total,
    required this.onTap,
    this.next,
  });

  final int done;
  final int total;

  /// What to do next, such as "Review words", or null when all is done.
  final String? next;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final finished = done >= total;
    return Material(
      key: const Key('home-plan'),
      borderRadius: BorderRadius.circular(AppTheme.radius + 6),
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: TodayPlanScreen.colors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      finished
                          ? Icons.emoji_events_rounded
                          : Icons.today_rounded,
                      color: Colors.white,
                      size: 26,
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        "Today's path",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 22,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '$done/$total',
                      key: const Key('home-plan-count'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 17,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  finished
                      ? 'All done for today. Come back tomorrow!'
                      : next == null
                          ? '$total short steps, in order'
                          : 'Up next: $next',
                  key: const Key('home-plan-next'),
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                ),
                const SizedBox(height: 4),
                Text(
                  'About 5 to 10 minutes',
                  style: TextStyle(
                      color: Colors.white.withOpacity(0.85), fontSize: 13),
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: total == 0 ? 0 : done / total,
                    minHeight: 8,
                    color: Colors.white,
                    backgroundColor: Colors.white.withOpacity(0.3),
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        finished
                            ? 'See today'
                            : done == 0
                                ? 'Start'
                                : 'Continue',
                        style: TextStyle(
                          color: TodayPlanScreen.colors.last,
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(Icons.arrow_forward_rounded,
                          size: 18, color: TodayPlanScreen.colors.last),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
