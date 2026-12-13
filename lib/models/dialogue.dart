/// One line of a conversation: who says it and what they say.
class DialogueLine {
  const DialogueLine(this.speaker, this.text);

  final String speaker;
  final String text;

  /// Read from JSON as a pair: `["Ravi", "Hello!"]`.
  factory DialogueLine.fromJson(List<dynamic> json) =>
      DialogueLine(json[0] as String, json[1] as String);

  List<String> toJson() => [speaker, text];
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

  factory ListenQuestion.fromJson(Map<String, dynamic> json) => ListenQuestion(
        prompt: json['prompt'] as String,
        options: _strings(json['options']),
        answer: json['answer'] as String,
      );

  Map<String, dynamic> toJson() =>
      {'prompt': prompt, 'options': options, 'answer': answer};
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

  factory Dialogue.fromJson(Map<String, dynamic> json) => Dialogue(
        id: json['id'] as String,
        title: json['title'] as String,
        level: (json['level'] as num).toInt(),
        situation: json['situation'] as String,
        lines: [
          for (final l in json['lines'] as List)
            DialogueLine.fromJson(l as List<dynamic>)
        ],
        questions: [
          for (final q in json['questions'] as List)
            ListenQuestion.fromJson(q as Map<String, dynamic>)
        ],
        dictation: [
          for (final i in json['dictation'] as List) (i as num).toInt()
        ],
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'level': level,
        'situation': situation,
        'lines': [for (final l in lines) l.toJson()],
        'questions': [for (final q in questions) q.toJson()],
        'dictation': dictation,
      };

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

List<String> _strings(Object? json) =>
    [for (final s in (json as List? ?? const [])) s as String];
