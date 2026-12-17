import 'package:flutter/material.dart';

import '../data/reading_lessons.dart';
import '../widgets/lesson_book.dart';

/// Read short notices, messages and stories, then answer questions.
class ReadingScreen extends StatelessWidget {
  const ReadingScreen({super.key});

  static const List<Color> colors = [Color(0xFF8B5CF6), Color(0xFFEC4899)];

  /// The lessons grouped by level, so a beginner starts at the top.
  static List<LessonBookSection> sections() {
    const names = {1: 'Beginner', 2: 'Intermediate', 3: 'Advanced'};
    return [
      for (final level in names.keys)
        if (ReadingLessons.all.any((l) => l.level == level))
          LessonBookSection(names[level]!,
              ReadingLessons.all.where((l) => l.level == level).toList()),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return LessonBook(
      title: 'Reading',
      intro: 'Read short notices, messages and stories, then answer questions.',
      colors: colors,
      sections: sections(),
    );
  }
}
