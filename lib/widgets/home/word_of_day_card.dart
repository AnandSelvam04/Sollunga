import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/tamil.dart';
import '../../data/word_of_day.dart';
import '../../services/speaker.dart';
import '../../theme/app_theme.dart';

/// Today's word or phrase, with its Tamil meaning and an example to hear.
class WordOfDayCard extends StatelessWidget {
  const WordOfDayCard({super.key, required this.day});

  final DateTime day;

  static const Color color = Color(0xFF0EA5E9);

  @override
  Widget build(BuildContext context) {
    final w = WordOfDay.forDay(day);
    if (w == null) return const SizedBox.shrink();
    final speaker = context.read<Speaker>();
    final example = WordOfDay.example(w);
    final tamil = Tamil.word(w.word);
    return Container(
      key: const Key('word-of-day'),
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(AppTheme.radius),
        border: Border.all(color: color.withOpacity(0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('WORD OF THE DAY',
                    style: TextStyle(
                        color: AppTheme.readable(context, color),
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.1,
                        fontSize: 12)),
                const SizedBox(height: 4),
                Text(w.word,
                    key: const Key('word-of-day-word'),
                    style: const TextStyle(
                        fontWeight: FontWeight.w800, fontSize: 22)),
                if (tamil != null)
                  Text(tamil,
                      style: TextStyle(
                          color: AppTheme.readable(
                              context, const Color(0xFFF59E0B)),
                          fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(w.meaning),
                const SizedBox(height: 4),
                Text(example,
                    style: TextStyle(
                        color: AppTheme.muted(context),
                        fontStyle: FontStyle.italic)),
              ],
            ),
          ),
          IconButton(
            key: const Key('word-of-day-hear'),
            tooltip: 'Listen',
            icon: const Icon(Icons.volume_up_rounded),
            onPressed: () => speaker.speak('${w.word}. $example'),
          ),
        ],
      ),
    );
  }
}
