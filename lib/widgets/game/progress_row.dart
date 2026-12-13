import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

/// The bar across the top of a round: how far along it is and how many
/// answers were right.
class GameProgressRow extends StatelessWidget {
  const GameProgressRow({
    super.key,
    required this.index,
    required this.total,
    required this.correct,
    required this.color,
  });

  final int index;
  final int total;
  final int correct;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: total == 0 ? 0 : index / total),
              duration: const Duration(milliseconds: 350),
              builder: (context, value, _) => LinearProgressIndicator(
                value: value,
                minHeight: 10,
                backgroundColor: color.withOpacity(0.15),
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          '${index + 1}/$total',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        const SizedBox(width: 12),
        Row(
          children: [
            const Icon(Icons.check_circle_rounded,
                color: AppTheme.correct, size: 18),
            const SizedBox(width: 4),
            Text('$correct',
                style: const TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
      ],
    );
  }
}
