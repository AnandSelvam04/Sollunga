import 'package:flutter/material.dart';

import '../../models/question.dart';
import '../../theme/app_theme.dart';

/// The multiple-choice answers for a question.
class ChoiceList extends StatelessWidget {
  const ChoiceList({
    super.key,
    required this.question,
    required this.selected,
    required this.answered,
    required this.onTap,
  });

  final Question question;
  final String? selected;
  final bool answered;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final option in question.options)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: OptionButton(
              text: option,
              state: _stateFor(option),
              onTap: answered ? null : () => onTap(option),
            ),
          ),
      ],
    );
  }

  OptionState _stateFor(String option) {
    if (!answered) return OptionState.idle;
    if (question.isCorrect(option)) return OptionState.correct;
    if (option == selected) return OptionState.wrong;
    return OptionState.dimmed;
  }
}

/// How an answer button looks: before answering, or right, wrong or not
/// chosen afterwards.
enum OptionState { idle, correct, wrong, dimmed }

/// One answer button.
class OptionButton extends StatelessWidget {
  const OptionButton({
    super.key,
    required this.text,
    required this.state,
    required this.onTap,
  });

  final String text;
  final OptionState state;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final onSurface = Theme.of(context).colorScheme.onSurface;
    Color border = AppTheme.divider(context);
    Color bg = AppTheme.card(context);
    Color fg = onSurface;
    IconData? trailing;

    switch (state) {
      case OptionState.idle:
        break;
      case OptionState.correct:
        border = AppTheme.correct;
        bg = AppTheme.correct.withOpacity(0.15);
        fg = AppTheme.correct;
        trailing = Icons.check_circle_rounded;
      case OptionState.wrong:
        border = AppTheme.wrong;
        bg = AppTheme.wrong.withOpacity(0.15);
        fg = AppTheme.wrong;
        trailing = Icons.cancel_rounded;
      case OptionState.dimmed:
        fg = onSurface.withOpacity(0.4);
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppTheme.radius),
        border: Border.all(color: border, width: 1.5),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppTheme.radius),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    text,
                    style: TextStyle(
                      color: fg,
                      fontSize: 15.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (trailing != null) Icon(trailing, color: border),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
