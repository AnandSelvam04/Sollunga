/// A ready-made start for a sentence, like "I'm planning to …", that the
/// learner can reach for instead of translating word by word from their
/// mother tongue.
class SentencePattern {
  const SentencePattern({
    required this.id,
    required this.group,
    required this.level,
    required this.pattern,
    required this.use,
    required this.keys,
    required this.examples,
    required this.prompts,
  });

  /// Stable key used to save the best score.
  final String id;

  /// The kind of thing the pattern helps you say, like "Plans and wishes".
  final String group;

  /// 1 = beginner, 2 = intermediate, 3 = advanced.
  final int level;

  /// The pattern as shown, like "I'm planning to + verb".
  final String pattern;

  /// When to use it, in one plain sentence.
  final String use;

  /// The fixed words that show the pattern was used. Any one of these
  /// counts ("not sure whether" or "not sure if"). Written the way speech
  /// recognition hears them: lowercase, with no apostrophes.
  final List<String> keys;

  /// Example sentences to hear and read.
  final List<String> examples;

  /// Situations the learner answers with a sentence of their own.
  final List<String> prompts;

  String get levelLabel =>
      const ['Beginner', 'Intermediate', 'Advanced'][(level - 1).clamp(0, 2)];
}
