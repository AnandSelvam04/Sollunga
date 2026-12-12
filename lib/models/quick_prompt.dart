/// Something a person might say to you in everyday life, that you answer
/// out loud straight away, without stopping to translate.
class QuickPrompt {
  const QuickPrompt({
    required this.id,
    required this.say,
    required this.where,
    required this.answers,
  });

  final String id;

  /// What the app says to the learner.
  final String say;

  /// Where you might hear it, like "A friend" or "At work".
  final String where;

  /// A few good ways to answer, shown after the learner replies.
  final List<String> answers;
}
