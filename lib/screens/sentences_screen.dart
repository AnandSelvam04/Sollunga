import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/sentence_lessons.dart';
import '../models/grammar_lesson.dart';
import '../services/speaker.dart';
import '../theme/app_theme.dart';
import '../widgets/lesson_book.dart';
import 'grammar_screen.dart';

/// Build a sentence: word order, then positive, negative and question forms
/// in the present, past and future.
class SentencesScreen extends StatelessWidget {
  const SentencesScreen({super.key});

  static const List<Color> colors = [Color(0xFF22C55E), Color(0xFF0EA5E9)];

  /// Questions in one mixed quiz.
  static const int quizSize = 10;

  static GrammarLesson mixedQuiz([Random? random]) => LessonBook.quiz(
        id: 'sentence-mixed-quiz',
        title: 'Sentence quiz',
        lessons: SentenceLessons.all,
        size: quizSize,
        random: random,
      );

  @override
  Widget build(BuildContext context) {
    return LessonBook(
      title: 'Build a sentence',
      intro: 'Put words in the right order, then say yes, no and ask a '
          'question in the present, past and future.',
      colors: colors,
      extras: [
        LessonBookAction(
          key: const Key('sentences-chart'),
          icon: Icons.table_chart_rounded,
          title: 'Sentence chart',
          subtitle: 'Yes, no and question for every time, side by side',
          builder: (_) => const SentenceChartScreen(),
        ),
        LessonBookAction(
          key: const Key('sentences-quiz'),
          icon: Icons.shuffle_rounded,
          title: 'Sentence quiz',
          subtitle: '$quizSize questions from every lesson',
          builder: (_) => GrammarLessonScreen(
              lesson: SentencesScreen.mixedQuiz(), practiseNow: true),
        ),
      ],
      sections: [
        LessonBookSection('Step by step', SentenceLessons.all),
      ],
    );
  }
}

/// One time on the chart, with its positive, negative and question.
class SentenceChartRow {
  const SentenceChartRow(
      this.time, this.positive, this.negative, this.question);
  final String time;
  final String positive;
  final String negative;
  final String question;
}

/// The chart: each time with its three forms, for I and for she.
const List<SentenceChartRow> sentenceChart = [
  SentenceChartRow('Present', 'I eat.', "I don't eat.", 'Do you eat?'),
  SentenceChartRow(
      'Present, he or she', 'She eats.', "She doesn't eat.", 'Does she eat?'),
  SentenceChartRow('Past', 'I ate.', "I didn't eat.", 'Did you eat?'),
  SentenceChartRow(
      'Future, will', 'I will eat.', "I won't eat.", 'Will you eat?'),
  SentenceChartRow('Future, going to', "I'm going to eat.",
      "I'm not going to eat.", 'Are you going to eat?'),
  SentenceChartRow(
      'Right now', "I'm eating.", "I'm not eating.", 'Are you eating?'),
  SentenceChartRow(
      'Am, is, are', "I'm hungry.", "I'm not hungry.", 'Are you hungry?'),
  SentenceChartRow(
      'Was, were', 'I was hungry.', "I wasn't hungry.", 'Were you hungry?'),
];

/// Positive, negative and question for every time, side by side.
class SentenceChartScreen extends StatelessWidget {
  const SentenceChartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final speaker = context.read<Speaker>();
    final muted = AppTheme.muted(context);
    Widget form(String label, String text) => InkWell(
          onTap: () => speaker.speak(text),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              children: [
                SizedBox(
                  width: 70,
                  child: Text(label,
                      style: TextStyle(color: muted, fontSize: 12.5)),
                ),
                Expanded(
                  child: Text(text,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 15.5)),
                ),
                Icon(Icons.volume_up_rounded, size: 18, color: muted),
              ],
            ),
          ),
        );
    return Scaffold(
      appBar: AppBar(title: const Text('Sentence chart')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          Text(
              'The helping verb (do, does, did, will, am, is, are) makes the '
              'negative and the question. Tap a sentence to hear it.',
              style: TextStyle(color: muted)),
          const SizedBox(height: 12),
          for (final row in sentenceChart)
            Container(
              key: Key('chart-${row.time}'),
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
              decoration: BoxDecoration(
                color: AppTheme.card(context),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(row.time.toUpperCase(),
                      style: TextStyle(
                          color: SentencesScreen.colors.first,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                          fontSize: 11.5)),
                  const SizedBox(height: 4),
                  form('Yes', row.positive),
                  form('No', row.negative),
                  form('Question', row.question),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
