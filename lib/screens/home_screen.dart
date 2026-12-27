import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/question_generator.dart';
import '../data/word_bank.dart';
import '../models/game_mode.dart';
import '../models/question.dart';
import '../models/topic.dart';
import '../state/lesson_mistakes.dart';
import '../state/plan_controller.dart';
import '../state/progress_controller.dart';
import '../state/srs_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/app_loading.dart';
import '../widgets/game_mode_card.dart';
import '../widgets/home/daily_review_card.dart';
import '../widgets/home/fun_cards.dart';
import '../widgets/home/home_header.dart';
import '../widgets/home/mistakes_button.dart';
import '../widgets/home/practice_tiles.dart';
import '../widgets/home/progress_summary.dart';
import '../widgets/home/progress_tab.dart';
import '../widgets/home/section_title.dart';
import '../widgets/home/streak_widgets.dart';
import '../widgets/home/today_plan_card.dart';
import '../widgets/home/topic_chips.dart';
import '../widgets/home/version_footer.dart';
import '../widgets/home/word_of_day_card.dart';
import 'game_screen.dart';
import 'speak_screen.dart';
import 'today_plan_screen.dart';

/// The home page, in three tabs: Today (progress, today's plan and the
/// daily review), Practice (topics, speaking and listening, and the word
/// games) and Progress (numbers, backup and the app's version).
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final QuestionGenerator _generator = QuestionGenerator();
  Topic? _topic; // null == all topics
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<ProgressController>();
    final srs = context.watch<SrsController>();
    final plan = context.watch<PlanController>();

    if (!progress.isReady || !srs.isReady || !plan.isReady) {
      return const AppLoading();
    }

    return PopScope(
      // Back from another tab goes to Today first, then leaves the app.
      canPop: _tab == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _tab = 0);
      },
      child: Scaffold(
        body: SafeArea(
          child: IndexedStack(
            index: _tab,
            children: [
              _todayTab(progress, srs, plan),
              _practiceTab(progress),
              const ProgressTab(),
            ],
          ),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: (i) => setState(() => _tab = i),
          destinations: const [
            NavigationDestination(
              key: Key('nav-today'),
              icon: Icon(Icons.wb_sunny_outlined),
              selectedIcon: Icon(Icons.wb_sunny_rounded),
              label: 'Today',
            ),
            NavigationDestination(
              key: Key('nav-practice'),
              icon: Icon(Icons.school_outlined),
              selectedIcon: Icon(Icons.school_rounded),
              label: 'Practice',
            ),
            NavigationDestination(
              key: Key('nav-progress'),
              icon: Icon(Icons.insights_outlined),
              selectedIcon: Icon(Icons.insights_rounded),
              label: 'Progress',
            ),
          ],
        ),
      ),
    );
  }

  Widget _todayTab(
      ProgressController progress, SrsController srs, PlanController plan) {
    return ListView(
      key: const PageStorageKey('today'),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        const HomeHeader(),
        const SizedBox(height: 16),
        WordOfDayCard(day: progress.now),
        const SizedBox(height: 16),
        Builder(builder: (context) {
          plan.planFor(
            progress,
            trickyCount: srs.trickyCount,
            mistakesDue: context.watch<LessonMistakes?>()?.dueCount ?? 0,
          );
          return TodayPlanCard(
            done: plan.doneCount,
            total: plan.stepCount,
            next: plan.nextStep?.title,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const TodayPlanScreen()),
            ),
          );
        }),
        const SizedBox(height: 16),
        StoryCard(progress: progress),
        const SizedBox(height: 16),
        DailyReviewCard(
          dueCount: srs.dueCount(),
          learned: srs.learnedCount,
          mastered: srs.masteredCount,
          total: _totalWords,
          roundSize: QuestionGenerator.questionsPerRound,
          onPlay: () => _launchReview(),
        ),
        const LessonMistakesButton(),
        const SizedBox(height: 16),
        // Level, XP, streak and the daily goal together in one quiet card.
        Container(
          key: const Key('today-stats'),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          decoration: BoxDecoration(
            color: AppTheme.card(context),
            borderRadius: BorderRadius.circular(AppTheme.radius),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              HomeStatsRow(progress: progress),
              const SizedBox(height: 16),
              LevelBar(progress: progress),
              const SizedBox(height: 14),
              DailyGoalBar(progress: progress),
              const SizedBox(height: 4),
              MarkTodayDone(progress: progress),
            ],
          ),
        ),
        const SizedBox(height: 16),
        WeeklyChallengeCard(progress: progress),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          key: const Key('today-more'),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(52),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppTheme.radius)),
          ),
          onPressed: () => setState(() => _tab = 1),
          icon: const Icon(Icons.school_rounded),
          label: const Text('More practice: speaking, listening and games'),
        ),
        const VersionFooter(),
      ],
    );
  }

  Widget _practiceTab(ProgressController progress) {
    return ListView(
      key: const PageStorageKey('practice'),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: [
        Text('Practice', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 4),
        Text(
          'Pick a topic, then any activity. Each one takes a few minutes.',
          style: TextStyle(color: AppTheme.muted(context), fontSize: 14),
        ),
        const SizedBox(height: 20),
        SectionTitle(
          title: 'Topics',
          trailing: _topic == null ? null : 'Showing ${_topic!.title}',
        ),
        const SizedBox(height: 12),
        TopicChips(
          selected: _topic,
          onSelected: (t) => setState(() => _topic = t),
        ),
        const SizedBox(height: 20),
        PracticeTiles(topic: _topic, onSpeak: _launchSpeak),
        const SizedBox(height: 24),
        const SectionTitle(title: 'Practice games'),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final perRow = constraints.maxWidth > 600 ? 3 : 2;
            final cards = [
              for (final mode in GameMode.values)
                GameModeCard(
                  mode: mode,
                  best: progress.bestScore(mode),
                  locked: _lockReason(progress, mode) != null,
                  lockedLabel: _lockReason(progress, mode) ?? '',
                  onTap: () => _onModeTap(progress, mode),
                ),
            ];
            // Rows of cards that grow with their text, so large text never
            // gets cut off.
            return Column(
              children: [
                for (var i = 0; i < cards.length; i += perRow) ...[
                  if (i > 0) const SizedBox(height: 16),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (var j = i; j < i + perRow; j++) ...[
                          if (j > i) const SizedBox(width: 16),
                          Expanded(
                            child: j < cards.length
                                ? ConstrainedBox(
                                    constraints:
                                        const BoxConstraints(minHeight: 176),
                                    child: cards[j],
                                  )
                                : const SizedBox.shrink(),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ],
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
