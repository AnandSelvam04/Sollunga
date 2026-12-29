import 'package:flutter/material.dart';

import '../data/fluency_lessons.dart';
import '../widgets/lesson_book.dart';

/// Speak without struggle: tricks that make it easier to form sentences
/// when English is not your first language.
class FluencyScreen extends StatelessWidget {
  const FluencyScreen({super.key});

  static const List<Color> colors = [Color(0xFFF97316), Color(0xFFF59E0B)];

  /// Grouping of the lessons by id. Any lesson not listed goes in a last
  /// group, so none is ever hidden.
  static const Map<String, List<String>> _groups = {
    'Five tricks for easy sentences': [
      'fluency-word-order',
      'fluency-openers',
      'fluency-short-sentences',
      'fluency-easy-words',
      'fluency-change-one-word',
    ],
    'Keep talking without stopping': [
      'fluency-buy-time',
      'fluency-repair',
    ],
    'From Tamil to English': [
      'fluency-tamil-thoughts',
    ],
    'Discussions and polite English': [
      'fluency-hedging',
      'fluency-discussion',
    ],
  };

  static List<LessonBookSection> sections() {
    final byId = {for (final l in FluencyLessons.all) l.id: l};
    final used = <String>{};
    final result = <LessonBookSection>[];
    _groups.forEach((title, ids) {
      used.addAll(ids);
      result.add(LessonBookSection(title, [
        for (final id in ids)
          if (byId[id] != null) byId[id]!,
      ]));
    });
    final rest = FluencyLessons.all.where((l) => !used.contains(l.id)).toList();
    if (rest.isNotEmpty) result.add(LessonBookSection('More', rest));
    return result;
  }

  @override
  Widget build(BuildContext context) {
    return LessonBook(
      title: 'Speak without struggle',
      intro: 'Simple tricks to make sentences quickly, keep talking when a '
          'word won\'t come, and say Tamil thoughts in natural English.',
      colors: colors,
      sections: sections(),
    );
  }
}
