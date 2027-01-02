import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/reply_check.dart';
import '../data/sentence_patterns.dart';
import '../data/tamil.dart';
import '../models/game_mode.dart';
import '../models/sentence_pattern.dart';
import '../services/listener.dart';
import '../services/speaker.dart';
import '../state/progress_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/mic_button.dart';
import '../widgets/slip_notes.dart';
import '../widgets/tamil_hint.dart';
import 'result_screen.dart';

/// One thing to say in pattern practice: a situation and the pattern to
/// answer it with.
class PatternTask {
  const PatternTask(this.pattern, this.prompt);

  final SentencePattern pattern;
  final String prompt;
}

/// The list of sentence patterns, grouped by what they help you say.
class PatternsScreen extends StatelessWidget {
  const PatternsScreen({super.key});

  static const List<Color> colors = [Color(0xFF8B5CF6), Color(0xFFEC4899)];

  /// Situations in one mixed practice round.
  static const int mixedRound = 6;

  static List<PatternTask> mixedTasks([Random? random]) {
    final rnd = random ?? Random();
    final patterns = [...SentencePatterns.all]..shuffle(rnd);
    return patterns
        .take(mixedRound)
        .map((p) => PatternTask(p, p.prompts[rnd.nextInt(p.prompts.length)]))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<ProgressController>();
    final muted = AppTheme.muted(context);
    final children = <Widget>[
      Text(
        'Stop translating word by word. Learn a sentence start, then fill '
        'it with your own words.',
        style: TextStyle(color: muted),
      ),
      const SizedBox(height: 14),
      Material(
        color: colors.first.withOpacity(0.12),
        borderRadius: BorderRadius.circular(AppTheme.radius),
        child: ListTile(
          key: const Key('patterns-mixed'),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppTheme.radius)),
          leading: Icon(Icons.shuffle_rounded, color: colors.first),
          title: const Text('Mixed practice',
              style: TextStyle(fontWeight: FontWeight.w700)),
          subtitle: const Text('6 situations, each with a different pattern'),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const PatternPracticeScreen(
                title: 'Mixed practice',
                buildTasks: PatternsScreen.mixedTasks,
              ),
            ),
          ),
        ),
      ),
    ];
    for (final group in SentencePatterns.groups) {
      children
        ..add(const SizedBox(height: 22))
        ..add(Text(group.toUpperCase(),
            style: TextStyle(
                color: muted,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
                fontSize: 12)))
        ..add(const SizedBox(height: 8));
      for (final pattern in SentencePatterns.inGroup(group)) {
        final best = progress.patternBest(pattern.id);
        final total = pattern.prompts.length;
        children
          ..add(Material(
            color: AppTheme.card(context),
            borderRadius: BorderRadius.circular(AppTheme.radius),
            child: ListTile(
              key: Key('pattern-item-${pattern.id}'),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radius)),
              title: Text(pattern.pattern,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text('${pattern.levelLabel} · ${pattern.use}'),
              trailing: best == 0
                  ? const Icon(Icons.chevron_right_rounded)
                  : Text('$best/$total',
                      style: TextStyle(
                          color: best == total
                              ? AppTheme.correct
                              : AppTheme.muted(context),
                          fontWeight: FontWeight.w700)),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => PatternLessonScreen(pattern: pattern),
                ),
              ),
            ),
          ))
          ..add(const SizedBox(height: 8));
      }
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Sentence patterns')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: children,
      ),
    );
  }
}

/// Learn one pattern: when to use it and examples to hear, then practise.
class PatternLessonScreen extends StatelessWidget {
  const PatternLessonScreen({super.key, required this.pattern});

  final SentencePattern pattern;

  @override
  Widget build(BuildContext context) {
    final speaker = context.read<Speaker>();
    final muted = AppTheme.muted(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Sentence pattern')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            _PatternCard(pattern: pattern),
            const SizedBox(height: 22),
            Text('EXAMPLES',
                style: TextStyle(
                    color: muted,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                    fontSize: 12)),
            const SizedBox(height: 8),
            for (var i = 0; i < pattern.examples.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(pattern.examples[i],
                          style: const TextStyle(fontSize: 16.5)),
                    ),
                    IconButton(
                      key: Key('pattern-example-$i'),
                      tooltip: 'Listen',
                      onPressed: () => speaker.speak(pattern.examples[i]),
                      icon: const Icon(Icons.volume_up_rounded),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 12),
            Text(
              'Now you try. I will give you ${pattern.prompts.length} '
              'situations. Answer each one out loud with a sentence of your '
              'own that uses this pattern.',
              style: TextStyle(color: muted),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              key: const Key('pattern-start'),
              onPressed: () => Navigator.of(context).pushReplacement(
                MaterialPageRoute<void>(
                  builder: (_) => PatternPracticeScreen(
                    title: pattern.pattern,
                    patternId: pattern.id,
                    buildTasks: ([_]) => [
                      for (final p in pattern.prompts) PatternTask(pattern, p),
                    ],
                  ),
                ),
              ),
              icon: const Icon(Icons.mic_rounded),
              label: const Text('Practise it'),
            ),
          ],
        ),
      ),
    );
  }
}

class _PatternCard extends StatelessWidget {
  const _PatternCard({required this.pattern});

  final SentencePattern pattern;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors:
              PatternsScreen.colors.map((c) => c.withOpacity(0.14)).toList(),
        ),
        borderRadius: BorderRadius.circular(AppTheme.radius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(pattern.pattern,
              key: const Key('pattern-title'),
              style:
                  const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text('${pattern.group} · ${pattern.levelLabel}',
              style: TextStyle(color: AppTheme.muted(context), fontSize: 12.5)),
          const SizedBox(height: 8),
          Text(pattern.use, style: const TextStyle(fontSize: 15)),
          TamilHint(Tamil.lesson(pattern.id)),
        ],
      ),
    );
  }
}

/// Builds the situations for one practice round.
typedef PatternTasksBuilder = List<PatternTask> Function([Random? random]);

/// Say your own sentence with a pattern for each situation.
class PatternPracticeScreen extends StatefulWidget {
  const PatternPracticeScreen({
    super.key,
    required this.title,
    required this.buildTasks,
    this.patternId,
  });

  final String title;
  final PatternTasksBuilder buildTasks;

  /// The pattern this round practises, to save its best score. Null for a
  /// mixed round.
  final String? patternId;

  @override
  State<PatternPracticeScreen> createState() => _PatternPracticeScreenState();
}

class _PatternPracticeScreenState extends State<PatternPracticeScreen> {
  late final SpeechListener _listener;
  late final Speaker _speaker;
  late final List<PatternTask> _tasks;

  bool? _available;
  int _index = 0;
  bool _listening = false;
  String _heard = '';
  bool _checked = false;
  bool _passed = false;
  int _passes = 0;
  bool _showIdea = false;

  PatternTask get _task => _tasks[_index];

  @override
  void initState() {
    super.initState();
    _listener = context.read<SpeechListener>();
    _speaker = context.read<Speaker>();
    _tasks = widget.buildTasks();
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
          _checked = true;
          _passed = ReplyCheck.usesPattern(_task.pattern, _heard);
        }
      });
    });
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
    if (_index < _tasks.length - 1) {
      setState(() {
        _index++;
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
    final id = widget.patternId;
    final earned = id == null
        ? await progress.recordRound(correct: _passes, total: _tasks.length)
        : await progress.recordPattern(id,
            correct: _passes, total: _tasks.length);
    final unlocked = GameMode.values
        .where((m) => progress.unlockedModes.contains(m) && !before.contains(m))
        .toList();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => ResultScreen(
          title: widget.title,
          colors: PatternsScreen.colors,
          correct: _passes,
          total: _tasks.length,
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
        builder: (_) => PatternPracticeScreen(
          title: widget.title,
          buildTasks: widget.buildTasks,
          patternId: widget.patternId,
        ),
      ),
    );
  }

  String get _patternStart {
    // "I'm planning to + verb" -> "I'm planning to"
    final p = _task.pattern.pattern;
    final cut = p.indexOf(' +');
    return (cut > 0 ? p.substring(0, cut) : p)
        .replaceAll('…', '')
        .replaceAll(RegExp(r'[\s,?]+$'), '')
        .trim();
  }

  String _feedbackText() {
    if (_heard.trim().isEmpty) {
      return "I didn't hear anything. Try again a little closer to the phone.";
    }
    return _passed
        ? 'Well done! You used "$_patternStart" in your own sentence.'
        : 'Try a full sentence that uses "$_patternStart".';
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
    if (_available == false) return const NoMicMessage();
    final muted = AppTheme.muted(context);
    final pattern = _task.pattern;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: _index / _tasks.length,
            minHeight: 8,
            semanticsLabel: 'Progress',
          ),
        ),
        const SizedBox(height: 6),
        Text('${_index + 1} of ${_tasks.length}',
            style: TextStyle(color: muted, fontSize: 12.5)),
        const SizedBox(height: 16),
        _PatternCard(pattern: pattern),
        const SizedBox(height: 20),
        Text('SAY IT IN YOUR OWN WORDS',
            style: TextStyle(
                color: muted,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
                fontSize: 12)),
        const SizedBox(height: 8),
        Text(_task.prompt,
            key: const Key('pattern-prompt'),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () => setState(() => _showIdea = !_showIdea),
            icon: const Icon(Icons.lightbulb_outline_rounded),
            label: Text(_showIdea ? 'Hide the idea' : 'Need an idea?'),
          ),
        ),
        if (_showIdea)
          Row(
            children: [
              Expanded(
                child: Text('For example: ${pattern.examples[_index % 3]}',
                    style:
                        TextStyle(color: muted, fontStyle: FontStyle.italic)),
              ),
              IconButton(
                tooltip: 'Listen',
                onPressed: () => _speaker.speak(pattern.examples[_index % 3]),
                icon: const Icon(Icons.volume_up_rounded),
              ),
            ],
          ),
        const SizedBox(height: 20),
        Center(
          child: MicButton(
            key: const Key('pattern-mic'),
            listening: _listening,
            onPressed: _checked ? null : _toggleMic,
            color: PatternsScreen.colors.first,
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
          Text('You said: "$_heard"'),
        ],
        if (_checked) ...[
          const SizedBox(height: 14),
          FeedbackBox(
            passed: _passed,
            text: _feedbackText(),
            textKey: const Key('pattern-feedback'),
          ),
          SlipNotes([_heard]),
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
                  key: const Key('pattern-next'),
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
              child: const Text('Skip this one'),
            ),
          ),
        ],
      ],
    );
  }
}
