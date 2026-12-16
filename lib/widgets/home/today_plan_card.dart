import 'package:flutter/material.dart';

import '../../screens/today_plan_screen.dart';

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
      borderRadius: BorderRadius.circular(24),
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
            padding: const EdgeInsets.all(20),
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
                          fontSize: 19,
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
                  style: const TextStyle(color: Colors.white),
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}
