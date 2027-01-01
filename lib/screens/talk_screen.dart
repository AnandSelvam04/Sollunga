import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/slip_check.dart';
import '../data/speaking_feedback.dart';
import '../data/speech_check.dart';
import '../data/talk_topics.dart';
import '../data/tamil.dart';
import '../models/talk_topic.dart';
import '../services/listener.dart';
import '../services/speaker.dart';
import '../state/progress_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/slip_notes.dart';
import '../widgets/tamil_hint.dart';
import '../widgets/tap_to_hear.dart';

/// Talk for a minute: topics to speak about without stopping, from
/// yourself and your town to your opinions.
class TalkScreen extends StatelessWidget {
  const TalkScreen({super.key});

  static const List<Color> colors = [Color(0xFFEF4444), Color(0xFFF59E0B)];

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<ProgressController>();
    final muted = AppTheme.muted(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Talk for a minute')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          Text(
              'Pick a topic, read the ideas, then talk for one minute without '
              'stopping. Every ten words you say earn a point.',
              style: TextStyle(color: muted)),
          const SizedBox(height: 14),
          for (final topic in TalkTopics.all)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Material(
                color: AppTheme.card(context),
                borderRadius: BorderRadius.circular(AppTheme.radius),
                child: ListTile(
                  key: Key('talk-item-${topic.id}'),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppTheme.radius)),
                  title: Text(topic.title,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text('${topic.levelLabel} · ${topic.prompt}'),
                  trailing: progress.grammarBest(topic.id) == 0
                      ? const Icon(Icons.chevron_right_rounded)
                      : Text(
                          '${progress.grammarBest(topic.id)}/'
                          '${TalkTopic.maxScore}',
                          style: TextStyle(
                              color: progress.grammarBest(topic.id) ==
                                      TalkTopic.maxScore
                                  ? AppTheme.correct
                                  : muted,
                              fontWeight: FontWeight.w700)),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                        builder: (_) => TalkTopicScreen(topic: topic)),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

enum _Stage { learn, talking, done }

/// One topic: ideas and phrases first, then a minute of talking, then what
/// the phone heard and the score.
class TalkTopicScreen extends StatefulWidget {
  const TalkTopicScreen({super.key, required this.topic, this.seconds = 60});

  final TalkTopic topic;

  /// How long the learner talks for.
  final int seconds;

  @override
  State<TalkTopicScreen> createState() => _TalkTopicScreenState();
}

class _TalkTopicScreenState extends State<TalkTopicScreen> {
  late final SpeechListener _listener;
  late final Speaker _speaker;
  _Stage _stage = _Stage.learn;
  bool _available = true;
  bool _showModel = false;
  Timer? _ticker;
  int _left = 0;

  /// What was heard in earlier stretches, and in the one going on now. The
  /// phone stops listening after a pause, so listening restarts until the
  /// minute is over.
  String _before = '';
  String _now = '';

  /// Each stretch of talk on its own, for the mistake spotter.
  final List<String> _parts = [];
  int _turn = 0;
  int _score = 0;
  int _earned = 0;

  String get _heard => [_before, _now].where((s) => s.isNotEmpty).join(' ');

  int get _words =>
      _heard.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;

  List<String> get _phrasesUsed => [
        for (final p in widget.topic.phrases)
          if (SpeechCheck.usesItem(_stem(p), _heard)) p,
      ];

  /// The fixed start of a phrase like "I grew up in…", for checking.
  static String _stem(String phrase) => phrase
      .replaceAll(RegExp(r'[.…]+$'), '')
      .replaceAll(RegExp(r'\s*\+.*$'), '')
      .trim();

  @override
  void initState() {
    super.initState();
    _listener = context.read<SpeechListener>();
    _speaker = context.read<Speaker>();
    _listener.init().then((ok) {
      if (mounted) setState(() => _available = ok);
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _turn++;
    _listener.stop();
    _speaker.stop();
    super.dispose();
  }

  Future<void> _start() async {
    await _speaker.stop();
    final turn = ++_turn;
    setState(() {
      _stage = _Stage.talking;
      _parts.clear();
      _before = '';
      _now = '';
      _left = widget.seconds;
    });
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || turn != _turn) return;
      if (_left <= 1) {
        _finish();
      } else {
        setState(() => _left--);
      }
    });
    if (_available) await _listen(turn);
  }

  Future<void> _listen(int turn) async {
    await _listener.start(onHeard: (words, isFinal) {
      if (!mounted || turn != _turn || _stage != _Stage.talking) return;
      setState(() => _now = words);
      if (isFinal) {
        if (words.trim().isNotEmpty) _parts.add(words);
        _before = _heard;
        _now = '';
        // Keep listening after a pause, until the minute is over.
        Future<void>.delayed(const Duration(milliseconds: 400), () {
          if (mounted && turn == _turn && _stage == _Stage.talking) {
            _listen(turn);
          }
        });
      }
    });
  }

  Future<void> _finish() async {
    if (_stage != _Stage.talking) return;
    _ticker?.cancel();
    final heard = _heard;
    if (_now.trim().isNotEmpty) _parts.add(_now);
    _turn++;
    setState(() {
      _stage = _Stage.done;
      _before = heard;
      _now = '';
    });
    await _listener.stop();
    final score = TalkTopic.scoreFor(_words);
    final progress = context.read<ProgressController>();
    final earned = score == 0
        ? 0
        : await progress.recordGrammar(widget.topic.id,
            correct: score, total: TalkTopic.maxScore);
    if (mounted) {
      setState(() {
        _score = score;
        _earned = earned;
      });
    }
  }

  Widget _heading(String text) => Padding(
        padding: const EdgeInsets.only(top: 14, bottom: 8),
        child: Text(text,
            style: TextStyle(
                color: AppTheme.muted(context),
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
                fontSize: 12)),
      );

  Widget _bullet(String text, IconData icon) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 18, color: TalkScreen.colors.first),
            const SizedBox(width: 10),
            Expanded(child: Text(text, style: const TextStyle(fontSize: 15))),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.topic.title)),
      body: SafeArea(
        child: switch (_stage) {
          _Stage.learn => _learn(context),
          _Stage.talking => _talking(context),
          _Stage.done => _done(context),
        },
      ),
    );
  }

  Widget _learn(BuildContext context) {
    final topic = widget.topic;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        Text(topic.prompt,
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
        _heading('IDEAS TO TALK ABOUT'),
        for (final idea in topic.ideas)
          _bullet(idea, Icons.lightbulb_outline_rounded),
        TamilHint(Tamil.lesson(topic.id), fontSize: 14.5),
        _heading('USEFUL PHRASES'),
        for (final p in topic.phrases)
          Row(
            children: [
              Expanded(
                child: TapToHearText(p,
                    style: const TextStyle(
                        fontStyle: FontStyle.italic, fontSize: 15)),
              ),
              IconButton(
                tooltip: 'Listen to "$p"',
                onPressed: () => _speaker.speak(p),
                icon: const Icon(Icons.volume_up_rounded),
                color: TalkScreen.colors.first,
              ),
            ],
          ),
        if (topic.uses.isNotEmpty) ...[
          _heading('WHERE TO USE IT'),
          for (final u in topic.uses) _bullet(u, Icons.place_outlined),
        ],
        const SizedBox(height: 8),
        if (!_showModel)
          OutlinedButton.icon(
            key: const Key('talk-show-model'),
            onPressed: () {
              setState(() => _showModel = true);
              _speaker.speak(topic.model);
            },
            icon: const Icon(Icons.volume_up_rounded),
            label: const Text('Hear an example answer'),
          )
        else ...[
          _heading('EXAMPLE ANSWER'),
          Container(
            key: const Key('talk-model'),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: TalkScreen.colors.first.withOpacity(0.08),
              borderRadius: BorderRadius.circular(AppTheme.radius),
            ),
            child: Text(topic.model,
                style: const TextStyle(fontSize: 15, height: 1.45)),
          ),
        ],
        const SizedBox(height: 20),
        if (!_available)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
                "This phone can't turn speech into text, so I can't count "
                'your words. You can still practise: talk for a minute and '
                'use the timer.',
                style: TextStyle(color: AppTheme.muted(context))),
          ),
        FilledButton.icon(
          key: const Key('talk-start'),
          onPressed: _start,
          icon: const Icon(Icons.mic_rounded),
          label: Text('Talk for ${widget.seconds} seconds'),
        ),
      ],
    );
  }

  Widget _talking(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        Text(widget.topic.prompt,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
        const SizedBox(height: 16),
        Center(
          child: Text('$_left',
              key: const Key('talk-seconds-left'),
              style: TextStyle(
                  fontSize: 56,
                  fontWeight: FontWeight.w800,
                  color:
                      _left <= 10 ? AppTheme.wrong : TalkScreen.colors.first)),
        ),
        Center(
          child: Text('seconds left · $_words words so far',
              style: TextStyle(color: AppTheme.muted(context))),
        ),
        _heading('IDEAS'),
        for (final idea in widget.topic.ideas)
          _bullet(idea, Icons.lightbulb_outline_rounded),
        _heading('WHAT I HEAR'),
        Text(_heard.isEmpty ? '…' : _heard,
            key: const Key('talk-heard'),
            style: const TextStyle(fontSize: 15, height: 1.4)),
        const SizedBox(height: 20),
        FilledButton(
          key: const Key('talk-stop'),
          onPressed: _finish,
          child: const Text("I've finished"),
        ),
      ],
    );
  }

  Widget _done(BuildContext context) {
    final used = _phrasesUsed;
    final message = _words == 0
        ? "I didn't hear anything. Try again, a little louder and closer to "
            'the phone.'
        : _score >= TalkTopic.maxScore
            ? 'Excellent! You kept talking for the whole minute.'
            : _score >= 5
                ? 'Good work. Try to add one more idea next time.'
                : 'A good start. Use the ideas list to keep going longer.';
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        Text('$_words words',
            key: const Key('talk-words'),
            style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w800)),
        Text('Score $_score/${TalkTopic.maxScore}'
            '${_earned > 0 ? ' · +$_earned XP' : ''}'),
        const SizedBox(height: 8),
        Text(message, style: const TextStyle(fontSize: 15.5)),
        _heading('PHRASES YOU USED'),
        if (used.isEmpty)
          Text('None this time. Try one of the useful phrases next time.',
              style: TextStyle(color: AppTheme.muted(context)))
        else
          for (final p in used) _bullet(p, Icons.check_rounded),
        _heading('CONNECTING WORDS YOU USED'),
        Builder(builder: (context) {
          final linkers = SpeakingFeedback.connectorsUsed(_heard);
          return Text(
            linkers.isEmpty
                ? 'None this time. Try and then, because, also or the thing is '
                    'to join your ideas.'
                : linkers.join(', '),
            key: const Key('talk-connectors'),
            style: const TextStyle(fontSize: 15),
          );
        }),
        Builder(builder: (context) {
          final again = SpeakingFeedback.repeated(_heard);
          if (again.isEmpty) return const SizedBox.shrink();
          return Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(
              'You said ${again.take(3).join(', ')} many times. Try another '
              'word next time.',
              key: const Key('talk-repeated'),
              style: const TextStyle(fontSize: 15),
            ),
          );
        }),
        if (SlipCheck.checkAll(_parts).isNotEmpty) ...[
          _heading('SAY IT BETTER'),
          SlipNotes(_parts),
        ],
        _heading('WHAT I HEARD'),
        Text(_heard.isEmpty ? '…' : _heard,
            style: const TextStyle(fontSize: 15, height: 1.4)),
        if (_heard.isNotEmpty) ...[
          const SizedBox(height: 8),
          OutlinedButton.icon(
            key: const Key('talk-hear-back'),
            onPressed: () => _speaker.speak(_heard),
            icon: const Icon(Icons.replay_rounded),
            label: const Text('Hear what I heard'),
          ),
          const SizedBox(height: 4),
          Text(
            'If a word here is wrong, the phone didn\'t catch it clearly. '
            'Say that word again slowly a few times.',
            style: TextStyle(color: AppTheme.muted(context), fontSize: 13.5),
          ),
        ],
        const SizedBox(height: 20),
        FilledButton(
          key: const Key('talk-again'),
          onPressed: _start,
          child: const Text('Talk again'),
        ),
        const SizedBox(height: 8),
        OutlinedButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Back to topics'),
        ),
      ],
    );
  }
}
