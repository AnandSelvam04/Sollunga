import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/speaker.dart';

/// A sentence whose words can each be tapped to hear that word read aloud.
class TapToHearText extends StatelessWidget {
  const TapToHearText(this.text, {super.key, this.style});

  final String text;
  final TextStyle? style;

  /// The word without punctuation around it, as it should be read.
  static String spoken(String word) => word
      .replaceAll(RegExp(r"^[^A-Za-z0-9']+|[^A-Za-z0-9']+$"), '')
      .replaceAll(RegExp(r"^'+|'+$"), '');

  @override
  Widget build(BuildContext context) {
    final words = text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    final base = DefaultTextStyle.of(context).style.merge(style);
    return Wrap(
      children: [
        for (final word in words)
          _Word(word: word, spoken: spoken(word), style: base),
      ],
    );
  }
}

class _Word extends StatelessWidget {
  const _Word({required this.word, required this.spoken, required this.style});

  final String word;
  final String spoken;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final label = Text('$word ', style: style);
    if (spoken.isEmpty || spoken == '___') return label;
    return Semantics(
      button: true,
      label: 'Hear "$spoken"',
      excludeSemantics: true,
      child: InkWell(
        key: Key('hear-$spoken'),
        borderRadius: BorderRadius.circular(6),
        onTap: () => context.read<Speaker>().speak(spoken),
        child: label,
      ),
    );
  }
}
