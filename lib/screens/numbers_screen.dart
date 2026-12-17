import 'dart:math';

import 'package:flutter/material.dart';

import '../data/number_lessons.dart';
import '../models/grammar_lesson.dart';
import '../widgets/lesson_book.dart';
import 'grammar_screen.dart';

/// Say prices, phone numbers, times and dates the way people do.
class NumbersScreen extends StatelessWidget {
  const NumbersScreen({super.key});

  static const List<Color> colors = [Color(0xFFF59E0B), Color(0xFFEF4444)];

  /// Questions in one mixed quiz.
  static const int quizSize = 10;

  /// The lessons grouped by level, so a beginner starts at the top.
  static List<LessonBookSection> sections() {
    const names = {1: 'Beginner', 2: 'Intermediate', 3: 'Advanced'};
    return [
      for (final level in names.keys)
        if (NumberLessons.all.any((l) => l.level == level))
          LessonBookSection(names[level]!,
              NumberLessons.all.where((l) => l.level == level).toList()),
    ];
  }

  static GrammarLesson mixedQuiz([Random? random]) => LessonBook.quiz(
        id: 'numbers-mixed-quiz',
        title: 'Numbers quiz',
        lessons: NumberLessons.all,
        size: quizSize,
        random: random,
      );

  @override
  Widget build(BuildContext context) {
    return LessonBook(
      title: 'Numbers, time and money',
      intro: 'Say prices, phone numbers, times and dates the way people do.',
      colors: colors,
      extras: [
        LessonBookAction(
          key: const Key('numbers-quiz'),
          icon: Icons.shuffle_rounded,
          title: 'Numbers quiz',
          subtitle: '$quizSize questions from every lesson',
          builder: (_) => GrammarLessonScreen(
              lesson: NumbersScreen.mixedQuiz(), practiseNow: true),
        ),
      ],
      sections: sections(),
    );
  }
}
