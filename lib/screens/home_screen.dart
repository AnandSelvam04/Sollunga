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
import '../widgets/stat_pill.dart';
import 'game_screen.dart';
import 'grammar_screen.dart';
import 'linking_screen.dart';
import 'listen_screen.dart';
import 'mistakes_screen.dart';
import 'patterns_screen.dart';
import 'quick_reply_screen.dart';
import 'sounds_screen.dart';
import 'speak_screen.dart';
import 'today_plan_screen.dart';
import 'verbs_screen.dart';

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
            _Header(progress: progress),
            const SizedBox(height: 20),
            _StatsRow(progress: progress),
            const SizedBox(height: 14),
            _LevelBar(progress: progress),
            const SizedBox(height: 14),
            _DailyGoalBar(progress: progress),
            const SizedBox(height: 22),
            _TodayPlanCard(
              done: plan.doneCount,
              total: plan.stepCount,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                    builder: (_) => const TodayPlanScreen()),
              ),
            ),
            const SizedBox(height: 16),
            _DailyReviewCard(
              dueCount: srs.dueCount(),
              learned: srs.learnedCount,
              mastered: srs.masteredCount,
              total: _totalWords,
              onPlay: () => _launchReview(),
            ),
            const SizedBox(height: 24),
            _SectionTitle(
              title: 'Topics',
              trailing: _topic == null ? null : 'Showing ${_topic!.title}',
            ),
            const SizedBox(height: 12),
            _TopicChips(
              selected: _topic,
              onSelected: (t) => setState(() => _topic = t),
            ),
            const SizedBox(height: 24),
            const _SectionTitle(title: 'Speak, listen and learn'),
            const SizedBox(height: 12),
            _WideTile(
              key: const Key('home-speak'),
              icon: Icons.mic_rounded,
              title: 'Speak It',
              subtitle: _topic == null
                  ? 'Say new words out loud and use them in your own sentences'
                  : 'Speak with words from ${_topic!.title}',
              colors: SpeakScreen.colors,
              onTap: _launchSpeak,
            ),
            const SizedBox(height: 12),
            _WideTile(
              key: const Key('home-patterns'),
              icon: Icons.format_quote_rounded,
              title: 'Sentence patterns',
              subtitle:
                  'Ready-made sentence starts to build your own sentences',
              colors: PatternsScreen.colors,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const PatternsScreen()),
              ),
            ),
            const SizedBox(height: 12),
            _WideTile(
              key: const Key('home-quick'),
              icon: Icons.bolt_rounded,
              title: 'Quick replies',
              subtitle: 'Answer out loud in a few seconds, without translating',
              colors: QuickReplyScreen.colors,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                    builder: (_) => const QuickReplyScreen()),
              ),
            ),
            const SizedBox(height: 12),
            _WideTile(
              key: const Key('home-listen'),
              icon: Icons.headphones_rounded,
              title: 'Listen',
              subtitle: 'Everyday conversations: hear, answer and type',
              colors: ListenScreen.colors,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const ListenScreen()),
              ),
            ),
            const SizedBox(height: 12),
            _WideTile(
              key: const Key('home-grammar'),
              icon: Icons.menu_book_rounded,
              title: 'Grammar',
              subtitle: 'Short lessons with a practice round each',
              colors: const [Color(0xFF3D8BFF), Color(0xFF6D5EF6)],
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const GrammarScreen()),
              ),
            ),
            const SizedBox(height: 12),
            _WideTile(
              key: const Key('home-verbs'),
              icon: Icons.swap_horiz_rounded,
              title: 'Verbs',
              subtitle: 'Is or was, have or had, has been, make or do',
              colors: VerbsScreen.colors,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const VerbsScreen()),
              ),
            ),
            const SizedBox(height: 12),
            _WideTile(
              key: const Key('home-mistakes'),
              icon: Icons.spellcheck_rounded,
              title: 'Common mistakes',
              subtitle: 'Discuss about, return back, I am having: say it right',
              colors: MistakesScreen.colors,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const MistakesScreen()),
              ),
            ),
            const SizedBox(height: 12),
            _WideTile(
              key: const Key('home-linking'),
              icon: Icons.link_rounded,
              title: 'Connecting words',
              subtitle: 'Because, although, unless, however and more',
              colors: LinkingScreen.colors,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const LinkingScreen()),
              ),
            ),
            const SizedBox(height: 12),
            _WideTile(
              key: const Key('home-sounds'),
              icon: Icons.graphic_eq_rounded,
              title: 'Sounds',
              subtitle: 'V and W, Z, TH, F and word stress',
              colors: SoundsScreen.colors,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const SoundsScreen()),
              ),
            ),
            const SizedBox(height: 24),
            const _SectionTitle(title: 'Practice games'),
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

class _Header extends StatelessWidget {
  const _Header({required this.progress});

  final ProgressController progress;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          height: 46,
          width: 46,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppTheme.primary, AppTheme.accent],
            ),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(Icons.auto_awesome_rounded, color: Colors.white),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Sollunga',
                  style: Theme.of(context).textTheme.headlineMedium),
              Text(
                'Play your way to better English',
                style: TextStyle(color: AppTheme.muted(context), fontSize: 13),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Reset progress',
          onPressed: () => _confirmReset(context),
          icon: const Icon(Icons.restart_alt_rounded),
        ),
      ],
    );
  }

  Future<void> _confirmReset(BuildContext context) async {
    final progressCtrl = context.read<ProgressController>();
    final srs = context.read<SrsController>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset progress?'),
        content: const Text(
            'This clears your XP, level, streaks, daily goal, best scores and '
            'review history.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (confirmed ?? false) {
      await progressCtrl.resetAll();
      await srs.resetAll();
    }
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.progress});

  final ProgressController progress;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: StatPill(
            icon: Icons.military_tech_rounded,
            label: 'Level',
            value: '${progress.level}',
            color: AppTheme.primary,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: StatPill(
            icon: Icons.bolt_rounded,
            label: 'Total XP',
            value: '${progress.xp}',
            color: AppTheme.accent,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: StatPill(
            icon: Icons.local_fire_department_rounded,
            label: 'Day streak',
            value: '${progress.dayStreak}',
            color: AppTheme.streakColor,
          ),
        ),
      ],
    );
  }
}

class _LevelBar extends StatelessWidget {
  const _LevelBar({required this.progress});

  final ProgressController progress;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Level ${progress.level}',
                style: const TextStyle(fontWeight: FontWeight.w700)),
            Text(
              '${progress.xpIntoLevel} / ${progress.xpForNextLevel} XP',
              style: TextStyle(color: AppTheme.muted(context), fontSize: 12.5),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: progress.levelProgress),
            duration: const Duration(milliseconds: 500),
            builder: (context, value, _) => LinearProgressIndicator(
              value: value,
              minHeight: 12,
              backgroundColor: AppTheme.primary.withOpacity(0.15),
              valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primary),
            ),
          ),
        ),
      ],
    );
  }
}

class _DailyGoalBar extends StatelessWidget {
  const _DailyGoalBar({required this.progress});

  final ProgressController progress;

  @override
  Widget build(BuildContext context) {
    final met = progress.dailyGoalMet;
    final streak = progress.dayStreak;
    final String note;
    if (met) {
      note = 'Goal met! Come back tomorrow to keep your streak.';
    } else if (!progress.playedToday && streak > 0) {
      note = 'Play a round today to keep your $streak-day streak.';
    } else {
      note = 'Earn ${ProgressController.dailyGoalXp} XP a day to build '
          'the habit.';
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(
                  met ? Icons.check_circle_rounded : Icons.flag_rounded,
                  size: 18,
                  color: met ? AppTheme.correct : AppTheme.streakColor,
                ),
                const SizedBox(width: 6),
                const Text('Daily goal',
                    style: TextStyle(fontWeight: FontWeight.w700)),
              ],
            ),
            Text(
              '${progress.todayXp} / ${ProgressController.dailyGoalXp} XP',
              style: TextStyle(color: AppTheme.muted(context), fontSize: 12.5),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: progress.dailyGoalProgress,
            minHeight: 8,
            backgroundColor: AppTheme.streakColor.withOpacity(0.15),
            valueColor: AlwaysStoppedAnimation<Color>(
                met ? AppTheme.correct : AppTheme.streakColor),
            semanticsLabel: 'Daily goal',
          ),
        ),
        const SizedBox(height: 6),
        Text(
          note,
          style: TextStyle(color: AppTheme.muted(context), fontSize: 12.5),
        ),
      ],
    );
  }
}

/// The home card for today's plan, with how many parts are done.
class _TodayPlanCard extends StatelessWidget {
  const _TodayPlanCard({
    required this.done,
    required this.total,
    required this.onTap,
  });

  final int done;
  final int total;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final finished = done >= total;
    return Material(
      key: const Key('home-plan'),
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: TodayPlanScreen.colors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      finished
                          ? Icons.emoji_events_rounded
                          : Icons.today_rounded,
                      color: Colors.white,
                      size: 26,
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      "Today's plan",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 19,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '$done/$total',
                      key: const Key('home-plan-count'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 17,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  finished
                      ? 'All done for today. Come back tomorrow!'
                      : '5 minutes: a lesson, a sound, words and quick replies',
                  style: const TextStyle(color: Colors.white),
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: total == 0 ? 0 : done / total,
                    minHeight: 8,
                    color: Colors.white,
                    backgroundColor: Colors.white.withOpacity(0.3),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DailyReviewCard extends StatelessWidget {
  const _DailyReviewCard({
    required this.dueCount,
    required this.learned,
    required this.mastered,
    required this.total,
    required this.onPlay,
  });

  final int dueCount;
  final int learned;
  final int mastered;
  final int total;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPlay,
        borderRadius: BorderRadius.circular(24),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(
              colors: [AppTheme.primary, AppTheme.accent],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primary.withOpacity(0.35),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.psychology_rounded,
                      color: Colors.white, size: 26),
                  const SizedBox(width: 10),
                  const Text(
                    'Daily Review',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 19,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.22),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '$dueCount due',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 12.5,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Smart practice that brings back the words you find '
                'trickiest, right when you are about to forget them.',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.92),
                  fontSize: 13,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  _MiniStat(label: 'Learned', value: '$learned/$total'),
                  const SizedBox(width: 20),
                  _MiniStat(label: 'Mastered', value: '$mastered'),
                  const Spacer(),
                  const CircleAvatar(
                    backgroundColor: Colors.white,
                    radius: 22,
                    child: Icon(Icons.play_arrow_rounded,
                        color: AppTheme.primary, size: 28),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w800,
            fontSize: 16,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.85),
            fontSize: 11.5,
          ),
        ),
      ],
    );
  }
}

class _TopicChips extends StatelessWidget {
  const _TopicChips({required this.selected, required this.onSelected});

  final Topic? selected;
  final ValueChanged<Topic?> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _Chip(
            label: 'All',
            icon: Icons.grid_view_rounded,
            color: AppTheme.primary,
            selected: selected == null,
            onTap: () => onSelected(null),
          ),
          for (final topic in Topic.values)
            _Chip(
              label: topic.title,
              icon: topic.icon,
              color: topic.color,
              selected: selected == topic,
              onTap: () => onSelected(topic),
            ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.icon,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: selected ? color : color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Icon(icon, size: 17, color: selected ? Colors.white : color),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: TextStyle(
                    color: selected ? Colors.white : color,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, this.trailing});

  final String title;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleLarge),
        if (trailing != null)
          Text(trailing!,
              style: TextStyle(color: AppTheme.muted(context), fontSize: 12.5)),
      ],
    );
  }
}

class _WideTile extends StatelessWidget {
  const _WideTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.colors,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final List<Color> colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '$title. $subtitle',
      excludeSemantics: true,
      child: Material(
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: BoxDecoration(gradient: LinearGradient(colors: colors)),
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(icon, color: Colors.white, size: 32),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 17,
                                fontWeight: FontWeight.w800)),
                        const SizedBox(height: 2),
                        Text(subtitle,
                            style: const TextStyle(
                                color: Colors.white, fontSize: 13)),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded, color: Colors.white),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
