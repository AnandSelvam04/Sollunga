import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/grammar_lesson.dart';
import '../screens/grammar_screen.dart';
import '../state/progress_controller.dart';
import '../theme/app_theme.dart';

/// A titled group of lessons in a [LessonBook].
class LessonBookSection {
  const LessonBookSection(this.title, this.lessons);

  final String title;
  final List<GrammarLesson> lessons;
}

/// A highlighted tile at the top of a [LessonBook], like a chart or quiz.
class LessonBookAction {
  const LessonBookAction({
    required this.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.builder,
  });

  final Key key;
  final IconData icon;
  final String title;
  final String subtitle;
  final WidgetBuilder builder;
}

/// A screen listing lessons in sections, with a few highlighted tiles on
/// top. Each lesson opens the usual lesson screen with its practice round.
class LessonBook extends StatelessWidget {
  const LessonBook({
    super.key,
    required this.title,
    required this.intro,
    required this.colors,
    required this.sections,
    this.extras = const [],
  });

  final String title;
  final String intro;
  final List<Color> colors;
  final List<LessonBookSection> sections;
  final List<LessonBookAction> extras;

  /// A practice round of [size] questions drawn from all [lessons].
  static GrammarLesson quiz({
    required String id,
    required String title,
    required List<GrammarLesson> lessons,
    required int size,
    Random? random,
  }) {
    final pool = [for (final l in lessons) ...l.questions]
      ..shuffle(random ?? Random());
    return GrammarLesson(
      id: id,
      title: title,
      level: 2,
      summary: 'Questions from every lesson',
      rules: const [],
      examples: const [],
      questions: pool.take(size).toList(),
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
            key: Key('lesson-item-${lesson.id}'),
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

    Widget actionTile(LessonBookAction a) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Material(
            color: colors.first.withOpacity(0.12),
            borderRadius: BorderRadius.circular(16),
            child: ListTile(
              key: a.key,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              leading: Icon(a.icon, color: colors.first),
              title: Text(a.title,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text(a.subtitle),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.of(context)
                  .push(MaterialPageRoute<void>(builder: a.builder)),
            ),
          ),
        );

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          Text(intro, style: TextStyle(color: muted)),
          const SizedBox(height: 14),
          for (final a in extras) actionTile(a),
          for (final s in sections) ...[
            header(s.title),
            for (final l in s.lessons) lessonTile(l),
          ],
        ],
      ),
    );
  }
}
