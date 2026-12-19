import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/speech_check.dart';
import '../models/dialogue.dart';
import '../models/game_mode.dart';
import '../services/listener.dart';
import '../services/speaker.dart';
import '../state/progress_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/mic_button.dart';
import 'listen_screen.dart';
import 'result_screen.dart';

/// Speak your part: the learner picks one person in a conversation. The
/// phone says the other person's lines, and the learner says their own
/// lines out loud and gets a score for each one.
class RolePlayScreen extends StatefulWidget {
  const RolePlayScreen({super.key, required this.dialogue, this.role});

  final Dialogue dialogue;

  /// The person the learner plays. When null, the learner picks first.
  final String? role;

  @override
  State<RolePlayScreen> createState() => _RolePlayScreenState();
}

class _RolePlayScreenState extends State<RolePlayScreen> {
  late final SpeechListener _listener;
  late final Speaker _speaker;

  bool? _available; // null while checking
  String? _role;
  int _index = 0;
  bool _hideWords = false;

  bool _listening = false;
  String _heard = '';
  bool _checked = false;
  int _score = 0;

  /// Best score for each of the learner's lines, by line index.
  final Map<int, int> _scores = {};

  Dialogue get _d => widget.dialogue;
  DialogueLine get _line => _d.lines[_index];
  bool get _mine => _line.speaker == _role;

  /// The indexes of the lines the learner says.
  List<int> get _myLines => [
        for (var i = 0; i < _d.lines.length; i++)
          if (_d.lines[i].speaker == _role) i,
      ];

  /// How many of the learner's lines passed.
  static int passedCount(Map<int, int> scores) =>
      scores.values.where((s) => s >= SpeechCheck.passScore).length;

  @override
  void initState() {
    super.initState();
    _listener = context.read<SpeechListener>();
    _speaker = context.read<Speaker>();
    _listener.init().then((ok) {
      if (mounted) setState(() => _available = ok);
    });
    if (widget.role != null) _start(widget.role!);
  }

  @override
  void dispose() {
    _listener.stop();
    _speaker.stop();
    super.dispose();
  }

  void _start(String role) {
    _role = role;
    _index = 0;
    _scores.clear();
    _resetLine();
    _sayIfTheirs();
  }

  void _resetLine() {
    _heard = '';
    _checked = false;
    _score = 0;
  }

  /// The phone says the other person's line out loud.
  void _sayIfTheirs() {
    if (!_mine) _speaker.speak(_line.text);
  }

  Future<void> _toggleMic() async {
    if (_listening) {
      await _listener.stop();
      return;
    }
    await _speaker.stop();
    setState(() {
      _listening = true;
      _heard = '';
      _checked = false;
    });
    await _listener.start(onHeard: (words, isFinal) {
      if (!mounted) return;
      setState(() {
        _heard = words;
        if (isFinal) {
          _listening = false;
          _checked = true;
          _score = SpeechCheck.sentenceScore(_line.text, _heard);
          final best = _scores[_index] ?? 0;
          _scores[_index] = _score > best ? _score : best;
        }
      });
    });
  }

  Future<void> _next() async {
    await _listener.stop();
    if (_mine && !_scores.containsKey(_index)) _scores[_index] = 0;
    if (_index < _d.lines.length - 1) {
      setState(() {
        _index++;
        _resetLine();
      });
      _sayIfTheirs();
      return;
    }
    await _finish();
  }

  Future<void> _finish() async {
    await _speaker.stop();
    if (!mounted) return;
    final total = _myLines.length;
    final correct = passedCount(_scores);
    final progress = context.read<ProgressController>();
    final before = progress.unlockedModes;
    final earned = await progress.recordRound(correct: correct, total: total);
    final unlocked = GameMode.values
        .where((m) => progress.unlockedModes.contains(m) && !before.contains(m))
        .toList();
    if (!mounted) return;
    final role = _role;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => ResultScreen(
          title: '${_d.title}: your part',
          colors: ListenScreen.colors,
          correct: correct,
          total: total,
          earnedXp: earned,
          newlyUnlocked: unlocked,
          onPlayAgain: () => Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(
              builder: (_) => RolePlayScreen(dialogue: _d, role: role),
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
      body: SafeArea(child: _body(context)),
    );
  }

  Widget _body(BuildContext context) {
    if (_available == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_available == false) {
      return const Padding(
        padding: EdgeInsets.all(28),
        child: Center(
          child: Text(
            'Speaking your part needs the microphone and speech recognition. '
            'Allow microphone access for Sollunga in your phone settings. '
            'On Android, the Google app also needs to be installed.',
            key: Key('roleplay-no-mic'),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16),
          ),
        ),
      );
    }
    if (_role == null) return _pickRole(context);
    return _lineView(context);
  }

  Widget _pickRole(BuildContext context) {
    final speakers = _d.speakers;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        Text(_d.situation, style: TextStyle(color: AppTheme.muted(context))),
        const SizedBox(height: 16),
        const Text(
          'Who do you want to be? The phone says the other lines, and you '
          'say yours out loud.',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 16),
        for (var i = 0; i < speakers.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: FilledButton.tonal(
              key: Key('roleplay-as-$i'),
              onPressed: () => setState(() => _start(speakers[i])),
              child: Text(
                  'Be ${speakers[i]} (${_d.lines.where((l) => l.speaker == speakers[i]).length} lines)'),
            ),
          ),
      ],
    );
  }

  Widget _lineView(BuildContext context) {
    final muted = AppTheme.muted(context);
    final color = ListenScreen.colors.first;
    final mine = _mine;
    final done = _scores.containsKey(_index);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: _index / _d.lines.length,
            minHeight: 8,
            semanticsLabel: 'Progress',
          ),
        ),
        const SizedBox(height: 6),
        Text('Line ${_index + 1} of ${_d.lines.length} · You are $_role',
            style: TextStyle(color: muted, fontSize: 12.5)),
        const SizedBox(height: 12),
        // The lines so far, so the learner can follow the conversation.
        for (var i = 0; i < _index; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text('${_d.lines[i].speaker}: ${_d.lines[i].text}',
                style: TextStyle(color: muted)),
          ),
        const SizedBox(height: 8),
        Text(
          mine
              ? 'YOUR LINE: SAY IT OUT LOUD'
              : '${_line.speaker.toUpperCase()} SAYS',
          style: TextStyle(
              color: muted,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
              fontSize: 12),
        ),
        const SizedBox(height: 8),
        if (mine && _hideWords && !_checked)
          Text('Say your line from memory.',
              key: const Key('roleplay-hidden'),
              style: TextStyle(
                  fontSize: 18, fontStyle: FontStyle.italic, color: muted))
        else if (mine && _checked)
          _Matched(
              sentence: _line.text,
              matched: SpeechCheck.matchedWords(_line.text, _heard))
        else
          Text(_line.text,
              key: const Key('roleplay-line'),
              style:
                  const TextStyle(fontSize: 19, fontWeight: FontWeight.w600)),
        if (!mine) ...[
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              key: const Key('roleplay-hear'),
              onPressed: () => _speaker.speak(_line.text),
              icon: const Icon(Icons.volume_up_rounded),
              label: const Text('Hear it again'),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton(
            key: const Key('roleplay-next'),
            onPressed: _next,
            child: Text(_index == _d.lines.length - 1 ? 'Finish' : 'Next'),
          ),
        ] else ...[
          Row(
            children: [
              TextButton.icon(
                onPressed: () => _speaker.speak(_line.text, slow: true),
                icon: const Icon(Icons.hearing_rounded),
                label: const Text('Hear it first'),
              ),
              const Spacer(),
              TextButton(
                key: const Key('roleplay-hide'),
                onPressed: () => setState(() => _hideWords = !_hideWords),
                child: Text(_hideWords ? 'Show my lines' : 'Hide my lines'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Center(
            child: MicButton(
              key: const Key('roleplay-mic'),
              listening: _listening,
              onPressed: _checked ? null : _toggleMic,
              color: color,
            ),
          ),
          const SizedBox(height: 10),
          Center(
            child: Text(
              _listening
                  ? 'Listening… tap again when you finish'
                  : _checked
                      ? ''
                      : 'Tap the microphone and say your line',
              style: TextStyle(color: muted),
            ),
          ),
          if (_heard.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text('You said: "$_heard"', key: const Key('roleplay-heard')),
          ],
          if (_checked) ...[
            const SizedBox(height: 12),
            FeedbackBox(
              passed: _score >= SpeechCheck.passScore,
              textKey: const Key('roleplay-score'),
              text: _score >= SpeechCheck.passScore
                  ? 'Well said! Score $_score.'
                  : 'Score $_score. The red words were missed. Try again?',
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    key: const Key('roleplay-again'),
                    onPressed: () => setState(_resetLine),
                    child: const Text('Try again'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    key: const Key('roleplay-next'),
                    onPressed: _next,
                    child:
                        Text(_index == _d.lines.length - 1 ? 'Finish' : 'Next'),
                  ),
                ),
              ],
            ),
          ] else if (!_listening && !done)
            Center(
              child: TextButton(
                key: const Key('roleplay-skip'),
                onPressed: _next,
                child: const Text('Skip this line'),
              ),
            ),
        ],
      ],
    );
  }
}

/// The learner's line with the words that were heard in green and the
/// ones that were missed in red.
class _Matched extends StatelessWidget {
  const _Matched({required this.sentence, required this.matched});

  final String sentence;
  final List<bool> matched;

  @override
  Widget build(BuildContext context) {
    final words = sentence.split(RegExp(r'\s+'));
    // matchedWords counts words without punctuation, so line them up.
    var m = 0;
    return Text.rich(
      key: const Key('roleplay-matched'),
      TextSpan(children: [
        for (final w in words)
          () {
            final count = SpeechCheck.words(w).length;
            var ok = true;
            for (var k = m; k < m + count && k < matched.length; k++) {
              ok = ok && matched[k];
            }
            m += count;
            return TextSpan(
              text: '$w ',
              style: TextStyle(
                  color: ok ? AppTheme.correct : AppTheme.wrong,
                  fontWeight: FontWeight.w600),
            );
          }(),
      ]),
      style: const TextStyle(fontSize: 19),
    );
  }
}
