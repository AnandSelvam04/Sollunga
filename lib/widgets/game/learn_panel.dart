import 'package:flutter/material.dart';

import '../../data/tamil.dart';
import '../../models/word_entry.dart';
import '../../theme/app_theme.dart';
import '../tamil_hint.dart';
import 'question_card.dart';

/// Shown after every answer, right or wrong: the word, what it means and the
/// full example sentence, each one tap away from being read aloud. This is
/// the "learning moment" — a quiz alone only tests, this teaches.
class LearnPanel extends StatelessWidget {
  const LearnPanel({super.key, required this.entry, required this.onListen});

  final WordEntry entry;
  final ListenCallback onListen;

  @override
  Widget build(BuildContext context) {
    final muted = AppTheme.muted(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 12, 8, 14),
      decoration: BoxDecoration(
        color: AppTheme.card(context),
        borderRadius: BorderRadius.circular(AppTheme.radius),
        border: Border.all(color: AppTheme.divider(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: entry.word,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 18,
                        ),
                      ),
                      TextSpan(
                        text: '  ${entry.kind.label} · ${entry.levelLabel}',
                        style: TextStyle(color: muted, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Listen to "${entry.word}"',
                onPressed: () => onListen(entry.word),
                icon: const Icon(Icons.volume_up_rounded),
                color: AppTheme.primary,
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: Text(entry.meaning, style: const TextStyle(fontSize: 14.5)),
          ),
          TamilHint(Tamil.word(entry.word)),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(
                    entry.completedExample,
                    style: TextStyle(
                      color: muted,
                      fontStyle: FontStyle.italic,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Listen to the example sentence',
                onPressed: () => onListen(entry.completedExample),
                icon: const Icon(Icons.record_voice_over_rounded),
                color: AppTheme.primary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
