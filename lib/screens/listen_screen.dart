import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/dialogues.dart';
import '../data/listen_check.dart';
import '../data/speech_check.dart';
import '../models/dialogue.dart';
import '../models/game_mode.dart';
import '../services/speaker.dart';
import '../state/progress_controller.dart';
import '../theme/app_theme.dart';
import 'result_screen.dart';
import 'role_play_screen.dart';

/// The list of everyday conversations, from beginner to advanced.
class ListenScreen extends StatelessWidget {
  const ListenScreen({super.key});

  static const List<Color> colors = [Color(0xFF14B8A6), Color(0xFF0EA5E9)];

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<ProgressController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Listen')),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        itemCount: Dialogues.all.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, i) {
          final dialogue = Dialogues.all[i];
          final best = progress.listenBest(dialogue.id);
          return Material(
            color: AppTheme.card(context),
            borderRadius: BorderRadius.circular(AppTheme.radius),
            child: ListTile(
              key: Key('listen-item-${dialogue.id}'),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radius)),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              leading: CircleAvatar(
                backgroundColor: colors.first.withOpacity(0.15),
                child: Icon(Icons.headphones_rounded, color: colors.first),
              ),
              title: Text(dialogue.title,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text('${dialogue.levelLabel} · ${dialogue.situation}'),
              trailing: best == 0
                  ? const Icon(Icons.chevron_right_rounded)
                  : Text('$best/${dialogue.total}',
                      style: TextStyle(
                          color: best == dialogue.total
                              ? AppTheme.correct
                              : AppTheme.muted(context),
                          fontWeight: FontWeight.w700)),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ListenDialogueScreen(dialogue: dialogue),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

enum _Stage { listen, questions, typing }

/// One conversation: hear it, answer questions about it, then type lines
/// from what you hear.
class ListenDialogueScreen extends StatefulWidget {
  const ListenDialogueScreen({super.key, required this.dialogue});

  final Dialogue dialogue;

  @override
  State<ListenDialogueScreen> createState() => _ListenDialogueScreenState();
}

class _ListenDialogueScreenState extends State<ListenDialogueScreen> {
  _Stage _stage = _Stage.listen;
  bool _showWords = false;
  int _index = 0;
  String? _chosen;
  int _correct = 0;

  final TextEditingController _typed = TextEditingController();
  bool _checked = false;
  int _score = 0;

  late Speaker _speaker;

  Dialogue get _d => widget.dialogue;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _speaker = context.read<Speaker>();
  }

  @override
  void dispose() {
    _speaker.stop();
    _typed.dispose();
    super.dispose();
  }

  /// How much faster natural-speed play is than the chosen speed.
  static const double fastFactor = 1.35;

  Future<void> _playAll({bool slow = false, bool fast = false}) async {
    final speakers = _d.speakers;
    final before = _speaker.speed;
    if (fast) _speaker.speed = before * fastFactor;
    try {
      await _speaker.speakConversation(
        [for (final l in _d.lines) l.text],
        speakerOf: [for (final l in _d.lines) speakers.indexOf(l.speaker)],
        slow: slow,
      );
    } finally {
      if (fast) _speaker.speed = before;
    }
  }

  void _startQuestions() {
    _speaker.stop();
    setState(() {
      _stage = _Stage.questions;
      _index = 0;
      _chosen = null;
    });
  }

  void _choose(String option) {
    if (_chosen != null) return;
    setState(() {
      _chosen = option;
      if (option == _d.questions[_index].answer) _correct++;
    });
  }

  void _nextQuestion() {
    if (_index < _d.questions.length - 1) {
      setState(() {
        _index++;
        _chosen = null;
      });
      return;
    }
    setState(() {
      _stage = _Stage.typing;
      _index = 0;
      _typed.clear();
      _checked = false;
    });
    _speaker.speak(_typingLine.text);
  }

  DialogueLine get _typingLine => _d.lines[_d.dictation[_index]];

  void _check() {
    if (_checked) return;
    final score = ListenCheck.score(_typingLine.text, _typed.text);
    setState(() {
      _checked = true;
      _score = score;
      if (score >= ListenCheck.passScore) _correct++;
    });
  }

  Future<void> _nextTyping() async {
    if (_index < _d.dictation.length - 1) {
      setState(() {
        _index++;
        _typed.clear();
        _checked = false;
      });
      _speaker.speak(_typingLine.text);
      return;
    }
    await _finish();
  }

  Future<void> _finish() async {
    _speaker.stop();
    final progress = context.read<ProgressController>();
    final before = progress.unlockedModes;
    final earned = await progress.recordListening(
      _d.id,
      correct: _correct,
      total: _d.total,
    );
    final unlocked = GameMode.values
        .where((m) => progress.unlockedModes.contains(m) && !before.contains(m))
        .toList();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => ResultScreen(
          title: _d.title,
          colors: ListenScreen.colors,
          correct: _correct,
          total: _d.total,
          earnedXp: earned,
          newlyUnlocked: unlocked,
          onPlayAgain: () => Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(
              builder: (_) => ListenDialogueScreen(dialogue: _d),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_d.title)),
      body: SafeArea(
        child: switch (_stage) {
          _Stage.listen => _listen(context),
          _Stage.questions => _question(context),
          _Stage.typing => _typing(context),
        },
      ),
    );
  }

  Widget _listen(BuildContext context) {
    final color = ListenScreen.colors.first;
    final speakers = _d.speakers;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        Text('${_d.levelLabel} · ${_d.situation}',
            style: TextStyle(color: AppTheme.muted(context))),
        const SizedBox(height: 16),
        const Text(
          'Listen to the conversation. Try it without reading first, then '
          'show the words if you need them.',
          style: TextStyle(fontSize: 15.5),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                key: const Key('listen-play'),
                onPressed: () => _playAll(),
                icon: const Icon(Icons.play_arrow_rounded),
                label: const Text('Play'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                key: const Key('listen-slow'),
                onPressed: () => _playAll(slow: true),
                icon: const Icon(Icons.slow_motion_video_rounded),
                label: const Text('Slowly'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          key: const Key('listen-fast'),
          onPressed: () => _playAll(fast: true),
          icon: const Icon(Icons.speed_rounded),
          label: const Text('Natural speed, like real people talk'),
        ),
        const SizedBox(height: 8),
        TextButton.icon(
          key: const Key('listen-show'),
          onPressed: () => setState(() => _showWords = !_showWords),
          icon: Icon(_showWords
              ? Icons.visibility_off_rounded
              : Icons.visibility_rounded),
          label: Text(_showWords ? 'Hide the words' : 'Show the words'),
        ),
        if (_showWords) ...[
          const SizedBox(height: 4),
          for (final line in _d.lines)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text.rich(
                      TextSpan(children: [
                        TextSpan(
                          text: '${line.speaker}: ',
                          style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: speakers.indexOf(line.speaker) == 0
                                  ? color
                                  : ListenScreen.colors.last),
                        ),
                        TextSpan(text: line.text),
                      ]),
                      style: const TextStyle(fontSize: 15.5),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Listen to "${line.text}"',
                    visualDensity: VisualDensity.compact,
                    onPressed: () => _speaker.speak(line.text),
                    icon: const Icon(Icons.volume_up_rounded),
                    color: color,
                  ),
                ],
              ),
            ),
        ],
        const SizedBox(height: 16),
        FilledButton(
          key: const Key('listen-start'),
          onPressed: _startQuestions,
          child: Text('Answer questions (${_d.total})'),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          key: const Key('listen-roleplay'),
          onPressed: () {
            _speaker.stop();
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => RolePlayScreen(dialogue: _d),
              ),
            );
          },
          icon: const Icon(Icons.record_voice_over_rounded),
          label: const Text('Speak your part'),
        ),
      ],
    );
  }

  Widget _question(BuildContext context) {
    final q = _d.questions[_index];
    final answered = _chosen != null;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        Row(
          children: [
            Expanded(
              child: Text('Question ${_index + 1} of ${_d.questions.length}',
                  style: TextStyle(color: AppTheme.muted(context))),
            ),
            TextButton.icon(
              key: const Key('listen-replay'),
              onPressed: () => _playAll(),
              icon: const Icon(Icons.replay_rounded),
              label: const Text('Hear it again'),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(q.prompt,
            key: const Key('listen-question'),
            style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w700)),
        const SizedBox(height: 18),
        for (final option in q.options)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _Option(
              label: option,
              state: !answered
                  ? _OptionState.idle
                  : option == q.answer
                      ? _OptionState.right
                      : option == _chosen
                          ? _OptionState.wrong
                          : _OptionState.idle,
              onTap: () => _choose(option),
            ),
          ),
        if (answered) ...[
          const SizedBox(height: 6),
          Text(
            _chosen == q.answer
                ? 'Correct!'
                : 'Not quite. The answer is "${q.answer}".',
            key: const Key('listen-feedback'),
            style: const TextStyle(fontSize: 15),
          ),
          const SizedBox(height: 16),
          FilledButton(
            key: const Key('listen-next'),
            onPressed: _nextQuestion,
            child: Text(_index < _d.questions.length - 1
                ? 'Next'
                : 'Type what you hear'),
          ),
        ],
      ],
    );
  }

  Widget _typing(BuildContext context) {
    final line = _typingLine;
    final color = ListenScreen.colors.first;
    final passed = _score >= ListenCheck.passScore;
    final matched =
        _checked ? ListenCheck.matched(line.text, _typed.text) : const <bool>[];
    final targetWords = line.text.split(RegExp(r'\s+'));
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        Text('Type what you hear · ${_index + 1} of ${_d.dictation.length}',
            style: TextStyle(color: AppTheme.muted(context))),
        const SizedBox(height: 10),
        Text('${line.speaker} says:',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                key: const Key('listen-type-play'),
                onPressed: () => _speaker.speak(line.text),
                icon: const Icon(Icons.volume_up_rounded),
                label: const Text('Play'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _speaker.speak(line.text, slow: true),
                icon: const Icon(Icons.slow_motion_video_rounded),
                label: const Text('Slowly'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        TextField(
          key: const Key('listen-input'),
          controller: _typed,
          enabled: !_checked,
          minLines: 2,
          maxLines: 4,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            hintText: 'Type the sentence here',
            border: OutlineInputBorder(),
          ),
          onSubmitted: (_) => _check(),
        ),
        const SizedBox(height: 14),
        if (!_checked)
          FilledButton(
            key: const Key('listen-check'),
            onPressed: _check,
            child: const Text('Check'),
          )
        else ...[
          Text(
            passed
                ? 'Well done! $_score% right.'
                : 'Good try: $_score% right. Here is the sentence:',
            key: const Key('listen-type-feedback'),
            style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: passed ? AppTheme.correct : AppTheme.wrong),
          ),
          const SizedBox(height: 8),
          _MarkedSentence(words: targetWords, matched: matched, color: color),
          const SizedBox(height: 16),
          FilledButton(
            key: const Key('listen-type-next'),
            onPressed: _nextTyping,
            child: Text(
                _index < _d.dictation.length - 1 ? 'Next' : 'See my score'),
          ),
        ],
      ],
    );
  }
}

/// The right sentence, with words the learner missed shown in red.
class _MarkedSentence extends StatelessWidget {
  const _MarkedSentence({
    required this.words,
    required this.matched,
    required this.color,
  });

  final List<String> words;
  final List<bool> matched;
  final Color color;

  @override
  Widget build(BuildContext context) {
    // matched follows the checker's word list, where one written word can
    // become none ("-") or two ("Wi-Fi"); line them up word by word.
    final spans = <TextSpan>[];
    var m = 0;
    for (final w in words) {
      final parts = SpeechCheck.words(w).length;
      var ok = true;
      for (var k = 0; k < parts; k++) {
        if (m + k >= matched.length || !matched[m + k]) ok = false;
      }
      m += parts;
      spans.add(TextSpan(
        text: '$w ',
        style: TextStyle(
          color: ok ? null : AppTheme.wrong,
          fontWeight: ok ? FontWeight.w500 : FontWeight.w800,
          decoration: ok ? null : TextDecoration.underline,
        ),
      ));
    }
    return Text.rich(
      TextSpan(children: spans),
      key: const Key('listen-answer'),
      style: const TextStyle(fontSize: 17),
    );
  }
}

enum _OptionState { idle, right, wrong }

class _Option extends StatelessWidget {
  const _Option({
    required this.label,
    required this.state,
    required this.onTap,
  });

  final String label;
  final _OptionState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = switch (state) {
      _OptionState.right => AppTheme.correct,
      _OptionState.wrong => AppTheme.wrong,
      _OptionState.idle => AppTheme.divider(context),
    };
    return Material(
      color: state == _OptionState.idle
          ? AppTheme.card(context)
          : color.withOpacity(0.14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: color, width: 1.5),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Text(label,
              style:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        ),
      ),
    );
  }
}
