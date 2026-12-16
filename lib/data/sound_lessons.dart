// The sound lessons: English sounds that are hard for Tamil speakers.
// The lessons themselves are in assets/data/sound_lessons.json.
import '../models/sound_lesson.dart';

/// Lessons on sounds like v and w, z, th and word stress.
class SoundLessons {
  const SoundLessons._();

  static List<SoundLesson> _all = const [];

  /// Every sound lesson.
  static List<SoundLesson> get all => _all;

  /// Replaces the list with the items in [json], from
  /// `assets/data/sound_lessons.json`.
  static void load(List<dynamic> json) {
    _all = List.unmodifiable([
      for (final x in json) SoundLesson.fromJson(x as Map<String, dynamic>),
    ]);
  }
}
