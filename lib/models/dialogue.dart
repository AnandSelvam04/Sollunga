/// One line of a conversation: who says it and what they say.
class DialogueLine {
  const DialogueLine(this.speaker, this.text);

  final String speaker;
  final String text;
}

/// A multiple-choice question about what was said in a conversation.
class ListenQuestion {
  const ListenQuestion({
    required this.prompt,
    required this.options,
    required this.answer,
  });

  final String prompt;

  /// The choices shown, including [answer].
  final List<String> options;

  final String answer;
}

/// A short everyday conversation for listening practice: hear it, answer a
/// few questions, then type some of its lines from what you hear.
class Dialogue {
  const Dialogue({
    required this.id,
    required this.title,
    required this.level,
    required this.situation,
    required this.lines,
    required this.questions,
    required this.dictation,
  });

  /// Stable key used to save the best score.
  final String id;
  final String title;

  /// 1 = beginner, 2 = intermediate, 3 = advanced.
  final int level;

  /// One line that sets the scene.
  final String situation;

  final List<DialogueLine> lines;
  final List<ListenQuestion> questions;

  /// Indexes into [lines] that the learner types from what they hear.
  final List<int> dictation;

  /// The people who speak, in the order they first speak.
  List<String> get speakers {
    final seen = <String>[];
    for (final line in lines) {
      if (!seen.contains(line.speaker)) seen.add(line.speaker);
    }
    return seen;
  }

  /// Questions plus lines to type.
  int get total => questions.length + dictation.length;

  String get levelLabel =>
      const {
        1: 'Beginner',
        2: 'Intermediate',
      }[level] ??
      'Advanced';
}
