import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../data/tamil.dart';
import '../data/word_bank.dart';
import '../models/word_entry.dart';
import '../state/progress_controller.dart';
import '../theme/app_theme.dart';

/// One question in a speed round: a word and four meanings to pick from.
class SpeedQuestion {
  const SpeedQuestion(this.entry, this.options);

  final WordEntry entry;
  final List<String> options;

  String get answer => entry.meaning;
}

/// Answer as many word meanings as you can in 60 seconds, and try to beat
/// your best score.
class SpeedRoundScreen extends StatefulWidget {
  const SpeedRoundScreen({
    super.key,
    this.length = const Duration(seconds: 60),
    this.random,
  });

  /// How long a round lasts.
  final Duration length;

  final Random? random;

  static const List<Color> colors = [Color(0xFFEF4444), Color(0xFFF59E0B)];

  /// The next question, with three wrong meanings from words of the same
  /// topic where there are enough.
  static SpeedQuestion question(Random r) {
    final words = WordBank.words.where((w) => w.difficulty <= 2).toList();
    final entry = words[r.nextInt(words.length)];
    final sameTopic = words
        .where((w) => w.topic == entry.topic && w.meaning != entry.meaning)
        .toList();
    final pool = sameTopic.length >= 3
        ? sameTopic
        : words.where((w) => w.meaning != entry.meaning).toList();
    final wrong = <String>{};
    while (wrong.length < 3) {
      wrong.add(pool[r.nextInt(pool.length)].meaning);
    }
    final options = [entry.meaning, ...wrong]..shuffle(r);
    return SpeedQuestion(entry, options);
  }

  /// The meaning of [word], for checking an answer.
  static String answerFor(String word) =>
      WordBank.words.firstWhere((w) => w.word == word).meaning;

  @override
  State<SpeedRoundScreen> createState() => _SpeedRoundScreenState();
}

class _SpeedRoundScreenState extends State<SpeedRoundScreen> {
  late final Random _random = widget.random ?? Random();
  late SpeedQuestion _q = SpeedRoundScreen.question(_random);
  Timer? _timer;
  late int _left = widget.length.inSeconds;
  int _correct = 0;
  int _answered = 0;
  bool _started = false;
  bool _finished = false;
  String? _flash; // the option just tapped, shown red or green for a moment
  int _earned = 0;
  int _bestBefore = 0;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _start() {
    _bestBefore = context.read<ProgressController>().speedBest;
    setState(() {
      _started = true;
      _left = widget.length.inSeconds;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() => _left--);
      if (_left <= 0) _finish();
    });
  }

  Future<void> _finish() async {
    _timer?.cancel();
    if (_finished) return;
    setState(() => _finished = true);
    final earned = await context
        .read<ProgressController>()
        .recordSpeedRound(correct: _correct, answered: max(_answered, 1));
    if (mounted) setState(() => _earned = earned);
  }

  void _pick(String option) {
    if (_finished || _flash != null) return;
    final right = option == _q.answer;
    HapticFeedback.selectionClick();
    setState(() {
      _answered++;
      if (right) _correct++;
      _flash = option;
    });
    Future<void>.delayed(const Duration(milliseconds: 250), () {
      if (!mounted || _finished) return;
      setState(() {
        _flash = null;
        _q = SpeedRoundScreen.question(_random);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Speed round')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: !_started
              ? _intro(context)
              : _finished
                  ? _result(context)
                  : _playing(context),
        ),
      ),
    );
  }

  Widget _intro(BuildContext context) {
    final best = context.watch<ProgressController>().speedBest;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 24),
        Icon(Icons.timer_rounded, size: 64, color: SpeedRoundScreen.colors[0]),
        const SizedBox(height: 16),
        Text('${widget.length.inSeconds} seconds',
            textAlign: TextAlign.center,
            style: Theme.of(context)
                .textTheme
                .headlineSmall
                ?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        const Text(
          'Pick the meaning of each word as fast as you can. Every right '
          'answer counts.',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(best == 0 ? 'No best score yet' : 'Your best: $best',
            key: const Key('speed-best'),
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w700)),
        const Spacer(),
        FilledButton(
          key: const Key('speed-start'),
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(56),
            backgroundColor: SpeedRoundScreen.colors[0],
          ),
          onPressed: _start,
          child: const Text('Start'),
        ),
      ],
    );
  }

  Widget _playing(BuildContext context) {
    final tamil = Tamil.word(_q.entry.word);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(Icons.timer_rounded, color: SpeedRoundScreen.colors[0]),
            const SizedBox(width: 6),
            Text('$_left s',
                key: const Key('speed-time'),
                style:
                    const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
            const Spacer(),
            Text('$_correct right',
                key: const Key('speed-score'),
                style:
                    const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: _left / widget.length.inSeconds,
          color: SpeedRoundScreen.colors[0],
          minHeight: 6,
          borderRadius: BorderRadius.circular(3),
        ),
        const SizedBox(height: 28),
        Text(_q.entry.word,
            key: const Key('speed-word'),
            textAlign: TextAlign.center,
            style: Theme.of(context)
                .textTheme
                .headlineMedium
                ?.copyWith(fontWeight: FontWeight.w800)),
        if (_flash != null && tamil != null) ...[
          const SizedBox(height: 6),
          Text(tamil,
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.muted(context))),
        ],
        const SizedBox(height: 24),
        Expanded(
          child: ListView(
            children: [
              for (final o in _q.options)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: OutlinedButton(
                    key: Key('speed-option-${_q.options.indexOf(o)}'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(54),
                      backgroundColor: _flash == null
                          ? null
                          : o == _q.answer
                              ? AppTheme.correct.withOpacity(0.18)
                              : o == _flash
                                  ? AppTheme.wrong.withOpacity(0.18)
                                  : null,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppTheme.radius)),
                    ),
                    onPressed: () => _pick(o),
                    child: Text(o, textAlign: TextAlign.center),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _result(BuildContext context) {
    final newBest = _correct > _bestBefore;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 24),
        Icon(newBest ? Icons.emoji_events_rounded : Icons.timer_off_rounded,
            size: 64, color: AppTheme.streakColor),
        const SizedBox(height: 16),
        Text('$_correct right',
            key: const Key('speed-result'),
            textAlign: TextAlign.center,
            style: Theme.of(context)
                .textTheme
                .headlineMedium
                ?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        Text(
          newBest
              ? 'New best score!'
              : 'Your best is $_bestBefore. Try again to beat it.',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 6),
        Text('$_answered answered · +$_earned XP',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppTheme.muted(context))),
        const Spacer(),
        FilledButton(
          key: const Key('speed-again'),
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(56),
            backgroundColor: SpeedRoundScreen.colors[0],
          ),
          onPressed: () {
            setState(() {
              _finished = false;
              _correct = 0;
              _answered = 0;
              _earned = 0;
              _q = SpeedRoundScreen.question(_random);
            });
            _start();
          },
          child: const Text('Play again'),
        ),
        const SizedBox(height: 10),
        OutlinedButton(
          style:
              OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Done'),
        ),
      ],
    );
  }
}
