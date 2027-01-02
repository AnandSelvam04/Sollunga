import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/claude_message.dart';
import '../data/scene_talk.dart';
import '../data/slip_check.dart';
import '../models/scene.dart';
import '../services/listener.dart';
import '../services/speaker.dart';
import '../state/progress_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/mic_button.dart';
import '../widgets/slip_notes.dart';
import 'claude_screen.dart';
import 'conversations_screen.dart';

/// One conversation: the phone asks, the learner answers aloud in their own
/// words, and the next line depends on what they said. Slips are shown with
/// the right sentence, and the talk goes on.
class ConversationScreen extends StatefulWidget {
  const ConversationScreen({super.key, required this.scene});

  final Scene scene;

  /// How long to wait in silence before taking what was heard as the
  /// answer, in case the phone never says it stopped listening.
  static const Duration quiet = Duration(seconds: 8);

  /// How long the phone has to send its last words after it is stopped.
  static const Duration lastWords = Duration(milliseconds: 900);

  @override
  State<ConversationScreen> createState() => _ConversationScreenState();
}

class _ConversationScreenState extends State<ConversationScreen> {
  late final SpeechListener _listener;
  late final Speaker _speaker;
  final ScrollController _scroll = ScrollController();
  final TextEditingController _typed = TextEditingController();

  late SceneTalk _talk = SceneTalk(widget.scene);
  bool _started = false;
  bool? _available;
  bool _typing = false;
  late bool _tamil = widget.scene.level == 1;
  bool _ideas = false;

  bool _listening = false;
  String _heard = '';
  bool _nothingHeard = false;
  Timer? _timer;

  /// Goes up each time the microphone opens or closes, so late words are
  /// ignored.
  int _turn = 0;

  bool _showResult = false;
  int _earned = 0;

  @override
  void initState() {
    super.initState();
    _listener = context.read<SpeechListener>();
    _speaker = context.read<Speaker>();
    _listener.init().then((ok) {
      if (!mounted) return;
      setState(() {
        _available = ok;
        if (!ok) _typing = true;
      });
    });
  }

  @override
  void dispose() {
    _turn++;
    _timer?.cancel();
    _listener.stop();
    _speaker.stop();
    _scroll.dispose();
    _typed.dispose();
    super.dispose();
  }

  void _start() {
    setState(() {
      _talk = SceneTalk(widget.scene);
      _started = true;
      _showResult = false;
      _ideas = false;
      _heard = '';
      _nothingHeard = false;
      _earned = 0;
    });
    _speaker.speak(_talk.lastLine.text);
  }

  Future<void> _toggleMic() async {
    if (_listening) {
      _stopListening(_turn);
      return;
    }
    final turn = ++_turn;
    setState(() {
      _listening = true;
      _heard = '';
      _nothingHeard = false;
    });
    await _speaker.stop();
    if (!mounted || turn != _turn) return;
    _waitForQuiet(turn);
    await _listener.start(onHeard: (words, isFinal) {
      if (!mounted || turn != _turn) return;
      if (isFinal) {
        _take(words.trim().isEmpty ? _heard : words);
      } else {
        setState(() => _heard = words);
        _waitForQuiet(turn);
      }
    });
  }

  void _waitForQuiet(int turn) {
    _timer?.cancel();
    _timer = Timer(ConversationScreen.quiet, () => _stopListening(turn));
  }

  /// Stops the microphone and takes what was heard, even if the phone never
  /// sends its last words.
  void _stopListening(int turn) {
    if (!mounted || turn != _turn) return;
    _timer?.cancel();
    _timer = Timer(ConversationScreen.lastWords, () {
      if (mounted && turn == _turn) _take(_heard);
    });
    _listener.stop();
  }

  /// Gives an answer, spoken or typed, to the conversation.
  void _take(String words) {
    _turn++;
    _timer?.cancel();
    final result = _talk.answer(words);
    setState(() {
      _listening = false;
      _heard = '';
      _nothingHeard = result == TalkResult.silent;
      // Ideas open by themselves when the learner is stuck.
      _ideas = result == TalkResult.tryAgain;
    });
    if (result == TalkResult.silent) return;
    _speaker.speak(_talk.lastLine.text);
    _scrollToEnd();
  }

  void _sendTyped() {
    final words = _typed.text.trim();
    if (words.isEmpty) return;
    _typed.clear();
    _take(words);
  }

  void _undo() {
    _turn++;
    _timer?.cancel();
    _listener.stop();
    _speaker.stop();
    setState(() {
      _talk.undo();
      _listening = false;
      _heard = '';
      _nothingHeard = false;
      _ideas = false;
    });
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      _scroll.animateTo(_scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
    });
  }

  Future<void> _finish() async {
    await _speaker.stop();
    if (!mounted) return;
    final understood = _talk.understood;
    final earned = understood == 0
        ? 0
        : await context.read<ProgressController>().recordGrammar(
            widget.scene.id,
            correct: understood,
            total: _talk.answered);
    if (!mounted) return;
    setState(() {
      _earned = earned;
      _showResult = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.scene.title),
        actions: [
          IconButton(
            key: const Key('talk-tamil'),
            tooltip: _tamil ? 'Hide the Tamil' : 'Show the Tamil',
            onPressed: () => setState(() => _tamil = !_tamil),
            icon: Icon(
                _tamil ? Icons.translate_rounded : Icons.g_translate_rounded,
                color: _tamil ? ConversationsScreen.colors.first : null),
          ),
        ],
      ),
      body: SafeArea(
        child: _available == null
            ? const Center(child: CircularProgressIndicator())
            : !_started
                ? _intro(context)
                : _showResult
                    ? _result(context)
                    : Column(
                        children: [
                          Expanded(child: _lines(context)),
                          _controls(context),
                        ],
                      ),
      ),
    );
  }

  Widget _intro(BuildContext context) {
    final scene = widget.scene;
    final muted = AppTheme.muted(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        Icon(ConversationsScreen.iconFor(scene),
            size: 64, color: ConversationsScreen.colors.first),
        const SizedBox(height: 16),
        Text(scene.place.text,
            key: const Key('scene-place'),
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        Text(scene.place.tamil, style: TextStyle(fontSize: 15, color: muted)),
        const SizedBox(height: 18),
        const Text(
          'Say anything you like, in your own words. Short answers are fine. '
          'If you get stuck, tap the bulb for ideas.',
          style: TextStyle(fontSize: 15.5),
        ),
        const SizedBox(height: 4),
        Text(
          'உங்கள் சொந்த வார்த்தைகளில் பதில் சொல்லுங்கள். '
          'தெரியவில்லை என்றால் விளக்குப் படத்தைத் தொடுங்கள்.',
          style: TextStyle(fontSize: 14, color: muted),
        ),
        if (_available == false) ...[
          const SizedBox(height: 14),
          Text(
            "This phone can't turn speech into text, so type your answers. "
            'Say them out loud too. To speak instead, allow microphone '
            'access for Sollunga in your phone settings.',
            key: const Key('talk-no-mic'),
            style: TextStyle(color: muted),
          ),
        ],
        const SizedBox(height: 24),
        FilledButton(
          key: const Key('talk-begin'),
          onPressed: _start,
          child: const Text('Start talking'),
        ),
      ],
    );
  }

  Widget _lines(BuildContext context) {
    final turns = _talk.turns;
    final lastMine = turns.lastIndexWhere((t) => t.mine);
    return ListView(
      key: const Key('talk-lines'),
      controller: _scroll,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      children: [
        for (var i = 0; i < turns.length; i++) ...[
          turns[i].mine
              ? _mine(context, turns[i], canUndo: i == lastMine)
              : _theirs(context, turns[i], last: i == turns.length - 1),
          const SizedBox(height: 10),
        ],
        if (_ideas && !_talk.finished) _ideaList(context),
      ],
    );
  }

  Widget _theirs(BuildContext context, TalkTurn turn, {required bool last}) {
    final color = ConversationsScreen.colors.first;
    final showTamil = _tamil || (last && _talk.missed);
    return Align(
      alignment: Alignment.centerLeft,
      child: FractionallySizedBox(
        widthFactor: 0.9,
        alignment: Alignment.centerLeft,
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 10, 6, 12),
          decoration: BoxDecoration(
            color: AppTheme.card(context),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(4),
              topRight: Radius.circular(AppTheme.radius),
              bottomLeft: Radius.circular(AppTheme.radius),
              bottomRight: Radius.circular(AppTheme.radius),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.scene.partner,
                        style: TextStyle(
                            color: AppTheme.readable(context, color),
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800)),
                    const SizedBox(height: 3),
                    Text(turn.text,
                        key: last ? const Key('talk-line') : null,
                        style: const TextStyle(fontSize: 17, height: 1.35)),
                    if (showTamil) ...[
                      const SizedBox(height: 5),
                      Text(turn.tamil ?? '',
                          style: TextStyle(
                              color: AppTheme.muted(context),
                              fontSize: 14,
                              height: 1.4)),
                    ],
                  ],
                ),
              ),
              IconButton(
                key: last ? const Key('talk-hear') : null,
                tooltip: 'Hear it again, slowly',
                onPressed: () => _speaker.speak(turn.text, slow: true),
                icon: Icon(Icons.volume_up_rounded, color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _mine(BuildContext context, TalkTurn turn, {required bool canUndo}) {
    return Align(
      alignment: Alignment.centerRight,
      child: FractionallySizedBox(
        widthFactor: 0.9,
        alignment: Alignment.centerRight,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
              decoration: BoxDecoration(
                color: AppTheme.primary.withOpacity(0.16),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(AppTheme.radius),
                  topRight: Radius.circular(4),
                  bottomLeft: Radius.circular(AppTheme.radius),
                  bottomRight: Radius.circular(AppTheme.radius),
                ),
              ),
              child: Text(turn.text,
                  style: const TextStyle(fontSize: 17, height: 1.35)),
            ),
            SlipNotes([turn.text], brief: true),
            if (canUndo)
              TextButton(
                key: const Key('talk-undo'),
                onPressed: _undo,
                child: const Text('Not what you said? Say it again'),
              ),
          ],
        ),
      ),
    );
  }

  Widget _ideaList(BuildContext context) {
    final muted = AppTheme.muted(context);
    return Container(
      key: const Key('talk-ideas'),
      padding: const EdgeInsets.fromLTRB(14, 10, 6, 8),
      decoration: BoxDecoration(
        border: Border.all(color: AppTheme.divider(context)),
        borderRadius: BorderRadius.circular(AppTheme.radius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('YOU COULD SAY',
              style: TextStyle(
                  color: muted,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                  fontSize: 12)),
          for (final idea in _talk.node.ideas)
            Row(
              children: [
                Expanded(
                    child: Text(idea, style: const TextStyle(fontSize: 15.5))),
                IconButton(
                  tooltip: 'Listen to "$idea"',
                  visualDensity: VisualDensity.compact,
                  onPressed: () => _speaker.speak(idea),
                  icon: const Icon(Icons.volume_up_rounded, size: 20),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _controls(BuildContext context) {
    final muted = AppTheme.muted(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: AppTheme.divider(context))),
      ),
      child: _talk.finished
          ? FilledButton(
              key: const Key('talk-finish'),
              onPressed: _finish,
              child: const Text('See how it went'),
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _listening
                      ? (_heard.isEmpty ? 'Listening…' : _heard)
                      : _nothingHeard
                          ? "I didn't hear anything. Try again, a little "
                              'closer to the phone.'
                          : _typing
                              ? 'Type your answer, and say it out loud'
                              : 'Tap the microphone and answer',
                  key: const Key('talk-status'),
                  textAlign: TextAlign.center,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: muted, fontSize: 14.5),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    IconButton(
                      key: const Key('talk-ideas-button'),
                      tooltip: _ideas ? 'Hide the ideas' : 'Ideas',
                      onPressed: () {
                        setState(() => _ideas = !_ideas);
                        if (_ideas) _scrollToEnd();
                      },
                      icon: Icon(_ideas
                          ? Icons.lightbulb_rounded
                          : Icons.lightbulb_outline_rounded),
                    ),
                    Expanded(
                      child: _typing
                          ? TextField(
                              key: const Key('talk-input'),
                              controller: _typed,
                              textInputAction: TextInputAction.send,
                              onSubmitted: (_) => _sendTyped(),
                              decoration: InputDecoration(
                                hintText: 'Your answer',
                                isDense: true,
                                border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14)),
                                suffixIcon: IconButton(
                                  key: const Key('talk-send'),
                                  tooltip: 'Send',
                                  onPressed: _sendTyped,
                                  icon: const Icon(Icons.send_rounded),
                                ),
                              ),
                            )
                          : Center(
                              child: MicButton(
                                key: const Key('talk-mic'),
                                listening: _listening,
                                onPressed: _toggleMic,
                                color: ConversationsScreen.colors.first,
                              ),
                            ),
                    ),
                    if (_available ?? false)
                      IconButton(
                        key: const Key('talk-type'),
                        tooltip: _typing ? 'Speak instead' : 'Type instead',
                        onPressed: _listening
                            ? null
                            : () => setState(() {
                                  _typing = !_typing;
                                  _nothingHeard = false;
                                }),
                        icon: Icon(_typing
                            ? Icons.mic_rounded
                            : Icons.keyboard_rounded),
                      )
                    else
                      const SizedBox(width: 48),
                  ],
                ),
              ],
            ),
    );
  }

  Widget _result(BuildContext context) {
    final muted = AppTheme.muted(context);
    final understood = _talk.understood;
    final total = _talk.answered;
    final slips = SlipCheck.checkAll(_talk.said);
    final message = understood == total
        ? '${widget.scene.partner} understood everything you said.'
        : understood == 0
            ? 'That was hard, and you kept going. Tap the bulb for ideas '
                'next time.'
            : 'You kept the talk going to the end. Well done!';
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: [
        Text('$understood of $total understood',
            key: const Key('talk-score'),
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
        if (_earned > 0)
          Text('+$_earned XP',
              style: const TextStyle(
                  color: AppTheme.accent, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        Text(message, style: const TextStyle(fontSize: 15.5)),
        const SizedBox(height: 18),
        Text('SAY IT BETTER',
            style: TextStyle(
                color: muted,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
                fontSize: 12)),
        if (slips.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text("I didn't spot any common slips this time.",
                key: const Key('talk-no-slips'),
                style: TextStyle(color: muted, fontSize: 15)),
          )
        else
          SlipNotes(_talk.said),
        const SizedBox(height: 24),
        FilledButton(
          key: const Key('talk-again'),
          onPressed: _start,
          child: const Text('Talk again, another way'),
        ),
        const SizedBox(height: 10),
        ClaudeButton(topic: ClaudeTopic.scene(widget.scene)),
        const SizedBox(height: 10),
        OutlinedButton(
          key: const Key('talk-done'),
          style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(52)),
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Done'),
        ),
      ],
    );
  }
}
