import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../screens/grammar_screen.dart';
import '../../state/lesson_mistakes.dart';
import '../../theme/app_theme.dart';

/// Part of Daily Review on the Today tab: lesson questions the learner got
/// wrong, once they are due again. Shows nothing when none are due.
class LessonMistakesButton extends StatelessWidget {
  const LessonMistakesButton({super.key});

  @override
  Widget build(BuildContext context) {
    final mistakes = context.watch<LessonMistakes?>();
    final due = mistakes?.dueCount ?? 0;
    if (mistakes == null || due == 0) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Card(
        child: ListTile(
          key: const Key('review-mistakes'),
          leading: Icon(Icons.replay_rounded,
              color: AppTheme.readable(context, AppTheme.primary)),
          title: Text(
            'Review $due lesson ${due == 1 ? 'mistake' : 'mistakes'}',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: const Text('Questions you missed in lessons come back '
              'until you get them right twice'),
          trailing: const Icon(Icons.chevron_right_rounded),
          minVerticalPadding: 12,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => GrammarLessonScreen(
                lesson: mistakes.reviewLesson(),
                practiseNow: true,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
