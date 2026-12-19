import 'package:flutter/material.dart';

import '../../models/question.dart';
import '../../theme/app_theme.dart';

/// The text box for modes where the answer is typed (scramble and
/// spelling), with the right answer shown after a wrong one.
class TypedAnswer extends StatelessWidget {
  const TypedAnswer({
    super.key,
    required this.controller,
    required this.answered,
    required this.question,
    required this.onSubmit,
  });

  final TextEditingController controller;
  final bool answered;
  final Question question;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final isRight = answered && question.isCorrect(controller.text);
    Color borderColor = AppTheme.divider(context);
    if (answered) {
      borderColor = isRight ? AppTheme.correct : AppTheme.wrong;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: controller,
          enabled: !answered,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => onSubmit(),
          autocorrect: false,
          enableSuggestions: false,
          textCapitalization: TextCapitalization.none,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.5,
          ),
          decoration: InputDecoration(
            hintText: 'Type your answer',
            filled: true,
            fillColor: AppTheme.card(context),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppTheme.radius),
              borderSide: BorderSide(color: borderColor, width: 1.5),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppTheme.radius),
              borderSide: const BorderSide(color: AppTheme.primary, width: 2),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppTheme.radius),
              borderSide: BorderSide(color: borderColor, width: 2),
            ),
          ),
        ),
        if (answered && !isRight) ...[
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.info_outline_rounded,
                  color: AppTheme.wrong, size: 18),
              const SizedBox(width: 6),
              Text(
                'Correct answer: ${question.answer}',
                style: const TextStyle(
                  color: AppTheme.wrong,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
