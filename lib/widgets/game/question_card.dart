import 'package:flutter/material.dart';

import '../../models/game_mode.dart';
import '../../models/question.dart';

/// Reads [text] aloud, slowly when [slow] is true.
typedef ListenCallback = void Function(String text, {bool slow});

/// The card at the top of a round: what kind of question it is, the word,
/// scrambled letters or sentence to work with, a hint, and buttons to hear
/// the word.
class QuestionCard extends StatelessWidget {
  const QuestionCard({
    super.key,
    required this.question,
    required this.colors,
    required this.onListen,
  });

  final Question question;
  final List<Color> colors;
  final ListenCallback onListen;

  /// Modes where hearing the word helps without giving the answer away.
  /// (Scramble and fill-in would be solved by listening, so they stay quiet
  /// until the learner has answered.)
  bool get _canListen => switch (question.mode) {
        GameMode.meaning ||
        GameMode.synonym ||
        GameMode.sentence ||
        GameMode.spelling =>
          true,
        GameMode.scramble || GameMode.fillBlank => false,
      };

  @override
  Widget build(BuildContext context) {
    final isScramble = question.mode == GameMode.scramble;
    final headline = switch (question.mode) {
      GameMode.scramble => question.scrambled.toUpperCase(),
      // Never show the target sentence itself — cue with the word instead.
      GameMode.sentence => question.entry.word,
      _ => question.prompt,
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          colors: colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: colors.last.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(question.mode.icon,
                  color: Colors.white.withOpacity(0.9), size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _label(question.mode),
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.85),
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              if (_canListen && question.mode != GameMode.spelling)
                IconButton(
                  tooltip: 'Listen to "${question.entry.word}"',
                  visualDensity: VisualDensity.compact,
                  onPressed: () => onListen(question.entry.word),
                  icon:
                      const Icon(Icons.volume_up_rounded, color: Colors.white),
                ),
            ],
          ),
          const SizedBox(height: 14),
          if (question.mode == GameMode.spelling) ...[
            Row(
              children: [
                ListenButton(
                  label: 'Listen',
                  icon: Icons.volume_up_rounded,
                  onPressed: () => onListen(question.entry.word),
                ),
                const SizedBox(width: 10),
                ListenButton(
                  label: 'Slowly',
                  icon: Icons.slow_motion_video_rounded,
                  onPressed: () => onListen(question.entry.word, slow: true),
                ),
              ],
            ),
            const SizedBox(height: 14),
          ],
          Text(
            headline,
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: question.mode == GameMode.fillBlank ? 22 : 30,
              height: 1.25,
              letterSpacing: isScramble ? 4 : 0,
            ),
          ),
          if (question.hint.isNotEmpty) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.lightbulb_outline_rounded,
                      color: Colors.white, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      question.hint,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _label(GameMode mode) {
    switch (mode) {
      case GameMode.meaning:
        return 'WHAT DOES THIS MEAN?';
      case GameMode.synonym:
        return 'PICK A SYNONYM';
      case GameMode.scramble:
        return 'UNSCRAMBLE THE WORD';
      case GameMode.fillBlank:
        return 'FILL IN THE BLANK';
      case GameMode.spelling:
        return 'LISTEN AND SPELL';
      case GameMode.sentence:
        return 'BUILD A SENTENCE';
    }
  }
}

/// A white button on the question card that plays the word.
class ListenButton extends StatelessWidget {
  const ListenButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton.tonalIcon(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        // The app theme makes filled buttons full width; these sit in a row.
        minimumSize: const Size(0, 44),
        backgroundColor: Colors.white.withOpacity(0.22),
        foregroundColor: Colors.white,
      ),
      icon: Icon(icon),
      label: Text(label),
    );
  }
}
