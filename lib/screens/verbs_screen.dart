import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/verb_lessons.dart';
import '../models/grammar_lesson.dart';
import '../services/speaker.dart';
import '../theme/app_theme.dart';
import '../widgets/lesson_book.dart';
import 'grammar_screen.dart';

/// Verb lessons: helping verbs (is, was, have, has been…), which tense to
/// use, and verbs that are easy to mix up.
class VerbsScreen extends StatelessWidget {
  const VerbsScreen({super.key});

  static const List<Color> colors = [Color(0xFF0EA5E9), Color(0xFF6366F1)];

  /// Questions in one mixed verb quiz.
  static const int quizSize = 10;

  /// A quiz of [quizSize] questions drawn from all the verb lessons.
  static GrammarLesson mixedQuiz([Random? random]) => LessonBook.quiz(
        id: 'verb-mixed-quiz',
        title: 'Mixed verb quiz',
        lessons: VerbLessons.all,
        size: quizSize,
        random: random,
      );

  @override
  Widget build(BuildContext context) {
    return LessonBook(
      title: 'Verbs',
      intro: 'Is or was? Have or had? Can or could? Make or do? Learn which '
          'verb fits, '
          'then practise.',
      colors: colors,
      extras: [
        LessonBookAction(
          key: const Key('verbs-chart'),
          icon: Icons.table_chart_rounded,
          title: 'Verb chart',
          subtitle: 'Be, have, can, will, shall, and all the tenses',
          builder: (_) => const VerbChartScreen(),
        ),
        LessonBookAction(
          key: const Key('verbs-quiz'),
          icon: Icons.shuffle_rounded,
          title: 'Mixed verb quiz',
          subtitle: '$quizSize questions from every verb lesson',
          builder: (_) => GrammarLessonScreen(
              lesson: VerbsScreen.mixedQuiz(), practiseNow: true),
        ),
      ],
      sections: [
        LessonBookSection(
            'Helping verbs: is, was, have, been', VerbLessons.helpers),
        LessonBookSection('Can, could, will, would, shall, should, might, let',
            VerbLessons.modals),
        LessonBookSection('Which tense?', VerbLessons.tenses),
        LessonBookSection('Verbs people mix up', VerbLessons.pairs),
        LessonBookSection(
            'Phrasal verbs: turn on, give up', VerbLessons.phrasal),
      ],
    );
  }
}

/// One row of the verb chart: a name, the forms, and an example.
class _ChartRow {
  const _ChartRow(this.name, this.forms, this.example);

  final String name;
  final String forms;
  final String example;
}

class _ChartSection {
  const _ChartSection(this.title, this.note, this.rows);

  final String title;
  final String note;
  final List<_ChartRow> rows;
}

const List<_ChartSection> _chart = [
  _ChartSection(
    'Be',
    'For who or what something is, how it is, where it is, and with -ing.',
    [
      _ChartRow('Present', 'I am · he, she, it is · you, we, they are',
          'She is a nurse.'),
      _ChartRow('Past', 'I, he, she, it was · you, we, they were',
          'We were at home yesterday.'),
      _ChartRow(
          'Present perfect',
          'I, you, we, they have been · he, she, it has been',
          'I have been busy all week.'),
      _ChartRow('Past perfect', 'everyone: had been',
          'He had been ill before the trip.'),
      _ChartRow('Future', 'everyone: will be', 'I will be there at six.'),
    ],
  ),
  _ChartSection(
    'Have',
    'For owning something, and as a helping verb with the third form.',
    [
      _ChartRow('Present', 'I, you, we, they have · he, she, it has',
          'She has two children.'),
      _ChartRow('Past', 'everyone: had', 'I had a cold last week.'),
      _ChartRow(
          'Present perfect',
          'I, you, we, they have had · he, she, it has had',
          'We have had this car for ten years.'),
      _ChartRow('Past perfect', 'everyone: had had',
          'He had had dinner before I called.'),
      _ChartRow('Future', 'everyone: will have', 'I will have a meeting.'),
    ],
  ),
  _ChartSection(
    'All the tenses, with work',
    'Only the first helping verb changes. The main verb keeps its form.',
    [
      _ChartRow('Present simple', 'I work · she works', 'I work in a bank.'),
      _ChartRow('Present continuous', 'I am working · she is working',
          'I am working from home today.'),
      _ChartRow('Past simple', 'I worked', 'I worked late yesterday.'),
      _ChartRow('Past continuous', 'I was working · they were working',
          'I was working when you called.'),
      _ChartRow('Present perfect', 'I have worked · she has worked',
          'I have worked here for two years.'),
      _ChartRow(
          'Present perfect continuous',
          'I have been working · she has been working',
          'I have been working since morning.'),
      _ChartRow(
          'Past perfect', 'I had worked', 'I had worked there before I moved.'),
      _ChartRow('Past perfect continuous', 'I had been working',
          'I had been working all day, so I was tired.'),
      _ChartRow('Future', 'I will work · I am going to work',
          'I will work on Saturday.'),
      _ChartRow('Future continuous', 'I will be working',
          'I will be working at 10 tomorrow.'),
      _ChartRow('Future perfect', 'I will have worked',
          'By June I will have worked here for five years.'),
    ],
  ),
  _ChartSection(
    'Can, will, shall and their softer forms',
    'Same form for everyone, then the base verb: she can go, not she can goes.',
    [
      _ChartRow(
          'can', 'able, allowed, possible', 'I can swim. Can I sit here?'),
      _ChartRow('could', 'past of can, polite, possible, an idea',
          'Could you help me? It could rain.'),
      _ChartRow(
          'will', 'future, promise, quick decision', "I'll call you tonight."),
      _ChartRow('would', 'polite, imagined, past habit, would rather',
          "Would you like tea? I'd rather walk."),
      _ChartRow('shall', 'offers and ideas with I and we',
          'Shall I open the window?'),
      _ChartRow('should', 'advice, what you expect',
          'You should rest. It should be here soon.'),
      _ChartRow('the past', 'could have, would have, should have + third form',
          'I should have called you.'),
    ],
  ),
];

/// A chart of every form of be and have, and all the tenses side by side.
class VerbChartScreen extends StatelessWidget {
  const VerbChartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final speaker = context.read<Speaker>();
    final muted = AppTheme.muted(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Verb chart')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          for (final section in _chart) ...[
            const SizedBox(height: 12),
            Text(section.title,
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text(section.note, style: TextStyle(color: muted)),
            const SizedBox(height: 8),
            for (final row in section.rows)
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.fromLTRB(14, 10, 4, 10),
                decoration: BoxDecoration(
                  color: AppTheme.card(context),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(row.name.toUpperCase(),
                              style: TextStyle(
                                  color: VerbsScreen.colors.first,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.6,
                                  fontSize: 11.5)),
                          const SizedBox(height: 2),
                          Text(row.forms,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700, fontSize: 15)),
                          const SizedBox(height: 2),
                          Text(row.example,
                              style: TextStyle(
                                  color: muted, fontStyle: FontStyle.italic)),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Listen',
                      onPressed: () => speaker.speak(row.example),
                      icon: const Icon(Icons.volume_up_rounded),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}
