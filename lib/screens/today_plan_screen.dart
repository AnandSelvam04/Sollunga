import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/question_generator.dart';
import '../models/question.dart';
import '../state/plan_controller.dart';
import '../state/progress_controller.dart';
import '../state/srs_controller.dart';
import 'game_screen.dart';
import 'grammar_screen.dart';
import 'quick_reply_screen.dart';
import 'sounds_screen.dart';

/// Today's 5-minute plan: one lesson, one sound, a word review and quick
/// replies, plus the daily reminder setting.
class TodayPlanScreen extends StatelessWidget {
  const TodayPlanScreen({super.key});

  static const List<Color> colors = [Color(0xFF14B8A6), Color(0xFF6366F1)];

  @override
  Widget build(BuildContext context) {
    final plan = context.watch<PlanController>();
    final progress = context.watch<ProgressController>();
    final today = plan.planFor(progress);
    final scheme = Theme.of(context).colorScheme;

    Future<void> open(PlanStep step, Widget screen) async {
      await Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => screen));
      await plan.complete(step, progress);
    }

    List<Question> buildWords() {
      final srs = context.read<SrsController>();
      return QuestionGenerator().buildMixedRound(
        pool: srs.wordsForReview(
          count: QuestionGenerator.questionsPerRound,
          maxDifficulty: progress.unlockedDifficulty,
        ),
        allowedModes: progress.unlockedModes,
      );
    }

    final steps = <(PlanStep, IconData, String, Widget Function())>[
      (
        PlanStep.lesson,
        Icons.menu_book_rounded,
        today.lesson.title,
        () => GrammarLessonScreen(lesson: today.lesson),
      ),
      (
        PlanStep.sound,
        Icons.graphic_eq_rounded,
        today.sound.title,
        () => SoundLessonScreen(lesson: today.sound),
      ),
      (
        PlanStep.words,
        Icons.psychology_rounded,
        '${QuestionGenerator.questionsPerRound} words to remember',
        () => GameScreen(
              title: 'Review words',
              colors: colors,
              buildQuestions: buildWords,
              scoringMode: null,
            ),
      ),
      (
        PlanStep.reply,
        Icons.bolt_rounded,
        'Answer ${QuickReplyScreen.roundSize} questions out loud',
        () => const QuickReplyScreen(),
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text("Today's plan")),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          Text(
            plan.allDone
                ? 'All done for today. Well done!'
                : 'About 5 minutes. Do them in any order.',
            key: const Key('plan-summary'),
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: plan.doneCount / plan.stepCount,
              minHeight: 10,
            ),
          ),
          const SizedBox(height: 6),
          Text('${plan.doneCount} of ${plan.stepCount} done'),
          const SizedBox(height: 16),
          for (final (step, icon, subtitle, screen) in steps) ...[
            Card(
              child: ListTile(
                key: Key('plan-step-${step.name}'),
                leading: CircleAvatar(
                  backgroundColor: plan.isDone(step)
                      ? Colors.green
                      : scheme.primaryContainer,
                  foregroundColor:
                      plan.isDone(step) ? Colors.white : scheme.primary,
                  child: Icon(plan.isDone(step) ? Icons.check_rounded : icon),
                ),
                title: Text(step.title,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text(subtitle),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => open(step, screen()),
              ),
            ),
            const SizedBox(height: 8),
          ],
          const SizedBox(height: 16),
          Text('Daily reminder',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  key: const Key('reminder-switch'),
                  title: const Text('Remind me every day'),
                  subtitle: const Text('A phone notification at your time'),
                  value: plan.reminderOn,
                  onChanged: (on) => _setReminder(context, plan, on),
                ),
                ListTile(
                  key: const Key('reminder-time'),
                  leading: const Icon(Icons.alarm_rounded),
                  title: const Text('Time'),
                  trailing: Text(
                    TimeOfDay(
                            hour: plan.reminderHour,
                            minute: plan.reminderMinute)
                        .format(context),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  onTap: () => _pickTime(context, plan),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickTime(BuildContext context, PlanController plan) async {
    final picked = await showTimePicker(
      context: context,
      initialTime:
          TimeOfDay(hour: plan.reminderHour, minute: plan.reminderMinute),
    );
    if (picked == null || !context.mounted) return;
    await _setReminder(context, plan, true,
        hour: picked.hour, minute: picked.minute);
  }

  Future<void> _setReminder(BuildContext context, PlanController plan, bool on,
      {int? hour, int? minute}) async {
    final ok = await plan.setReminder(on, hour: hour, minute: minute);
    if (!context.mounted) return;
    final time = TimeOfDay(hour: plan.reminderHour, minute: plan.reminderMinute)
        .format(context);
    final message = !ok
        ? "Notifications are off for Sollunga. You can allow them in your "
            "phone's settings."
        : on
            ? 'Reminder set for $time every day.'
            : 'Daily reminder is off.';
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
