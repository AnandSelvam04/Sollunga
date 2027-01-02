import '../models/scene.dart';
import 'answer_match.dart';

/// One bubble in a conversation.
class TalkTurn {
  TalkTurn.partner(SceneLine line)
      : mine = false,
        text = line.text,
        tamil = line.tamil;

  const TalkTurn.mine(this.text)
      : mine = true,
        tamil = null;

  /// True for what the learner said.
  final bool mine;
  final String text;
  final String? tamil;
}

/// What happened after an answer.
enum TalkResult {
  /// Nothing was heard, so nothing changed.
  silent,

  /// The other person said the line again, as asked.
  repeated,

  /// The answer wasn't understood: the question was asked more simply.
  tryAgain,

  /// The answer was understood and the talk went on.
  understood,

  /// Two answers weren't understood, so the talk went on anyway.
  movedOn,
}

/// Runs one conversation: takes each answer, decides what the other person
/// says next, and keeps the lines said so far. It always reaches an end,
/// whatever the learner says.
class SceneTalk {
  SceneTalk(this.scene) : _nodeId = scene.start {
    _turns.add(TalkTurn.partner(node.say));
  }

  final Scene scene;
  final List<TalkTurn> _turns = [];
  final List<_Before> _history = [];
  String _nodeId;
  int _misses = 0;
  int _answered = 0;
  int _understood = 0;

  /// Said before the simpler question, in turns.
  static const List<SceneLine> sorry = [
    SceneLine("Sorry, I didn't quite get that.",
        'மன்னிக்கவும், சரியாகப் புரியவில்லை.'),
    SceneLine('Sorry, could you say that another way?',
        'மன்னிக்கவும், வேறு விதமாகச் சொல்ல முடியுமா?'),
  ];

  /// Said when the learner doesn't know what to say.
  static const SceneLine takeYourTime = SceneLine(
      "That's all right, take your time.", 'பரவாயில்லை, நிதானமாகச் சொல்லுங்கள்.');

  /// Said before a line that was asked for again.
  static const SceneLine sure = SceneLine('Sure.', 'சரி.');

  SceneNode get node => scene.nodes[_nodeId]!;
  String get nodeId => _nodeId;

  /// Every line said so far, oldest first.
  List<TalkTurn> get turns => List.unmodifiable(_turns);

  /// What the learner has said, oldest first.
  List<String> get said => [
        for (final t in _turns)
          if (t.mine) t.text,
      ];

  /// The last thing the other person said.
  TalkTurn get lastLine => _turns.lastWhere((t) => !t.mine);

  /// Questions the talk has moved on from.
  int get answered => _answered;

  /// How many of them were answered with something it understood.
  int get understood => _understood;

  bool get finished => node.isEnd;

  /// True after an answer to this question wasn't understood.
  bool get missed => _misses > 0;

  /// Takes what the learner said and moves the conversation on.
  TalkResult answer(String heard) {
    if (finished) return TalkResult.silent;
    final text = heard.trim();
    final (kind, path) = AnswerMatch.read(node, text);
    if (kind == AnswerKind.silent) return TalkResult.silent;
    _history.add(
        _Before(_nodeId, _turns.length, _misses, _answered, _understood));
    _turns.add(TalkTurn.mine(text));
    switch (kind) {
      case AnswerKind.path || AnswerKind.open:
        _understood++;
        _moveTo(path!, asked: AnswerMatch.asksBack(text));
        return TalkResult.understood;
      case AnswerKind.repeat:
        _turns.add(TalkTurn.partner(sure.then(node.say)));
        return TalkResult.repeated;
      default:
        _misses++;
        if (_misses == 1) {
          final first = kind == AnswerKind.unsure
              ? takeYourTime
              : sorry[_answered % sorry.length];
          _turns.add(TalkTurn.partner(first.then(node.again ?? node.say)));
          return TalkResult.tryAgain;
        }
        _moveTo(node.otherwise!);
        return TalkResult.movedOn;
    }
  }

  void _moveTo(ScenePath path, {bool asked = false}) {
    final you = node.you;
    var line = path.reply;
    if (asked && you != null) line = line.then(you);
    _answered++;
    _misses = 0;
    _nodeId = path.to;
    _turns.add(TalkTurn.partner(line.then(node.say)));
  }

  bool get canUndo => _history.isNotEmpty;

  /// Takes back the last answer, for when the phone heard it wrong.
  void undo() {
    if (_history.isEmpty) return;
    final b = _history.removeLast();
    _nodeId = b.nodeId;
    _turns.removeRange(b.turns, _turns.length);
    _misses = b.misses;
    _answered = b.answered;
    _understood = b.understood;
  }
}

/// Where the talk stood before an answer.
class _Before {
  const _Before(
      this.nodeId, this.turns, this.misses, this.answered, this.understood);

  final String nodeId;
  final int turns;
  final int misses;
  final int answered;
  final int understood;
}
