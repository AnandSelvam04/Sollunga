import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/verb_lessons.dart';
import '../models/grammar_lesson.dart';
import '../services/speaker.dart';
import '../state/progress_controller.dart';
import '../theme/app_theme.dart';
import 'grammar_screen.dart';

/// Verb lessons: helping verbs (is, was, have, has been…), which tense to
/// use, and verbs that are easy to mix up.
class VerbsScreen extends StatelessWidget {
  const VerbsScreen({super.key});

  static const List<Color> colors = [Color(0xFF0EA5E9), Color(0xFF6366F1)];

  /// Questions in one mixed verb quiz.
  static const int quizSize = 10;

  /// A quiz of [quizSize] questions drawn from all the verb lessons.
  static GrammarLesson mixedQuiz([Random? random]) {
    final rnd = random ?? Random();
    final pool = [
      for (final l in VerbLessons.all) ...l.questions,
    ]..shuffle(rnd);
    return GrammarLesson(
      id: 'verb-mixed-quiz',
      title: 'Mixed verb quiz',
      level: 2,
      summary: 'Questions from every verb lesson',
      rules: const [],
      examples: const [],
      questions: pool.take(quizSize).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<ProgressController>();
    final muted = AppTheme.muted(context);

    Widget header(String text) => Padding(
          padding: const EdgeInsets.only(top: 22, bottom: 8),
          child: Text(text.toUpperCase(),
              style: TextStyle(
                  color: muted,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                  fontSize: 12)),
        );

    Widget lessonTile(GrammarLesson lesson) {
      final best = progress.grammarBest(lesson.id);
      final total = lesson.questions.length;
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Material(
          color: AppTheme.card(context),
          borderRadius: BorderRadius.circular(16),
          child: ListTile(
            key: Key('verb-item-${lesson.id}'),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: Text(lesson.title,
                style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text('${lesson.levelLabel} · ${lesson.summary}'),
            trailing: best == 0
                ? const Icon(Icons.chevron_right_rounded)
                : Text('$best/$total',
                    style: TextStyle(
                        color: best == total ? AppTheme.correct : muted,
                        fontWeight: FontWeight.w700)),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => GrammarLessonScreen(lesson: lesson),
              ),
            ),
          ),
        ),
      );
    }

    Widget actionTile({
      required Key key,
      required IconData icon,
      required String title,
      required String subtitle,
      required VoidCallback onTap,
    }) =>
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Material(
            color: colors.first.withOpacity(0.12),
            borderRadius: BorderRadius.circular(16),
            child: ListTile(
              key: key,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              leading: Icon(icon, color: colors.first),
              title: Text(title,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text(subtitle),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: onTap,
            ),
          ),
        );

    return Scaffold(
      appBar: AppBar(title: const Text('Verbs')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          Text(
            'Is or was? Have or had? Make or do? Learn which verb fits, '
            'then practise.',
            style: TextStyle(color: muted),
          ),
          const SizedBox(height: 14),
          actionTile(
            key: const Key('verbs-chart'),
            icon: Icons.table_chart_rounded,
            title: 'Verb chart',
            subtitle: 'Every form of be and have, and all the tenses',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const VerbChartScreen()),
            ),
          ),
          actionTile(
            key: const Key('verbs-quiz'),
            icon: Icons.shuffle_rounded,
            title: 'Mixed verb quiz',
            subtitle: '$quizSize questions from every verb lesson',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => GrammarLessonScreen(
                    lesson: VerbsScreen.mixedQuiz(), practiseNow: true),
              ),
            ),
          ),
          header('Helping verbs: is, was, have, been'),
          for (final l in VerbLessons.helpers) lessonTile(l),
          header('Which tense?'),
          for (final l in VerbLessons.tenses) lessonTile(l),
          header('Verbs people mix up'),
          for (final l in VerbLessons.pairs) lessonTile(l),
        ],
      ),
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
