import 'package:flutter/material.dart';

import '../data/work_lessons.dart';
import '../widgets/lesson_book.dart';

/// English for work: phone calls, voice messages, video calls, meetings,
/// presentations and small talk.
class WorkScreen extends StatelessWidget {
  const WorkScreen({super.key});

  static const List<Color> colors = [Color(0xFF0EA5E9), Color(0xFF6366F1)];

  /// The lessons grouped by level, so a beginner starts at the top.
  static List<LessonBookSection> sections() {
    const names = {1: 'Beginner', 2: 'Intermediate', 3: 'Advanced'};
    return [
      for (final level in names.keys)
        if (WorkLessons.all.any((l) => l.level == level))
          LessonBookSection(names[level]!,
              WorkLessons.all.where((l) => l.level == level).toList()),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return LessonBook(
      title: 'English at work',
      intro: 'Phone calls, voice messages, video calls, meetings, '
          'presentations and small talk with colleagues.',
      colors: colors,
      sections: sections(),
    );
  }
}
