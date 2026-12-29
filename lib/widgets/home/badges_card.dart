import 'package:flutter/material.dart';

import '../../models/badge.dart';
import '../../state/progress_controller.dart';
import '../../state/srs_controller.dart';
import '../../theme/app_theme.dart';

/// Every badge, earned ones in colour and the rest with how far along the
/// learner is.
class BadgesCard extends StatelessWidget {
  const BadgesCard(
      {super.key, required this.progress, required this.srs, this.limit});

  final ProgressController progress;
  final SrsController srs;

  /// Show only this many: the badges nearest to being earned, then earned
  /// ones. Null shows every badge.
  final int? limit;

  /// The badges to show, nearest to being earned first when [limit] is set.
  List<AppBadge> _shown() {
    final all = AppBadge.all;
    final n = limit;
    if (n == null) return all;
    double share(AppBadge b) => b.progressFor(progress, srs) / b.target;
    final open = all.where((b) => !b.earned(progress, srs)).toList()
      ..sort((a, b) => share(b).compareTo(share(a)));
    final earned = all.where((b) => b.earned(progress, srs));
    return [...open, ...earned].take(n).toList();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      final perRow = box.maxWidth >= 520 ? 3 : 2;
      final width = (box.maxWidth - 10 * (perRow - 1)) / perRow;
      // Rows of equal-height tiles, so a longer goal doesn't stagger them.
      final all = _shown();
      return Column(
        children: [
          for (var start = 0; start < all.length; start += perRow)
            Padding(
              padding: EdgeInsets.only(top: start == 0 ? 0 : 10),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = start; i < start + perRow; i++) ...[
                      if (i > start) const SizedBox(width: 10),
                      SizedBox(
                        width: width,
                        child: i < all.length
                            ? _BadgeTile(all[i], progress, srs)
                            : null,
                      ),
                    ],
                  ],
                ),
              ),
            ),
        ],
      );
    });
  }
}

class _BadgeTile extends StatelessWidget {
  const _BadgeTile(this.badge, this.progress, this.srs);

  final AppBadge badge;
  final ProgressController progress;
  final SrsController srs;

  @override
  Widget build(BuildContext context) {
    final earned = badge.earned(progress, srs);
    final have = badge.progressFor(progress, srs);
    final color = earned
        ? AppTheme.readable(context, AppTheme.streakColor)
        : AppTheme.muted(context);
    return Semantics(
      label:
          '${badge.title}: ${earned ? 'earned' : '${badge.goal}, $have of ${badge.target}'}',
      excludeSemantics: true,
      child: Container(
        key: Key('badge-${badge.id}'),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppTheme.card(context),
          borderRadius: BorderRadius.circular(AppTheme.radius),
          border: Border.all(
            color: earned
                ? AppTheme.streakColor.withOpacity(0.6)
                : Colors.transparent,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(earned ? badge.icon : Icons.lock_outline_rounded,
                color: color, size: 26),
            const SizedBox(height: 6),
            Text(badge.title,
                style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 2),
            Text(
              earned ? 'Earned' : '${badge.goal}: $have of ${badge.target}',
              style: TextStyle(color: AppTheme.muted(context), fontSize: 12.5),
            ),
          ],
        ),
      ),
    );
  }
}
