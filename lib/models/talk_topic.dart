/// A topic to talk about for one minute, with ideas, useful phrases and an
/// example answer to listen to first.
class TalkTopic {
  const TalkTopic({
    required this.id,
    required this.title,
    required this.level,
    required this.prompt,
    required this.ideas,
    required this.phrases,
    required this.model,
    this.uses = const [],
  });

  /// Stable key used to save the best score.
  final String id;
  final String title;

  /// 1 = beginner, 2 = intermediate, 3 = advanced.
  final int level;

  /// What to talk about, as a question or instruction.
  final String prompt;

  /// Points to cover, in order, so the learner never runs out of things to say.
  final List<String> ideas;

  /// Sentence starts that help, like "I grew up in…".
  final List<String> phrases;

  /// An example answer of about a minute.
  final String model;

  /// Real situations where this kind of talk comes up.
  final List<String> uses;

  factory TalkTopic.fromJson(Map<String, dynamic> json) => TalkTopic(
        id: json['id'] as String,
        title: json['title'] as String,
        level: (json['level'] as num).toInt(),
        prompt: json['prompt'] as String,
        ideas: _strings(json['ideas']),
        phrases: _strings(json['phrases']),
        model: json['model'] as String,
        uses: _strings(json['uses']),
      );

  String get levelLabel =>
      const {1: 'Beginner', 2: 'Intermediate'}[level] ?? 'Advanced';

  /// The best score out of [maxScore] for [words] spoken in a minute: one
  /// point for every ten words.
  static int scoreFor(int words) => (words ~/ 10).clamp(0, maxScore);

  /// The highest score: 100 words or more in a minute.
  static const int maxScore = 10;
}

List<String> _strings(Object? json) =>
    [for (final s in (json as List? ?? const [])) s as String];
