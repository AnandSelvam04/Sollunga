import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// The big round microphone button used in speaking practice.
class MicButton extends StatelessWidget {
  const MicButton({
    super.key,
    required this.listening,
    required this.onPressed,
    required this.color,
  });

  final bool listening;
  final VoidCallback? onPressed;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: listening ? 'Stop listening' : 'Start speaking',
      excludeSemantics: true,
      child: Material(
        shape: const CircleBorder(),
        color: onPressed == null
            ? AppTheme.divider(context)
            : listening
                ? AppTheme.wrong
                : color,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: SizedBox(
            width: 84,
            height: 84,
            child: Icon(
              listening ? Icons.stop_rounded : Icons.mic_rounded,
              color: Colors.white,
              size: 40,
            ),
          ),
        ),
      ),
    );
  }
}

/// A green or red box that tells the learner how an answer went.
class FeedbackBox extends StatelessWidget {
  const FeedbackBox({
    super.key,
    required this.passed,
    required this.text,
    this.textKey,
  });

  final bool passed;
  final String text;
  final Key? textKey;

  @override
  Widget build(BuildContext context) {
    final color = passed ? AppTheme.correct : AppTheme.wrong;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(passed ? Icons.check_circle_rounded : Icons.info_rounded,
              color: color),
          const SizedBox(width: 10),
          Expanded(child: Text(text, key: textKey)),
        ],
      ),
    );
  }
}

/// Shown instead of a speaking screen when the phone cannot listen.
class NoMicMessage extends StatelessWidget {
  const NoMicMessage({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.mic_off_rounded,
                size: 56, color: AppTheme.muted(context)),
            const SizedBox(height: 16),
            const Text(
              'Speaking practice needs the microphone and speech recognition. '
              'Allow microphone access for Sollunga in your phone settings. '
              'On Android, the Google app also needs to be installed.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
