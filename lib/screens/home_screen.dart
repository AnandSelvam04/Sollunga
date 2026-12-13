import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/question_generator.dart';
import '../data/word_bank.dart';
import '../models/game_mode.dart';
import '../models/question.dart';
import '../models/topic.dart';
import '../state/plan_controller.dart';
import '../state/progress_controller.dart';
import '../state/srs_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/game_mode_card.dart';
import '../widgets/home/daily_review_card.dart';
import '../widgets/home/home_header.dart';
import '../widgets/home/practice_tiles.dart';
import '../widgets/home/progress_summary.dart';
import '../widgets/home/section_title.dart';
import '../widgets/home/today_plan_card.dart';
import '../widgets/home/topic_chips.dart';
import 'game_screen.dart';
import 'speak_screen.dart';
import 'today_plan_screen.dart';

/// The home page: progress, today's plan, the daily review, topics, and
/// every kind of practice.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final QuestionGenerator _generator = QuestionGenerator();
  Topic? _topic; // null == all topics

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<ProgressController>();
    final srs = context.watch<SrsController>();
    final plan = context.watch<PlanController>();

    if (!progress.isReady || !srs.isReady || !plan.isReady) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            HomeHeader(progress: progress),
            const SizedBox(height: 20),
            HomeStatsRow(progress: progress),
            const SizedBox(height: 14),
            LevelBar(progress: progress),
            const SizedBox(height: 14),
            DailyGoalBar(progress: progress),
            const SizedBox(height: 22),
            TodayPlanCard(
              done: plan.doneCount,
              total: plan.stepCount,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                    builder: (_) => const TodayPlanScreen()),
              ),
            ),
            const SizedBox(height: 16),
            DailyReviewCard(
              dueCount: srs.dueCount(),
              learned: srs.learnedCount,
              mastered: srs.masteredCount,
              total: _totalWords,
              onPlay: () => _launchReview(),
            ),
            const SizedBox(height: 24),
            SectionTitle(
              title: 'Topics',
              trailing: _topic == null ? null : 'Showing ${_topic!.title}',
            ),
            const SizedBox(height: 12),
            TopicChips(
              selected: _topic,
              onSelected: (t) => setState(() => _topic = t),
            ),
            const SizedBox(height: 24),
            const SectionTitle(title: 'Speak, listen and learn'),
            const SizedBox(height: 12),
            PracticeTiles(topic: _topic, onSpeak: _launchSpeak),
            const SizedBox(height: 24),
            const SectionTitle(title: 'Practice games'),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 0.92,
              children: [
                for (final mode in GameMode.values)
                  GameModeCard(
                    mode: mode,
                    best: progress.bestScore(mode),
                    locked: _lockReason(progress, mode) != null,
                    lockedLabel: _lockReason(progress, mode) ?? '',
                    onTap: () => _onModeTap(progress, mode),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  int get _totalWords => WordBank.words.length;

  /// Why [mode] can't be played right now, or null when it can.
  String? _lockReason(ProgressController progress, GameMode mode) {
    if (!progress.isModeUnlocked(mode)) {
      return 'Unlocks at level ${mode.unlockLevel}';
    }
    final topic = _topic;
    if (topic != null &&
        !WordBank.words
            .any((w) => w.topic == topic && w.suitableModes.contains(mode))) {
      return 'Not for this topic';
    }
    return null;
  }

  void _onModeTap(ProgressController progress, GameMode mode) {
    final reason = _lockReason(progress, mode);
    if (reason == null) {
      _launchMode(mode);
      return;
    }
    final message = progress.isModeUnlocked(mode)
        ? '${mode.title} doesn\'t suit ${_topic!.title}. Try another topic.'
        : '${mode.title} unlocks at level ${mode.unlockLevel}. '
            'Keep playing to earn XP!';
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _launchMode(GameMode mode) {
    final srs = context.read<SrsController>();
    final topic = _topic;
    // Choosing a specific topic gives full access to its words; the "All"
    // pool ramps difficulty up with the player's level.
    final maxDifficulty = topic != null
        ? 3
        : context.read<ProgressController>().unlockedDifficulty;

    List<Question> build() => _generator.buildRound(
          mode,
          pool: srs.wordsForReview(
            count: QuestionGenerator.questionsPerRound,
            maxDifficulty: maxDifficulty,
            topic: topic,
            mode: mode,
          ),
        );

    _push(
      title: topic == null ? mode.title : '${mode.title} · ${topic.title}',
      colors: mode.gradient,
      build: build,
      scoringMode: mode,
    );
  }

  void _launchSpeak() {
    final srs = context.read<SrsController>();
    final topic = _topic;
    final maxDifficulty = topic != null
        ? 3
        : context.read<ProgressController>().unlockedDifficulty;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SpeakScreen(
          title: topic == null ? 'Speak It' : 'Speak It · ${topic.title}',
          buildWords: () => srs.wordsForReview(
            count: SpeakScreen.wordsPerRound,
            maxDifficulty: maxDifficulty,
            topic: topic,
          ),
        ),
      ),
    );
  }

  void _launchReview() {
    final srs = context.read<SrsController>();
    final progress = context.read<ProgressController>();
    final topic = _topic;
    final maxDifficulty = topic != null ? 3 : progress.unlockedDifficulty;

    List<Question> build() => _generator.buildMixedRound(
          pool: srs.wordsForReview(
            count: QuestionGenerator.questionsPerRound,
            maxDifficulty: maxDifficulty,
            topic: topic,
          ),
          allowedModes: progress.unlockedModes,
        );

    _push(
      title: 'Daily Review',
      colors: const [AppTheme.primary, AppTheme.accent],
      build: build,
      scoringMode: null,
    );
  }

  void _push({
    required String title,
    required List<Color> colors,
    required RoundBuilder build,
    required GameMode? scoringMode,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GameScreen(
          title: title,
          colors: colors,
          buildQuestions: build,
          scoringMode: scoringMode,
        ),
      ),
    );
  }
}
