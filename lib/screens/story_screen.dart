import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/story.dart';
import '../models/story_chapter.dart';
import '../services/speaker.dart';
import '../state/progress_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/tamil_hint.dart';
import 'listen_screen.dart';

/// Ravi's story, chapter by chapter. A new chapter opens each day once the
/// one before is finished.
class StoryScreen extends StatelessWidget {
  const StoryScreen({super.key});

  static const List<Color> colors = [Color(0xFFEC4899), Color(0xFF8B5CF6)];

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<ProgressController>();
    final chapters = Story.all;
    return Scaffold(
      appBar: AppBar(title: const Text('Story')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          Text(Story.title,
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          Text(
            'Follow Ravi from Madurai to his first job in Chennai. Finish a '
            'chapter, and the next one opens tomorrow.',
            style: TextStyle(color: AppTheme.muted(context)),
          ),
          const SizedBox(height: 6),
          Text('${progress.storyChaptersDone} of ${chapters.length} chapters '
              'done'),
          const SizedBox(height: 16),
          for (var i = 0; i < chapters.length; i++) ...[
            _ChapterTile(
              index: i,
              chapter: chapters[i],
              state: Story.stateOf(i, progress),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

class _ChapterTile extends StatelessWidget {
  const _ChapterTile(
      {required this.index, required this.chapter, required this.state});

  final int index;
  final StoryChapter chapter;
  final ChapterState state;

  @override
  Widget build(BuildContext context) {
    final color = StoryScreen.colors.first;
    final (icon, note) = switch (state) {
      ChapterState.done => (Icons.check_circle_rounded, 'Done'),
      ChapterState.open => (Icons.play_circle_fill_rounded, 'Ready'),
      ChapterState.tomorrow => (Icons.schedule_rounded, 'Opens tomorrow'),
      ChapterState.locked => (
          Icons.lock_outline_rounded,
          'Finish chapter $index first'
        ),
    };
    final canOpen = state == ChapterState.open || state == ChapterState.done;
    return Material(
      color: AppTheme.card(context),
      borderRadius: BorderRadius.circular(AppTheme.radius),
      child: ListTile(
        key: Key('story-item-${chapter.id}'),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.radius)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(canOpen ? 0.15 : 0.06),
          child: Text('${index + 1}',
              style: TextStyle(
                  color: canOpen ? color : AppTheme.muted(context),
                  fontWeight: FontWeight.w800)),
        ),
        title: Text(chapter.title,
            style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(note),
        trailing: Icon(icon,
            color: state == ChapterState.done
                ? AppTheme.correct
                : canOpen
                    ? color
                    : AppTheme.muted(context)),
        onTap: canOpen
            ? () => Navigator.of(context).push(MaterialPageRoute<void>(
                builder: (_) => StoryChapterScreen(chapter: chapter)))
            : null,
      ),
    );
  }
}

/// One chapter: what happens, its new words with Tamil, then the
/// conversation to listen to and answer questions on.
class StoryChapterScreen extends StatelessWidget {
  const StoryChapterScreen({super.key, required this.chapter});

  final StoryChapter chapter;

  Future<void> _listen(BuildContext context) async {
    final progress = context.read<ProgressController>();
    await Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => ListenDialogueScreen(dialogue: chapter.dialogue)));
    if (progress.listenBest(chapter.id) > 0) {
      await progress.finishStoryChapter(chapter.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final speaker = context.read<Speaker>();
    final progress = context.watch<ProgressController>();
    final day = progress.storyDoneDay(chapter.id);
    final done = day != null;
    final doneToday = day == ProgressController.dayKey(progress.now);
    return Scaffold(
      appBar: AppBar(title: Text(chapter.title)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          Text(chapter.dialogue.situation,
              style: Theme.of(context).textTheme.titleMedium),
          TamilHint(chapter.tamil),
          const SizedBox(height: 20),
          Text('NEW WORDS',
              style: TextStyle(
                  color: AppTheme.muted(context),
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.1,
                  fontSize: 12.5)),
          const SizedBox(height: 8),
          for (final (word, tamil) in chapter.words)
            Card(
              child: ListTile(
                key: Key('story-word-$word'),
                title: Text(word,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text(tamil),
                trailing: IconButton(
                  tooltip: 'Listen',
                  icon: const Icon(Icons.volume_up_rounded),
                  onPressed: () => speaker.speak(word),
                ),
              ),
            ),
          const SizedBox(height: 20),
          FilledButton.icon(
            key: const Key('story-listen'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(54),
              backgroundColor: StoryScreen.colors.first,
            ),
            onPressed: () => _listen(context),
            icon: const Icon(Icons.headphones_rounded),
            label: Text(done ? 'Listen again' : 'Listen to the chapter'),
          ),
          if (doneToday) ...[
            const SizedBox(height: 10),
            const Text('Chapter done. The next one opens tomorrow.',
                textAlign: TextAlign.center),
          ],
        ],
      ),
    );
  }
}
