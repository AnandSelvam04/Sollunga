import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/grammar_lesson.dart';
import '../screens/grammar_screen.dart';
import '../state/progress_controller.dart';
import '../theme/app_theme.dart';

/// Whether a lesson counts as finished: most of its questions right.
bool lessonDone(int best, int total) =>
    total > 0 && best >= (total * 0.8).ceil();

/// "5 of 27 done", with a bar, at the top of a list of lessons.
class LessonProgressHeader extends StatelessWidget {
  const LessonProgressHeader(
      {super.key,
      required this.done,
      required this.total,
      required this.color});

  final int done;
  final int total;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('lesson-progress'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.card(context),
        borderRadius: BorderRadius.circular(AppTheme.radius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                  done == total
                      ? Icons.emoji_events_rounded
                      : Icons.flag_rounded,
                  color: color,
                  size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text('$done of $total done',
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 15.5)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: total == 0 ? 0 : done / total,
              minHeight: 8,
              color: color,
              backgroundColor: color.withOpacity(0.15),
            ),
          ),
        ],
      ),
    );
  }
}

/// One lesson in a list: a status circle (a tick when finished, the score
/// so far, or the lesson's number), its title and summary.
class LessonTile extends StatelessWidget {
  const LessonTile({
    super.key,
    required this.lesson,
    required this.best,
    required this.color,
    required this.onTap,
    this.number,
  });

  final GrammarLesson lesson;
  final int best;
  final Color color;
  final VoidCallback onTap;

  /// Shown in the circle before the lesson is started.
  final int? number;

  @override
  Widget build(BuildContext context) {
    final total = lesson.questions.length;
    final done = lessonDone(best, total);
    final muted = AppTheme.muted(context);
    final Widget status;
    if (done) {
      status = const CircleAvatar(
        radius: 18,
        backgroundColor: AppTheme.correct,
        child: Icon(Icons.check_rounded, color: Colors.white, size: 20),
      );
    } else if (best > 0) {
      status = SizedBox(
        width: 36,
        height: 36,
        child: Stack(
          alignment: Alignment.center,
          children: [
            CircularProgressIndicator(
              value: total == 0 ? 0 : best / total,
              strokeWidth: 3.5,
              color: color,
              backgroundColor: color.withOpacity(0.15),
            ),
            Text('$best',
                style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                    color: AppTheme.readable(context, color))),
          ],
        ),
      );
    } else {
      status = CircleAvatar(
        radius: 18,
        backgroundColor: color.withOpacity(0.12),
        child: number == null
            ? Icon(Icons.play_arrow_rounded,
                color: AppTheme.readable(context, color), size: 20)
            : Text('$number',
                style: TextStyle(
                    color: AppTheme.readable(context, color),
                    fontWeight: FontWeight.w800)),
      );
    }
    return Material(
      color: AppTheme.card(context),
      borderRadius: BorderRadius.circular(AppTheme.radius),
      child: ListTile(
        key: Key('lesson-item-${lesson.id}'),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.radius)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        leading: status,
        title: Text(lesson.title,
            style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text('${lesson.levelLabel} · ${lesson.summary}'),
        trailing: best == 0
            ? const Icon(Icons.chevron_right_rounded)
            : Text('$best/$total',
                style: TextStyle(
                    color: done ? AppTheme.correct : muted,
                    fontWeight: FontWeight.w700)),
        onTap: onTap,
      ),
    );
  }
}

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

    Widget lessonTile(GrammarLesson lesson) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: LessonTile(
            lesson: lesson,
            best: progress.grammarBest(lesson.id),
            color: colors.first,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => GrammarLessonScreen(lesson: lesson),
              ),
            ),
          ),
        );

    final all = [for (final s in sections) ...s.lessons];
    final done = all
        .where(
            (l) => lessonDone(progress.grammarBest(l.id), l.questions.length))
        .length;

    Widget actionTile(LessonBookAction a) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Material(
            color: colors.first.withOpacity(0.12),
            borderRadius: BorderRadius.circular(AppTheme.radius),
            child: ListTile(
              key: a.key,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radius)),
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
          if (all.isNotEmpty) ...[
            LessonProgressHeader(
                done: done, total: all.length, color: colors.first),
            const SizedBox(height: 12),
          ],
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
