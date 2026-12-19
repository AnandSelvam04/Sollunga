import 'package:flutter/material.dart';

import '../../models/question.dart';
import '../../theme/app_theme.dart';

/// The tap-to-arrange input for the sentence-builder mode. The player taps
/// words from the bank to build a sentence in the answer tray, and taps words
/// in the tray to send them back.
class SentenceBuilder extends StatelessWidget {
  const SentenceBuilder({
    super.key,
    required this.question,
    required this.order,
    required this.answered,
    required this.isCorrect,
    required this.onAdd,
    required this.onRemoveAt,
  });

  final Question question;
  final List<int> order;
  final bool answered;
  final bool isCorrect;
  final ValueChanged<int> onAdd;
  final ValueChanged<int> onRemoveAt;

  @override
  Widget build(BuildContext context) {
    final tokens = question.tokens;
    final used = order.toSet();

    Color trayBorder = AppTheme.divider(context);
    if (answered) trayBorder = isCorrect ? AppTheme.correct : AppTheme.wrong;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Answer tray.
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 72),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppTheme.card(context),
            borderRadius: BorderRadius.circular(AppTheme.radius),
            border: Border.all(color: trayBorder, width: 1.5),
          ),
          child: order.isEmpty
              ? Text(
                  'Tap the words below to build a sentence',
                  style: TextStyle(color: AppTheme.muted(context)),
                )
              : Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (var pos = 0; pos < order.length; pos++)
                      WordChip(
                        label: tokens[order[pos]],
                        filled: true,
                        onTap: answered ? null : () => onRemoveAt(pos),
                      ),
                  ],
                ),
        ),
        if (answered && !isCorrect) ...[
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.info_outline_rounded,
                  color: AppTheme.wrong, size: 18),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Correct: ${question.answer}',
                  style: const TextStyle(
                    color: AppTheme.wrong,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 14),
        // Word bank.
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (var i = 0; i < tokens.length; i++)
              if (!used.contains(i))
                WordChip(
                  label: tokens[i],
                  filled: false,
                  onTap: answered ? null : () => onAdd(i),
                ),
          ],
        ),
      ],
    );
  }
}

/// One word in the sentence builder, in the tray ([filled]) or the bank.
class WordChip extends StatelessWidget {
  const WordChip({
    super.key,
    required this.label,
    required this.filled,
    required this.onTap,
  });

  final String label;
  final bool filled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: filled ? AppTheme.primary : scheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Text(
            label,
            style: TextStyle(
              color: filled ? Colors.white : scheme.onSurface,
              fontWeight: FontWeight.w600,
              fontSize: 15.5,
            ),
          ),
        ),
      ),
    );
  }
}
