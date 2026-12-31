import 'dart:math';

import 'package:flutter/material.dart';

import '../data/mistake_lessons.dart';
import '../models/grammar_lesson.dart';
import '../widgets/lesson_book.dart';
import 'grammar_screen.dart';

/// Lessons on the small mistakes learners make most often, each showing
/// what to say instead, with a practice round.
class MistakesScreen extends StatelessWidget {
  const MistakesScreen({super.key});

  static const List<Color> colors = [Color(0xFFEF4444), Color(0xFFF97316)];

  /// Questions in one mixed quiz.
  static const int quizSize = 10;

  /// Grouping of the lessons by id, so related mistakes sit together.
  static const Map<String, List<String>> _groups = {
    'Sentences and questions': [
      'mistake-question-order',
      'mistake-agreement',
      'mistake-negatives',
      'mistake-me-and-i',
      'mistake-punctuation',
    ],
    'Small words': [
      'mistake-articles',
      'mistake-prepositions-common',
      'mistake-time-words',
      'mistake-since-for-ago',
    ],
    'Word choice': [
      'mistake-extra-words',
      'mistake-indian-phrases',
      'mistake-plurals',
      'mistake-comparing-mistakes',
      'mistake-ed-ing',
      'mistake-polite-english',
      'mistake-word-choice',
      'mistake-look-alike',
      'mistake-meaning-pairs',
    ],
    'Advanced mistakes': [
      'mistake-advanced-verbs',
      'mistake-advanced-words',
      'mistake-indian-phrases-2',
    ],
  };

  /// The lessons in each group, in order. Any lesson not listed above goes
  /// in a last group, so none is ever hidden.
  static List<LessonBookSection> sections() {
    final byId = {for (final l in MistakeLessons.all) l.id: l};
    final used = <String>{};
    final result = <LessonBookSection>[];
    _groups.forEach((title, ids) {
      final lessons = [
        for (final id in ids)
          if (byId[id] != null) byId[id]!,
      ];
      used.addAll(ids);
      result.add(LessonBookSection(title, lessons));
    });
    final rest = MistakeLessons.all.where((l) => !used.contains(l.id)).toList();
    if (rest.isNotEmpty) result.add(LessonBookSection('More', rest));
    return result;
  }

  static GrammarLesson mixedQuiz([Random? random]) => LessonBook.quiz(
        id: 'mistake-mixed-quiz',
        title: 'Mixed mistakes quiz',
        lessons: MistakeLessons.all,
        size: quizSize,
        random: random,
      );

  @override
  Widget build(BuildContext context) {
    return LessonBook(
      title: 'Common mistakes',
      intro: 'The small mistakes most learners make, and what to say '
          'instead. Fix these and your English sounds natural.',
      colors: colors,
      extras: [
        LessonBookAction(
          key: const Key('mistakes-quiz'),
          icon: Icons.shuffle_rounded,
          title: 'Mixed mistakes quiz',
          subtitle: '$quizSize questions from every lesson',
          builder: (_) => GrammarLessonScreen(
              lesson: MistakesScreen.mixedQuiz(), practiseNow: true),
        ),
      ],
      sections: sections(),
    );
  }
}
