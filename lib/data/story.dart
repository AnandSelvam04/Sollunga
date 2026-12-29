// The story chapters themselves are in assets/data/story.json.
import '../models/story_chapter.dart';
import '../state/progress_controller.dart';

/// Where a chapter stands for the learner.
enum ChapterState {
  /// Finished at least once.
  done,

  /// Ready to read and listen to now.
  open,

  /// The chapter before it was finished today, so it opens tomorrow.
  tomorrow,

  /// An earlier chapter is still to do.
  locked,
}

/// Ravi's story: a new job in Chennai, one short chapter a day.
class Story {
  const Story._();

  /// The story's name, shown on its card.
  static const String title = "Ravi's new job in Chennai";

  static List<StoryChapter> _all = const [];

  /// Every chapter, in order.
  static List<StoryChapter> get all => _all;

  /// Replaces the chapters with those in [json], from
  /// `assets/data/story.json`.
  static void load(List<dynamic> json) {
    _all = List.unmodifiable([
      for (final x in json) StoryChapter.fromJson(x as Map<String, dynamic>),
    ]);
  }

  /// Where chapter [index] stands. The first chapter is always open. Each
  /// later one opens once the one before is finished, on a later day, so
  /// there is a new chapter to look forward to each day.
  static ChapterState stateOf(int index, ProgressController progress) {
    if (progress.storyDoneDay(_all[index].id) != null) return ChapterState.done;
    if (index == 0) return ChapterState.open;
    final before = progress.storyDoneDay(_all[index - 1].id);
    if (before == null) return ChapterState.locked;
    final today = ProgressController.dayKey(progress.now);
    return before.compareTo(today) < 0
        ? ChapterState.open
        : ChapterState.tomorrow;
  }

  /// The first chapter that isn't finished, or null when all are.
  static int? nextIndex(ProgressController progress) {
    for (var i = 0; i < _all.length; i++) {
      if (progress.storyDoneDay(_all[i].id) == null) return i;
    }
    return null;
  }
}
