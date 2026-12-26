import 'dart:math';

import 'package:flutter/material.dart';

import '../data/linking_lessons.dart';
import '../models/grammar_lesson.dart';
import '../widgets/lesson_book.dart';
import 'grammar_screen.dart';

/// Lessons on connecting words, like because, although, unless and
/// however, that join short sentences into longer, natural ones.
class LinkingScreen extends StatelessWidget {
  const LinkingScreen({super.key});

  static const List<Color> colors = [Color(0xFF10B981), Color(0xFF0EA5E9)];

  /// Questions in one mixed quiz.
  static const int quizSize = 10;

  /// Grouping of the lessons by id, so related words sit together.
  static const Map<String, List<String>> _groups = {
    'Everyday joining words': [
      'link-and-but-so',
      'link-because-since-as',
      'link-time-linkers',
      'link-telling-a-story',
    ],
    'Contrast and conditions': [
      'link-although-though',
      'link-despite-however',
      'link-whereas-other-hand',
      'link-advanced-contrast',
      'link-if-unless',
    ],
    'Reasons and results': [
      'link-due-to-thanks-to',
      'link-results',
    ],
    'More ways to join ideas': [
      'link-purpose',
      'link-adding-ideas',
      'link-pairs-of-linkers',
      'link-relative-words',
      'link-like-as-such-as',
      'link-instead-rather-except',
    ],
    'Speaking and writing well': [
      'link-speaking-linkers',
      'link-keep-talking',
      'link-steer-talk',
      'link-opinions-conclusions',
    ],
  };

  /// The lessons in each group, in order. Any lesson not listed above goes
  /// in a last group, so none is ever hidden.
  static List<LessonBookSection> sections() {
    final byId = {for (final l in LinkingLessons.all) l.id: l};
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
    final rest = LinkingLessons.all.where((l) => !used.contains(l.id)).toList();
    if (rest.isNotEmpty) result.add(LessonBookSection('More', rest));
    return result;
  }

  static GrammarLesson mixedQuiz([Random? random]) => LessonBook.quiz(
        id: 'link-mixed-quiz',
        title: 'Connecting words quiz',
        lessons: LinkingLessons.all,
        size: quizSize,
        random: random,
      );

  @override
  Widget build(BuildContext context) {
    return LessonBook(
      title: 'Connecting words',
      intro: 'Join short sentences into longer ones with words like '
          'because, although, unless and however.',
      colors: colors,
      extras: [
        LessonBookAction(
          key: const Key('linking-quiz'),
          icon: Icons.shuffle_rounded,
          title: 'Connecting words quiz',
          subtitle: '$quizSize questions from every lesson',
          builder: (_) => GrammarLessonScreen(
              lesson: LinkingScreen.mixedQuiz(), practiseNow: true),
        ),
      ],
      sections: sections(),
    );
  }
}
