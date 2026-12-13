import 'package:flutter/material.dart';

/// The button under the answers: check the answer, go to the next
/// question, or see the results.
class GameBottomBar extends StatelessWidget {
  const GameBottomBar({
    super.key,
    required this.answered,
    required this.isLast,
    required this.showCheck,
    required this.canCheck,
    required this.onCheck,
    required this.onNext,
  });

  final bool answered;
  final bool isLast;
  final bool showCheck;
  final bool canCheck;
  final VoidCallback onCheck;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    if (answered) {
      return FilledButton.icon(
        onPressed: onNext,
        icon: Icon(
            isLast ? Icons.emoji_events_rounded : Icons.arrow_forward_rounded),
        label: Text(isLast ? 'See results' : 'Next question'),
      );
    }
    if (showCheck) {
      return FilledButton.icon(
        onPressed: canCheck ? onCheck : null,
        icon: const Icon(Icons.check_rounded),
        label: const Text('Check answer'),
      );
    }
    // Multiple-choice, not yet answered: tap an option.
    return const SizedBox(height: 56);
  }
}
