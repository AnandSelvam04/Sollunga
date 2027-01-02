import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/question_generator.dart';
import '../models/question.dart';
import '../state/lesson_mistakes.dart';
import '../state/plan_controller.dart';
import '../state/progress_controller.dart';
import '../state/srs_controller.dart';
import 'conversation_screen.dart';
import 'game_screen.dart';
import 'grammar_screen.dart';
import 'listen_screen.dart';
import 'patterns_screen.dart';
import 'quick_reply_screen.dart';
import 'role_play_screen.dart';
import 'sounds_screen.dart';
import 'speak_screen.dart';

/// Today's guided path: the practice areas to do today, in order. It starts
/// with reviews (words, then tricky words and lesson mistakes when there
/// are some), then one new lesson and one sound, then a way of using
/// English that changes each day. Also holds the daily reminder setting.
class TodayPlanScreen extends StatelessWidget {
  const TodayPlanScreen({super.key});

  static const List<Color> colors = [Color(0xFF14B8A6), Color(0xFF6366F1)];

  /// What the step is about today, in a few words.
  static String subtitleFor(PlanStep step, DailyPlan today) {
    switch (step) {
      case PlanStep.words:
        return '${QuestionGenerator.questionsPerRound} words to remember';
      case PlanStep.tricky:
        return 'Words you often get wrong';
      case PlanStep.mistakes:
        return 'Questions you missed in lessons';
      case PlanStep.lesson:
        return today.lesson.title;
      case PlanStep.sound:
        return today.sound.title;
      case PlanStep.practice:
        switch (today.practice) {
          case PracticeKind.reply:
            return 'Quick replies: answer '
                '${QuickReplyScreen.roundSize} questions out loud';
          case PracticeKind.listen:
            return 'Listening: ${today.dialogue?.title ?? 'a conversation'}';
          case PracticeKind.pattern:
            return 'Sentence pattern: '
                '${today.pattern?.pattern ?? 'make sentences'}';
          case PracticeKind.speak:
            return 'Speak It: say ${SpeakScreen.wordsPerRound} words out loud';
          case PracticeKind.rolePlay:
            return 'Speak your part: '
                '${today.dialogue?.title ?? 'a conversation'}';
          case PracticeKind.conversation:
            return 'Conversation: '
                '${today.scene?.title ?? 'answer in your own words'}';
        }
    }
  }

  static IconData iconFor(PlanStep step) {
    switch (step) {
      case PlanStep.words:
        return Icons.psychology_rounded;
      case PlanStep.tricky:
        return Icons.priority_high_rounded;
      case PlanStep.mistakes:
        return Icons.replay_rounded;
      case PlanStep.lesson:
        return Icons.menu_book_rounded;
      case PlanStep.sound:
        return Icons.graphic_eq_rounded;
      case PlanStep.practice:
        return Icons.record_voice_over_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final plan = context.watch<PlanController>();
    final progress = context.watch<ProgressController>();
    final srs = context.watch<SrsController>();
    final mistakes = context.watch<LessonMistakes?>();
    final today = plan.planFor(
      progress,
      trickyCount: srs.trickyCount,
      mistakesDue: mistakes?.dueCount ?? 0,
    );
    final scheme = Theme.of(context).colorScheme;
    final next = plan.nextStep;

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

    Widget practiceScreen() {
      switch (today.practice) {
        case PracticeKind.reply:
          return const QuickReplyScreen();
        case PracticeKind.listen:
          return ListenDialogueScreen(dialogue: today.dialogue!);
        case PracticeKind.rolePlay:
          return RolePlayScreen(dialogue: today.dialogue!);
        case PracticeKind.pattern:
          return PatternLessonScreen(pattern: today.pattern!);
        case PracticeKind.conversation:
          return ConversationScreen(scene: today.scene!);
        case PracticeKind.speak:
          return SpeakScreen(
            buildWords: () => srs.wordsForReview(
              count: SpeakScreen.wordsPerRound,
              maxDifficulty: progress.unlockedDifficulty,
            ),
          );
      }
    }

    Widget screenFor(PlanStep step) {
      switch (step) {
        case PlanStep.words:
          return GameScreen(
            title: 'Review words',
            colors: colors,
            buildQuestions: buildWords,
            scoringMode: null,
          );
        case PlanStep.tricky:
          return GameScreen(
            title: 'Tricky words',
            colors: colors,
            buildQuestions: () => QuestionGenerator().buildMixedRound(
              pool: srs.trickyWords(),
              allowedModes: progress.unlockedModes,
            ),
          );
        case PlanStep.mistakes:
          return GrammarLessonScreen(
            lesson: mistakes!.reviewLesson(),
            practiseNow: true,
          );
        case PlanStep.lesson:
          return GrammarLessonScreen(lesson: today.lesson);
        case PlanStep.sound:
          return SoundLessonScreen(lesson: today.sound);
        case PlanStep.practice:
          return practiceScreen();
      }
    }

    bool canOpen(PlanStep step) => switch (step) {
          PlanStep.tricky => srs.trickyWords().isNotEmpty,
          PlanStep.mistakes => mistakes != null && mistakes.dueCount > 0,
          _ => true,
        };

    return Scaffold(
      appBar: AppBar(title: const Text("Today's path")),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          Text(
            plan.allDone
                ? 'All done for today. Well done!'
                : 'About ${plan.stepCount * 2} minutes. Do them in this order.',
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
          for (final (i, step) in today.steps.indexed) ...[
            Card(
              shape: step == next
                  ? RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(color: scheme.primary, width: 2),
                    )
                  : null,
              child: ListTile(
                key: Key('plan-step-${step.name}'),
                leading: CircleAvatar(
                  backgroundColor: plan.isDone(step)
                      ? Colors.green
                      : step == next
                          ? scheme.primary
                          : scheme.primaryContainer,
                  foregroundColor: plan.isDone(step) || step == next
                      ? Colors.white
                      : scheme.primary,
                  child: plan.isDone(step)
                      ? const Icon(Icons.check_rounded)
                      : Text('${i + 1}',
                          style: const TextStyle(fontWeight: FontWeight.w800)),
                ),
                title: Text(step.title,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text(subtitleFor(step, today)),
                trailing: step == next
                    ? Chip(
                        key: const Key('plan-up-next'),
                        label: const Text('Up next'),
                        avatar: Icon(iconFor(step), size: 18),
                        visualDensity: VisualDensity.compact,
                      )
                    : Icon(plan.isDone(step)
                        ? Icons.check_circle_rounded
                        : Icons.chevron_right_rounded),
                onTap: () {
                  if (canOpen(step)) {
                    open(step, screenFor(step));
                  } else {
                    // Nothing left to review here today, so the step is done.
                    plan.complete(step, progress);
                  }
                },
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
