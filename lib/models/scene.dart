/// A line the other person says, with its Tamil meaning. In JSON it is a
/// pair: `["Hello!", "வணக்கம்!"]`.
class SceneLine {
  const SceneLine(this.text, this.tamil);

  final String text;
  final String tamil;

  factory SceneLine.fromJson(List<dynamic> json) =>
      SceneLine(json[0] as String, json[1] as String);

  /// This line followed by [next], as one turn.
  SceneLine then(SceneLine next) =>
      SceneLine('$text ${next.text}', '$tamil ${next.tamil}');
}

/// One way a conversation can go from a question: if the answer has any of
/// the words in [when], the other person says [reply] and goes on to [to].
class ScenePath {
  const ScenePath({this.when = const [], required this.reply, required this.to});

  /// Words and phrases to look for, any one of them. `@yes` and `@no` stand
  /// for every common way of saying yes or no.
  final List<String> when;
  final SceneLine reply;

  /// The id of the next [SceneNode].
  final String to;

  factory ScenePath.fromJson(Map<String, dynamic> json) => ScenePath(
        when: _strings(json['when']),
        reply: SceneLine.fromJson(json['reply'] as List<dynamic>),
        to: json['to'] as String,
      );
}

/// One thing the other person says, and where each kind of answer leads.
class SceneNode {
  const SceneNode({
    required this.say,
    this.again,
    this.ideas = const [],
    this.paths = const [],
    this.otherwise,
    this.open,
    this.openWords = defaultOpenWords,
    this.you,
  });

  /// Words in an answer to an open question that count as a real answer.
  static const int defaultOpenWords = 3;

  final SceneLine say;

  /// The same question asked more simply, when the answer wasn't understood.
  final SceneLine? again;

  /// Answers the learner could give, shown when they ask for ideas.
  final List<String> ideas;

  /// Tried in order; the first that fits the answer is taken.
  final List<ScenePath> paths;

  /// Where the talk goes after a second answer that isn't understood, so it
  /// never gets stuck.
  final ScenePath? otherwise;

  /// For a question with no fixed answers ("Tell me about yourself"): where
  /// any answer of [openWords] words or more leads.
  final ScenePath? open;
  final int openWords;

  /// What the other person says when asked "What about you?".
  final SceneLine? you;

  /// True for the last line of a conversation.
  bool get isEnd => otherwise == null;

  factory SceneNode.fromJson(Map<String, dynamic> json) {
    SceneLine? line(String key) => json[key] == null
        ? null
        : SceneLine.fromJson(json[key] as List<dynamic>);
    ScenePath? path(String key) => json[key] == null
        ? null
        : ScenePath.fromJson(json[key] as Map<String, dynamic>);
    final open = json['open'] as Map<String, dynamic>?;
    return SceneNode(
      say: line('say')!,
      again: line('again'),
      ideas: _strings(json['ideas']),
      paths: [
        for (final p in (json['paths'] as List? ?? const []))
          ScenePath.fromJson(p as Map<String, dynamic>),
      ],
      otherwise: path('else'),
      open: path('open'),
      openWords: (open?['words'] as num?)?.toInt() ?? defaultOpenWords,
      you: line('you'),
    );
  }
}

/// A conversation that changes with what the learner says. It follows
/// prepared paths, all kept in the app, so it needs no internet of its own.
class Scene {
  const Scene({
    required this.id,
    required this.title,
    required this.level,
    required this.goals,
    required this.partner,
    required this.icon,
    required this.place,
    required this.start,
    required this.nodes,
  });

  /// Stable key used to save the best score.
  final String id;
  final String title;

  /// 1 = beginner, 2 = intermediate, 3 = advanced.
  final int level;

  /// The names of the learning goals this conversation helps with, the one
  /// it helps most first.
  final List<String> goals;

  /// Who the learner talks to.
  final String partner;

  /// The name of the picture shown in the list.
  final String icon;

  /// One line that sets the scene.
  final SceneLine place;

  /// The id of the first [SceneNode].
  final String start;
  final Map<String, SceneNode> nodes;

  factory Scene.fromJson(Map<String, dynamic> json) => Scene(
        id: json['id'] as String,
        title: json['title'] as String,
        level: (json['level'] as num).toInt(),
        goals: _strings(json['goals']),
        partner: json['partner'] as String,
        icon: json['icon'] as String,
        place: SceneLine.fromJson(json['place'] as List<dynamic>),
        start: json['start'] as String,
        nodes: {
          for (final e in (json['nodes'] as Map<String, dynamic>).entries)
            e.key: SceneNode.fromJson(e.value as Map<String, dynamic>),
        },
      );

  String get levelLabel =>
      const {
        1: 'Beginner',
        2: 'Intermediate',
      }[level] ??
      'Advanced';
}

List<String> _strings(Object? json) =>
    [for (final s in (json as List? ?? const [])) s as String];
