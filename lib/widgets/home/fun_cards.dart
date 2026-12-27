import 'package:flutter/material.dart';

import '../../data/story.dart';
import '../../data/weekly_challenge.dart';
import '../../screens/story_screen.dart';
import '../../state/progress_controller.dart';
import '../../theme/app_theme.dart';
import 'wide_tile.dart';

/// The home card for Ravi's story, saying which chapter is next.
class StoryCard extends StatelessWidget {
  const StoryCard({super.key, required this.progress});

  final ProgressController progress;

  @override
  Widget build(BuildContext context) {
    if (Story.all.isEmpty) return const SizedBox.shrink();
    final next = Story.nextIndex(progress);
    final String subtitle;
    if (next == null) {
      subtitle = 'You finished the whole story. Read it again any time.';
    } else {
      final chapter = Story.all[next];
      final state = Story.stateOf(next, progress);
      subtitle = state == ChapterState.tomorrow
          ? 'Chapter ${next + 1}, ${chapter.title}, opens tomorrow'
          : 'Chapter ${next + 1} is ready: ${chapter.title}';
    }
    return WideTile(
      key: const Key('home-story'),
      icon: Icons.auto_stories_rounded,
      title: Story.title,
      subtitle: subtitle,
      colors: StoryScreen.colors,
      onTap: () => Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => const StoryScreen())),
    );
  }
}

/// This week's challenge and how far along it is.
class WeeklyChallengeCard extends StatelessWidget {
  const WeeklyChallengeCard({super.key, required this.progress});

  final ProgressController progress;

  @override
  Widget build(BuildContext context) {
    final c = WeeklyChallenge.forWeek(progress.now);
    final have = WeeklyChallenge.progressNow(progress);
    final done = have >= c.target;
    const color = Color(0xFF8B5CF6);
    return Container(
      key: const Key('weekly-challenge'),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: AppTheme.card(context),
        borderRadius: BorderRadius.circular(AppTheme.radius),
        border: Border.all(
            color:
                done ? AppTheme.correct.withOpacity(0.6) : Colors.transparent),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(done ? Icons.verified_rounded : Icons.flag_rounded,
                  color: done ? AppTheme.correct : color),
              const SizedBox(width: 8),
              Expanded(
                child: Text("THIS WEEK'S CHALLENGE",
                    style: TextStyle(
                        color: AppTheme.muted(context),
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.1,
                        fontSize: 12)),
              ),
              const SizedBox(width: 8),
              Text('$have of ${c.target}',
                  key: const Key('weekly-challenge-count'),
                  style: const TextStyle(fontWeight: FontWeight.w800)),
            ],
          ),
          const SizedBox(height: 8),
          Text(c.title,
              style:
                  const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          Text(c.tamil,
              style: TextStyle(color: AppTheme.muted(context), fontSize: 13)),
          const SizedBox(height: 10),
          LinearProgressIndicator(
            value: have / c.target,
            minHeight: 8,
            color: done ? AppTheme.correct : color,
            borderRadius: BorderRadius.circular(4),
          ),
          if (done) ...[
            const SizedBox(height: 8),
            const Text('Done! A new challenge starts on Monday.'),
          ],
        ],
      ),
    );
  }
}

/// Last week in a few numbers: XP, days practised, the best day and
/// chapters read.
class WeeklyRecapCard extends StatelessWidget {
  const WeeklyRecapCard({super.key, required this.progress});

  final ProgressController progress;

  @override
  Widget build(BuildContext context) {
    final r = WeekRecap.lastWeek(progress);
    final rows = <(String, String)>[
      ('XP earned', '${r.xp}'),
      ('Days practised', '${r.activeDays} of 7'),
      ('Daily goal met', '${r.goalDays} ${r.goalDays == 1 ? 'day' : 'days'}'),
      if (r.bestDayName != null)
        ('Best day', '${r.bestDayName}, ${r.bestDayXp} XP'),
      ('Story chapters', '${r.chapters}'),
    ];
    final message = r.xp == 0
        ? 'No practice last week. A few minutes a day is enough to start again.'
        : r.activeDays >= 5
            ? 'A great week. Keep it going!'
            : 'Good work. Try for one more day this week.';
    return Container(
      key: const Key('weekly-recap'),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      decoration: BoxDecoration(
        color: AppTheme.card(context),
        borderRadius: BorderRadius.circular(AppTheme.radius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (label, value) in rows)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Expanded(child: Text(label)),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(value,
                        textAlign: TextAlign.end,
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 6),
          Text(message, style: TextStyle(color: AppTheme.muted(context))),
        ],
      ),
    );
  }
}
