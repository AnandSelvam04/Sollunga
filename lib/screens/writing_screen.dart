import 'dart:math';

import 'package:flutter/material.dart';

import '../data/writing_lessons.dart';
import '../models/grammar_lesson.dart';
import '../widgets/lesson_book.dart';
import 'grammar_screen.dart';

/// Write messages and emails, compare with a model answer, then practise.
class WritingScreen extends StatelessWidget {
  const WritingScreen({super.key});

  static const List<Color> colors = [Color(0xFF14B8A6), Color(0xFF6366F1)];

  /// Questions in one mixed quiz.
  static const int quizSize = 10;

  /// The lessons grouped by level, so a beginner starts at the top.
  static List<LessonBookSection> sections() {
    const names = {1: 'Beginner', 2: 'Intermediate', 3: 'Advanced'};
    return [
      for (final level in names.keys)
        if (WritingLessons.all.any((l) => l.level == level))
          LessonBookSection(names[level]!,
              WritingLessons.all.where((l) => l.level == level).toList()),
    ];
  }

  static GrammarLesson mixedQuiz([Random? random]) => LessonBook.quiz(
        id: 'writing-mixed-quiz',
        title: 'Writing quiz',
        lessons: WritingLessons.all,
        size: quizSize,
        random: random,
      );

  @override
  Widget build(BuildContext context) {
    return LessonBook(
      title: 'Writing',
      intro:
          'Write messages and emails, compare with a model answer, then practise.',
      colors: colors,
      extras: [
        LessonBookAction(
          key: const Key('writing-quiz'),
          icon: Icons.shuffle_rounded,
          title: 'Writing quiz',
          subtitle: '$quizSize questions from every lesson',
          builder: (_) => GrammarLessonScreen(
              lesson: WritingScreen.mixedQuiz(), practiseNow: true),
        ),
      ],
      sections: sections(),
    );
  }
}
