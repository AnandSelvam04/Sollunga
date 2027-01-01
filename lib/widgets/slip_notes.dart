import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/grammar_lessons.dart';
import '../data/mistake_lessons.dart';
import '../data/slip_check.dart';
import '../data/verb_lessons.dart';
import '../models/grammar_lesson.dart';
import '../models/slip.dart';
import '../screens/grammar_screen.dart';
import '../services/speaker.dart';
import '../theme/app_theme.dart';
import 'tamil_hint.dart';

/// The mistake spotter: shows common slips found in what the learner said,
/// with the sentence said right and the reason in English and Tamil. Shows
/// nothing when it found none.
class SlipNotes extends StatelessWidget {
  const SlipNotes(this.heard, {super.key, this.brief = false});

  /// Everything the learner said, one answer or sentence each.
  final List<String> heard;

  /// Shows only the right sentence and one reason, for use in the middle of
  /// a conversation.
  final bool brief;

  /// The most sentences put right at once, so it never feels like a pile of
  /// red ink.
  static const int maxShown = 3;

  /// The lesson a note points to.
  static GrammarLesson? lessonFor(SlipNote note) {
    for (final l in [
      ...MistakeLessons.all,
      ...VerbLessons.all,
      ...GrammarLessons.all,
    ]) {
      if (l.id == note.lessonId) return l;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final results = SlipCheck.checkAll(heard);
    if (results.isEmpty) return const SizedBox.shrink();
    return Column(
      key: const Key('slip-notes'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final r in results.take(maxShown))
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: _SlipCard(result: r, brief: brief),
          ),
        if (!brief)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              'If you did say it this way, the phone heard it wrong. '
              'You can leave it.',
              style: TextStyle(color: AppTheme.muted(context), fontSize: 13),
            ),
          ),
      ],
    );
  }
}

class _SlipCard extends StatelessWidget {
  const _SlipCard({required this.result, required this.brief});

  final SlipResult result;
  final bool brief;

  static const Color _color = Color(0xFF6366F1);

  @override
  Widget build(BuildContext context) {
    final color = AppTheme.readable(context, _color);
    final notes = brief ? result.notes.take(1) : result.notes.take(3);
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 8, 12),
      decoration: BoxDecoration(
        color: _color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _color.withOpacity(0.30)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('SAY IT LIKE THIS',
                        style: TextStyle(
                            color: color,
                            fontSize: 11.5,
                            letterSpacing: 0.6,
                            fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Text(result.short,
                        key: const Key('slip-better'),
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Listen to the right sentence',
                onPressed: () =>
                    context.read<Speaker>().speak(result.short, slow: true),
                icon: Icon(Icons.volume_up_rounded, color: color),
              ),
            ],
          ),
          for (final note in notes) ...[
            const SizedBox(height: 8),
            Text(note.title,
                style: const TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w700)),
            if (!brief) ...[
              const SizedBox(height: 2),
              Text(note.why, style: const TextStyle(fontSize: 14)),
            ],
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: TamilHint(note.tamil, fontSize: 13.5),
            ),
            if (!brief) _lessonLink(context, note),
          ],
        ],
      ),
    );
  }

  Widget _lessonLink(BuildContext context, SlipNote note) {
    final lesson = SlipNotes.lessonFor(note);
    if (lesson == null) return const SizedBox.shrink();
    return TextButton.icon(
      key: Key('slip-lesson-${note.id}'),
      onPressed: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
            builder: (_) => GrammarLessonScreen(lesson: lesson)),
      ),
      icon: const Icon(Icons.menu_book_rounded, size: 18),
      label: Text('Lesson: ${lesson.title}'),
    );
  }
}
