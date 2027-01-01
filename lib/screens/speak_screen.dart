import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/speech_check.dart';
import '../data/tamil.dart';
import '../models/game_mode.dart';
import '../models/word_entry.dart';
import '../services/listener.dart';
import '../services/speaker.dart';
import '../state/progress_controller.dart';
import '../state/srs_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/slip_notes.dart';
import '../widgets/tamil_hint.dart';
import 'result_screen.dart';

/// Builds the words for one speaking round.
typedef WordsBuilder = List<WordEntry> Function();

/// Speaking practice. For each word the learner first reads its example
/// sentence aloud and gets a score, then says a sentence of their own that
/// uses the word, so new words turn into words they actually speak.
class SpeakScreen extends StatefulWidget {
  const SpeakScreen({
    super.key,
    required this.buildWords,
    this.title = 'Speak It',
  });

  /// Number of words in one round; each word has two speaking steps.
  static const int wordsPerRound = 5;

  static const List<Color> colors = [Color(0xFFF97316), Color(0xFFEF5DA8)];

  final WordsBuilder buildWords;
  final String title;

  @override
  State<SpeakScreen> createState() => _SpeakScreenState();
}

enum _Step { readAloud, ownSentence }

class _SpeakScreenState extends State<SpeakScreen> {
  late final SpeechListener _listener;
  late final Speaker _speaker;
  late final List<WordEntry> _words;

  bool? _available; // null while checking
  int _index = 0;
  _Step _step = _Step.readAloud;
  bool _listening = false;
  String _heard = '';
  bool _checked = false;
  bool _passed = false;
  int _score = 0;
  int _passes = 0;
  bool _showIdea = false;

  WordEntry get _entry => _words[_index];
  int get _totalSteps => _words.length * 2;
  int get _stepNumber => _index * 2 + (_step == _Step.readAloud ? 1 : 2);

  @override
  void initState() {
    super.initState();
    _listener = context.read<SpeechListener>();
    _speaker = context.read<Speaker>();
    _words = widget.buildWords();
    _listener.init().then((ok) {
      if (mounted) setState(() => _available = ok);
    });
  }

  @override
  void dispose() {
    _listener.stop();
    _speaker.stop();
    super.dispose();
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
          _check();
        }
      });
    });
  }

  void _check() {
    _checked = true;
    if (_step == _Step.readAloud) {
      _score = SpeechCheck.sentenceScore(_entry.completedExample, _heard);
      _passed = _score >= SpeechCheck.passScore;
    } else {
      _passed = SpeechCheck.usesItem(
        _entry.word,
        _heard,
        minExtraWords: _entry.kind == WordKind.word ? 2 : 1,
      );
      _score = _passed ? 100 : 0;
    }
  }

  void _tryAgain() {
    setState(() {
      _heard = '';
      _checked = false;
      _passed = false;
    });
  }

  Future<void> _next() async {
    await _listener.stop();
    if (_passed) _passes++;
    if (_step == _Step.ownSentence) {
      if (!mounted) return;
      await context
          .read<SrsController>()
          .recordResult(_entry, correct: _passed);
    }
    final lastStep = _step == _Step.ownSentence && _index == _words.length - 1;
    if (!lastStep) {
      setState(() {
        if (_step == _Step.readAloud) {
          _step = _Step.ownSentence;
        } else {
          _step = _Step.readAloud;
          _index++;
        }
        _heard = '';
        _checked = false;
        _passed = false;
        _showIdea = false;
      });
      return;
    }
    if (!mounted) return;
    final progress = context.read<ProgressController>();
    final before = progress.unlockedModes;
    final earned =
        await progress.recordRound(correct: _passes, total: _totalSteps);
    final unlocked = GameMode.values
        .where((m) => progress.unlockedModes.contains(m) && !before.contains(m))
        .toList();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => ResultScreen(
          title: widget.title,
          colors: SpeakScreen.colors,
          correct: _passes,
          total: _totalSteps,
          earnedXp: earned,
          newlyUnlocked: unlocked,
          onPlayAgain: _restart,
        ),
      ),
    );
  }

  void _restart() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) =>
            SpeakScreen(buildWords: widget.buildWords, title: widget.title),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: SafeArea(child: _body(context)),
    );
  }

  Widget _body(BuildContext context) {
    if (_available == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_words.isEmpty) {
      return const _Message(
        icon: Icons.inbox_rounded,
        text: 'There are no words to practise here yet. Try another topic.',
      );
    }
    if (_available == false) {
      return const _Message(
        icon: Icons.mic_off_rounded,
        text: 'Speaking practice needs the microphone and speech recognition. '
            'Allow microphone access for Sollunga in your phone settings. '
            'On Android, the Google app also needs to be installed.',
      );
    }
    final muted = AppTheme.muted(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: (_stepNumber - 1) / _totalSteps,
            minHeight: 8,
            semanticsLabel: 'Progress',
          ),
        ),
        const SizedBox(height: 6),
        Text('Step $_stepNumber of $_totalSteps',
            style: TextStyle(color: muted, fontSize: 12.5)),
        const SizedBox(height: 16),
        _WordCard(
          entry: _entry,
          onListen: (text, {bool slow = false}) =>
              _speaker.speak(text, slow: slow),
        ),
        const SizedBox(height: 20),
        if (_step == _Step.readAloud) ...[
          Text('READ THIS SENTENCE ALOUD',
              style: TextStyle(
                  color: muted,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                  fontSize: 12)),
          const SizedBox(height: 8),
          _TargetSentence(
            sentence: _entry.completedExample,
            matched: _checked
                ? SpeechCheck.matchedWords(_entry.completedExample, _heard)
                : null,
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () =>
                  _speaker.speak(_entry.completedExample, slow: true),
              icon: const Icon(Icons.hearing_rounded),
              label: const Text('Hear it first'),
            ),
          ),
        ] else ...[
          Text('NOW SAY YOUR OWN SENTENCE',
              style: TextStyle(
                  color: muted,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                  fontSize: 12)),
          const SizedBox(height: 8),
          Text(
            'Make up a sentence about your own life that uses '
            '"${_entry.word}".',
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => setState(() => _showIdea = !_showIdea),
              icon: const Icon(Icons.lightbulb_outline_rounded),
              label: Text(_showIdea ? 'Hide the idea' : 'Need an idea?'),
            ),
          ),
          if (_showIdea)
            Text('For example: ${_entry.completedExample}',
                style: TextStyle(color: muted, fontStyle: FontStyle.italic)),
        ],
        const SizedBox(height: 20),
        Center(
          child: _MicButton(
            listening: _listening,
            onPressed: _checked ? null : _toggleMic,
          ),
        ),
        const SizedBox(height: 10),
        Center(
          child: Text(
            _listening
                ? 'Listening… tap again when you finish'
                : _checked
                    ? ''
                    : 'Tap the microphone and speak',
            style: TextStyle(color: muted),
          ),
        ),
        if (_heard.isNotEmpty) ...[
          const SizedBox(height: 14),
          Text('You said: "$_heard"', key: const Key('speak-heard')),
        ],
        if (_checked) ...[
          const SizedBox(height: 14),
          _Feedback(
            passed: _passed,
            text: _feedbackText(),
          ),
          if (_step != _Step.readAloud) SlipNotes([_heard]),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _tryAgain,
                  child: const Text('Try again'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  key: const Key('speak-next'),
                  onPressed: _next,
                  child: const Text('Next'),
                ),
              ),
            ],
          ),
        ] else if (!_listening) ...[
          const SizedBox(height: 8),
          Center(
            child: TextButton(
              onPressed: _next,
              child: const Text('Skip this step'),
            ),
          ),
        ],
      ],
    );
  }

  String _feedbackText() {
    if (_heard.trim().isEmpty) {
      return "I didn't hear anything. Try again a little closer to the phone.";
    }
    if (_step == _Step.readAloud) {
      return _passed
          ? 'Great reading! Score $_score out of 100.'
          : 'Score $_score out of 100. The red words were missed. '
              'Listen once and try again.';
    }
    return _passed
        ? 'Well done! You used "${_entry.word}" in your own sentence.'
        : 'Try a full sentence that includes "${_entry.word}".';
  }
}

class _WordCard extends StatelessWidget {
  const _WordCard({required this.entry, required this.onListen});

  final WordEntry entry;
  final void Function(String text, {bool slow}) onListen;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 14, 8, 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: SpeakScreen.colors.map((c) => c.withOpacity(0.14)).toList(),
        ),
        borderRadius: BorderRadius.circular(AppTheme.radius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(entry.word,
                    key: const Key('speak-word'),
                    style: const TextStyle(
                        fontSize: 26, fontWeight: FontWeight.w800)),
              ),
              IconButton(
                tooltip: 'Listen to "${entry.word}"',
                onPressed: () => onListen(entry.word),
                icon: const Icon(Icons.volume_up_rounded),
              ),
            ],
          ),
          Text('${entry.kind.label} · ${entry.levelLabel}',
              style: TextStyle(color: AppTheme.muted(context), fontSize: 12.5)),
          const SizedBox(height: 6),
          Text(entry.meaning, style: const TextStyle(fontSize: 15)),
          TamilHint(Tamil.word(entry.word)),
        ],
      ),
    );
  }
}

class _TargetSentence extends StatelessWidget {
  const _TargetSentence({required this.sentence, this.matched});

  final String sentence;

  /// Which spoken words were heard, once the attempt has been checked.
  final List<bool>? matched;

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(fontSize: 19, fontWeight: FontWeight.w600);
    final m = matched;
    if (m == null) {
      return Text(sentence, key: const Key('speak-target'), style: style);
    }
    // Colour each word by whether it was heard. Punctuation-only tokens are
    // left as they are.
    final spans = <TextSpan>[];
    var w = 0;
    for (final token in sentence.split(' ')) {
      final isWord = SpeechCheck.words(token).isNotEmpty;
      Color? color;
      if (isWord && w < m.length) {
        color = m[w] ? AppTheme.correct : AppTheme.wrong;
        w += SpeechCheck.words(token).length;
      }
      spans.add(TextSpan(text: '$token ', style: TextStyle(color: color)));
    }
    return Text.rich(TextSpan(style: style, children: spans));
  }
}

class _MicButton extends StatelessWidget {
  const _MicButton({required this.listening, required this.onPressed});

  final bool listening;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: listening ? 'Stop listening' : 'Start speaking',
      excludeSemantics: true,
      child: Material(
        key: const Key('speak-mic'),
        shape: const CircleBorder(),
        color: onPressed == null
            ? AppTheme.divider(context)
            : listening
                ? AppTheme.wrong
                : SpeakScreen.colors.first,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: SizedBox(
            width: 84,
            height: 84,
            child: Icon(
              listening ? Icons.stop_rounded : Icons.mic_rounded,
              color: Colors.white,
              size: 40,
            ),
          ),
        ),
      ),
    );
  }
}

class _Feedback extends StatelessWidget {
  const _Feedback({required this.passed, required this.text});

  final bool passed;
  final String text;

  @override
  Widget build(BuildContext context) {
    final color = passed ? AppTheme.correct : AppTheme.wrong;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(passed ? Icons.check_circle_rounded : Icons.info_rounded,
              color: color),
          const SizedBox(width: 10),
          Expanded(child: Text(text, key: const Key('speak-feedback'))),
        ],
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: AppTheme.muted(context)),
            const SizedBox(height: 16),
            Text(text, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
