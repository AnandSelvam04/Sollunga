import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/quick_replies.dart';
import '../data/reply_check.dart';
import '../models/game_mode.dart';
import '../models/quick_prompt.dart';
import '../services/listener.dart';
import '../services/speaker.dart';
import '../state/progress_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/mic_button.dart';
import '../widgets/slip_notes.dart';
import 'result_screen.dart';

/// Builds the prompts for one quick-reply round.
typedef QuickPromptsBuilder = List<QuickPrompt> Function();

enum _Phase { ready, playing, listening, done }

/// Quick replies: the app says something everyday, like "Are you free
/// tonight?", and the learner answers out loud before the timer runs out.
/// Answering fast trains thinking in English instead of translating.
class QuickReplyScreen extends StatefulWidget {
  const QuickReplyScreen({super.key, this.buildPrompts = randomRound});

  static const List<Color> colors = [Color(0xFFF59E0B), Color(0xFFEF4444)];

  /// Prompts in one round.
  static const int roundSize = 6;

  static List<QuickPrompt> randomRound() =>
      ([...QuickReplies.all]..shuffle(Random())).take(roundSize).toList();

  final QuickPromptsBuilder buildPrompts;

  @override
  State<QuickReplyScreen> createState() => _QuickReplyScreenState();
}

class _QuickReplyScreenState extends State<QuickReplyScreen> {
  late final SpeechListener _listener;
  late final Speaker _speaker;
  late final List<QuickPrompt> _prompts;

  bool? _available;
  int _index = 0;
  _Phase _phase = _Phase.ready;
  String _heard = '';
  bool _passed = false;
  bool _tooSlow = false;
  int _passes = 0;

  /// Goes up whenever the learner moves on, so late callbacks are ignored.
  int _turn = 0;

  /// Time since the microphone opened, counted by [_ticker] so tests with
  /// fake time behave like the phone.
  int _elapsedMs = 0;
  static const int _tickMs = 200;
  Timer? _ticker;

  /// Seconds the learner took to start answering, once they did.
  double? _startedAfter;

  QuickPrompt get _prompt => _prompts[_index];

  @override
  void initState() {
    super.initState();
    _listener = context.read<SpeechListener>();
    _speaker = context.read<Speaker>();
    _prompts = widget.buildPrompts();
    _listener.init().then((ok) {
      if (mounted) setState(() => _available = ok);
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _listener.stop();
    _speaker.stop();
    super.dispose();
  }

  /// Says the prompt, then opens the microphone and starts the timer.
  Future<void> _play() async {
    final turn = ++_turn;
    setState(() {
      _phase = _Phase.playing;
      _heard = '';
      _passed = false;
      _tooSlow = false;
      _startedAfter = null;
    });
    // Wait for the voice to finish so the microphone doesn't hear it.
    await _speaker.speakConversation([_prompt.say]);
    if (!mounted || turn != _turn) return;
    await _listen(turn);
  }

  Future<void> _listen(int turn) async {
    setState(() => _phase = _Phase.listening);
    _elapsedMs = 0;
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(milliseconds: _tickMs), (_) {
      if (!mounted || turn != _turn) return;
      _elapsedMs += _tickMs;
      if (_elapsedMs >= ReplyCheck.replySeconds * 1000) {
        _timeUp(turn);
      } else {
        setState(() {}); // update the countdown
      }
    });
    await _listener.start(onHeard: (words, isFinal) {
      if (!mounted || turn != _turn || _phase != _Phase.listening) return;
      setState(() {
        _heard = words;
        if (_startedAfter == null && words.trim().isNotEmpty) {
          _startedAfter = _elapsedMs / 1000;
          _ticker?.cancel();
        }
        if (isFinal) _finish();
      });
    });
  }

  Future<void> _timeUp(int turn) async {
    _ticker?.cancel();
    if (_startedAfter != null) return;
    setState(() => _tooSlow = true);
    await _listener.stop();
    if (!mounted || turn != _turn || _phase != _Phase.listening) return;
    setState(_finish);
  }

  /// Judges the answer. Call inside setState.
  void _finish() {
    _ticker?.cancel();
    _phase = _Phase.done;
    if (_startedAfter == null && _heard.trim().isNotEmpty) {
      _startedAfter = _elapsedMs / 1000;
    }
    final inTime = !_tooSlow &&
        _startedAfter != null &&
        _startedAfter! <= ReplyCheck.replySeconds;
    _passed = inTime && ReplyCheck.isFullReply(_heard);
  }

  Future<void> _stopListening() async {
    await _listener.stop();
  }

  void _tryAgain() {
    _turn++;
    _ticker?.cancel();
    setState(() {
      _phase = _Phase.ready;
      _heard = '';
      _passed = false;
      _tooSlow = false;
      _startedAfter = null;
    });
  }

  Future<void> _next() async {
    _turn++;
    _ticker?.cancel();
    await _listener.stop();
    await _speaker.stop();
    if (_passed) _passes++;
    if (_index < _prompts.length - 1) {
      setState(() {
        _index++;
        _phase = _Phase.ready;
        _heard = '';
        _passed = false;
        _tooSlow = false;
        _startedAfter = null;
      });
      return;
    }
    if (!mounted) return;
    final progress = context.read<ProgressController>();
    final before = progress.unlockedModes;
    final earned =
        await progress.recordRound(correct: _passes, total: _prompts.length);
    final unlocked = GameMode.values
        .where((m) => progress.unlockedModes.contains(m) && !before.contains(m))
        .toList();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => ResultScreen(
          title: 'Quick replies',
          colors: QuickReplyScreen.colors,
          correct: _passes,
          total: _prompts.length,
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
        builder: (_) => QuickReplyScreen(buildPrompts: widget.buildPrompts),
      ),
    );
  }

  String _feedbackText() {
    if (_heard.trim().isEmpty) {
      return _tooSlow
          ? "Time's up. Try to start talking within "
              '${ReplyCheck.replySeconds} seconds, even with a simple answer.'
          : "I didn't hear anything. Try again a little closer to the phone.";
    }
    if (_tooSlow ||
        _startedAfter == null ||
        _startedAfter! > ReplyCheck.replySeconds) {
      return 'Good answer, but try to start within '
          '${ReplyCheck.replySeconds} seconds.';
    }
    if (!ReplyCheck.isFullReply(_heard)) {
      return 'Quick! Now try a full answer of at least '
          '${ReplyCheck.minReplyWords} words, not just one or two.';
    }
    return 'Well done! You started answering in '
        '${_startedAfter!.toStringAsFixed(1)} seconds.';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Quick replies')),
      body: SafeArea(child: _body(context)),
    );
  }

  Widget _body(BuildContext context) {
    if (_available == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_available == false) return const NoMicMessage();
    final muted = AppTheme.muted(context);
    final remaining = max(0, ReplyCheck.replySeconds - _elapsedMs / 1000);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: _index / _prompts.length,
            minHeight: 8,
            semanticsLabel: 'Progress',
          ),
        ),
        const SizedBox(height: 6),
        Text('${_index + 1} of ${_prompts.length}',
            style: TextStyle(color: muted, fontSize: 12.5)),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(18, 14, 8, 16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: QuickReplyScreen.colors
                  .map((c) => c.withOpacity(0.14))
                  .toList(),
            ),
            borderRadius: BorderRadius.circular(AppTheme.radius),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_prompt.where.toUpperCase(),
                  style: TextStyle(
                      color: muted,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                      fontSize: 12)),
              const SizedBox(height: 6),
              if (_phase == _Phase.ready)
                Text('Tap Play and answer as soon as you hear it.',
                    style: TextStyle(color: muted, fontSize: 16))
              else
                Row(
                  children: [
                    Expanded(
                      child: Text('"${_prompt.say}"',
                          key: const Key('quick-say'),
                          style: const TextStyle(
                              fontSize: 22, fontWeight: FontWeight.w800)),
                    ),
                    if (_phase == _Phase.done)
                      IconButton(
                        key: const Key('quick-hear-again'),
                        tooltip: 'Hear it again',
                        onPressed: () => _speaker.speak(_prompt.say),
                        icon: const Icon(Icons.volume_up_rounded),
                      ),
                  ],
                ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        if (_phase == _Phase.ready)
          Center(
            child: FilledButton.icon(
              key: const Key('quick-play'),
              style: FilledButton.styleFrom(
                backgroundColor: QuickReplyScreen.colors.first,
                padding:
                    const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
              ),
              onPressed: _play,
              icon: const Icon(Icons.play_arrow_rounded),
              label: const Text('Play', style: TextStyle(fontSize: 18)),
            ),
          ),
        if (_phase == _Phase.playing)
          Center(
            child:
                Text('Listen…', style: TextStyle(color: muted, fontSize: 16)),
          ),
        if (_phase == _Phase.listening) ...[
          Center(
            child: MicButton(
              key: const Key('quick-mic'),
              listening: true,
              onPressed: _stopListening,
              color: QuickReplyScreen.colors.first,
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(
              _startedAfter == null
                  ? 'Answer now! ${remaining.ceil()} seconds'
                  : 'Keep going… tap when you finish',
              key: const Key('quick-countdown'),
              style: TextStyle(
                  color: _startedAfter == null && remaining < 3
                      ? AppTheme.wrong
                      : muted,
                  fontWeight: FontWeight.w600),
            ),
          ),
        ],
        if (_heard.isNotEmpty) ...[
          const SizedBox(height: 14),
          Text('You said: "$_heard"'),
        ],
        if (_phase == _Phase.done) ...[
          const SizedBox(height: 14),
          FeedbackBox(
            passed: _passed,
            text: _feedbackText(),
            textKey: const Key('quick-feedback'),
          ),
          SlipNotes([_heard]),
          const SizedBox(height: 18),
          Text('GOOD WAYS TO ANSWER',
              style: TextStyle(
                  color: muted,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                  fontSize: 12)),
          const SizedBox(height: 6),
          for (var i = 0; i < _prompt.answers.length; i++)
            Row(
              children: [
                Expanded(
                  child: Text(_prompt.answers[i],
                      key: Key('quick-answer-$i'),
                      style: const TextStyle(fontSize: 16)),
                ),
                IconButton(
                  tooltip: 'Listen',
                  onPressed: () => _speaker.speak(_prompt.answers[i]),
                  icon: const Icon(Icons.volume_up_rounded),
                ),
              ],
            ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  key: const Key('quick-retry'),
                  onPressed: _tryAgain,
                  child: const Text('Try again'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  key: const Key('quick-next'),
                  onPressed: _next,
                  child: const Text('Next'),
                ),
              ),
            ],
          ),
        ] else if (_phase == _Phase.ready) ...[
          const SizedBox(height: 8),
          Center(
            child: TextButton(
              onPressed: _next,
              child: const Text('Skip this one'),
            ),
          ),
        ],
      ],
    );
  }
}
