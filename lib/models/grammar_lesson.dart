/// One multiple-choice practice question in a grammar lesson.
class GrammarQuestion {
  const GrammarQuestion({
    required this.prompt,
    required this.options,
    required this.answer,
    required this.why,
  });

  /// A sentence with `___` where the answer goes.
  final String prompt;

  /// The choices shown, including [answer].
  final List<String> options;

  final String answer;

  /// A one-line reason shown after answering.
  final String why;

  factory GrammarQuestion.fromJson(Map<String, dynamic> json) =>
      GrammarQuestion(
        prompt: json['prompt'] as String,
        options: _strings(json['options']),
        answer: json['answer'] as String,
        why: json['why'] as String,
      );

  Map<String, dynamic> toJson() =>
      {'prompt': prompt, 'options': options, 'answer': answer, 'why': why};

  /// The prompt with the right answer filled in.
  String get completed => prompt.replaceFirst('___', answer);
}

/// A short grammar lesson: a plain explanation, a few examples and a
/// practice round.
class GrammarLesson {
  const GrammarLesson({
    required this.id,
    required this.title,
    required this.level,
    required this.summary,
    required this.rules,
    required this.examples,
    required this.questions,
    this.uses = const [],
    this.passage = const [],
    this.task,
    this.model,
  });

  /// Stable key used to save the best score.
  final String id;
  final String title;

  /// 1 = beginner, 2 = intermediate, 3 = advanced.
  final int level;

  /// One line shown in the lesson list.
  final String summary;

  /// The rule, in a few short points.
  final List<String> rules;

  /// Example sentences that follow the rule.
  final List<String> examples;

  /// Everyday situations where the rule is used, each with an example.
  /// Shown under "Where to use it"; empty for lessons without them.
  final List<String> uses;

  /// For a reading lesson: the text to read, one paragraph per item. It is
  /// shown first, and the questions ask about it.
  final List<String> passage;

  /// For a writing lesson: what to write, shown above a box to write in.
  final String? task;

  /// For a writing lesson: a good answer to compare with after writing.
  final String? model;

  bool get isReading => passage.isNotEmpty;

  bool get isWriting => task != null;

  final List<GrammarQuestion> questions;

  factory GrammarLesson.fromJson(Map<String, dynamic> json) => GrammarLesson(
        id: json['id'] as String,
        title: json['title'] as String,
        level: (json['level'] as num).toInt(),
        summary: json['summary'] as String,
        rules: _strings(json['rules']),
        examples: _strings(json['examples']),
        uses: json['uses'] == null ? const [] : _strings(json['uses']),
        passage: json['passage'] == null ? const [] : _strings(json['passage']),
        task: json['task'] as String?,
        model: json['model'] as String?,
        questions: [
          for (final q in json['questions'] as List)
            GrammarQuestion.fromJson(q as Map<String, dynamic>)
        ],
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'level': level,
        'summary': summary,
        'rules': rules,
        'examples': examples,
        if (uses.isNotEmpty) 'uses': uses,
        if (passage.isNotEmpty) 'passage': passage,
        if (task != null) 'task': task,
        if (model != null) 'model': model,
        'questions': [for (final q in questions) q.toJson()],
      };

  String get levelLabel =>
      const {
        1: 'Beginner',
        2: 'Intermediate',
      }[level] ??
      'Advanced';
}

List<String> _strings(Object? json) =>
    [for (final s in (json as List? ?? const [])) s as String];
