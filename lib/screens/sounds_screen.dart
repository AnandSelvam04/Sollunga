import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/sound_lessons.dart';
import '../models/game_mode.dart';
import '../models/sound_lesson.dart';
import '../services/listener.dart';
import '../services/speaker.dart';
import '../state/progress_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/mic_button.dart';
import '../widgets/tamil_hint.dart';
import 'result_screen.dart';

/// English sounds that are hard for Tamil speakers: hear the difference,
/// pick the word you heard, then say it yourself.
class SoundsScreen extends StatelessWidget {
  const SoundsScreen({super.key});

  static const List<Color> colors = [Color(0xFF8B5CF6), Color(0xFFEC4899)];

  /// A listening round mixing word pairs from every pair lesson.
  static List<SoundQuestion> mixedRound([Random? random]) {
    final r = random ?? Random();
    final pool = [
      for (final l in SoundLessons.all)
        if (l.pairs.isNotEmpty) ...l.listenRound(r),
    ]..shuffle(r);
    return pool.take(10).toList();
  }

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<ProgressController>();
    final muted = AppTheme.muted(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Sounds')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          Text(
            'The English sounds Tamil speakers find hardest. Hear the '
            'difference, pick the word you heard, then say it yourself.',
            style: TextStyle(color: muted),
          ),
          const SizedBox(height: 14),
          Material(
            color: colors.first.withOpacity(0.12),
            borderRadius: BorderRadius.circular(AppTheme.radius),
            child: ListTile(
              key: const Key('sounds-quiz'),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radius)),
              leading: Icon(Icons.hearing_rounded, color: colors.first),
              title: const Text('Mixed listening test',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              subtitle: const Text('10 word pairs from every lesson'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const SoundListenScreen(
                    title: 'Mixed listening test',
                    buildQuestions: SoundsScreen.mixedRound,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          for (final lesson in SoundLessons.all)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Material(
                color: AppTheme.card(context),
                borderRadius: BorderRadius.circular(AppTheme.radius),
                child: ListTile(
                  key: Key('sound-item-${lesson.id}'),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppTheme.radius)),
                  title: Text(lesson.title,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(lesson.summary),
                  trailing: () {
                    final best = progress.grammarBest(lesson.id);
                    if (best == 0) {
                      return const Icon(Icons.chevron_right_rounded);
                    }
                    final total = lesson.listenCount;
                    return Text('$best/$total',
                        style: TextStyle(
                            color: best >= total ? AppTheme.correct : muted,
                            fontWeight: FontWeight.w700));
                  }(),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => SoundLessonScreen(lesson: lesson),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// One sound: how to make it, word pairs to hear, then the two practices.
class SoundLessonScreen extends StatelessWidget {
  const SoundLessonScreen({super.key, required this.lesson});

  final SoundLesson lesson;

  @override
  Widget build(BuildContext context) {
    final speaker = context.read<Speaker>();
    final muted = AppTheme.muted(context);
    final color = SoundsScreen.colors.first;

    Widget header(String text) => Padding(
          padding: const EdgeInsets.only(top: 18, bottom: 8),
          child: Text(text,
              style: TextStyle(
                  color: muted,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                  fontSize: 12)),
        );

    Widget wordChip(String word) => ActionChip(
          avatar: Icon(Icons.volume_up_rounded, size: 18, color: color),
          label: Text(word, style: const TextStyle(fontSize: 16)),
          onPressed: () => speaker.speak(word, slow: true),
        );

    return Scaffold(
      appBar: AppBar(title: Text(lesson.title)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          Text(lesson.summary, style: TextStyle(color: muted)),
          const SizedBox(height: 16),
          for (final tip in lesson.tips)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.check_rounded, size: 20, color: color),
                  const SizedBox(width: 10),
                  Expanded(
                      child: Text(tip, style: const TextStyle(fontSize: 15.5))),
                ],
              ),
            ),
          TamilHint(lesson.tamil, fontSize: 14.5),
          if (lesson.pairs.isNotEmpty) ...[
            header('TAP TO HEAR THE DIFFERENCE'),
            for (final pair in lesson.pairs)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    Expanded(child: wordChip(pair[0])),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Text('or', style: TextStyle(color: muted)),
                    ),
                    Expanded(child: wordChip(pair[1])),
                  ],
                ),
              ),
          ],
          if (lesson.words.isNotEmpty) ...[
            header('MORE WORDS TO TRY'),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [for (final w in lesson.words) wordChip(w)],
            ),
          ],
          const SizedBox(height: 22),
          if (lesson.hasListening)
            FilledButton.icon(
              key: const Key('sound-listen'),
              icon: const Icon(Icons.hearing_rounded),
              label: const Text('Listening test'),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => SoundListenScreen(
                    title: lesson.title,
                    buildQuestions: lesson.listenRound,
                    lessonId: lesson.id,
                  ),
                ),
              ),
            ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            key: const Key('sound-say'),
            icon: const Icon(Icons.mic_rounded),
            label: const Text('Say the words'),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => SoundSayScreen(lesson: lesson),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Builds the questions for one listening round.
typedef SoundQuestionsBuilder = List<SoundQuestion> Function([Random? random]);

/// The phone says a word; the learner picks the one they heard.
class SoundListenScreen extends StatefulWidget {
  const SoundListenScreen({
    super.key,
    required this.title,
    required this.buildQuestions,
    this.lessonId,
  });

  final String title;
  final SoundQuestionsBuilder buildQuestions;

  /// The lesson this round belongs to, to save its best score.
  final String? lessonId;

  @override
  State<SoundListenScreen> createState() => _SoundListenScreenState();
}

class _SoundListenScreenState extends State<SoundListenScreen> {
  late final Speaker _speaker;
  late final List<SoundQuestion> _questions;
  int _index = 0;
  String? _chosen;
  int _correct = 0;

  SoundQuestion get _q => _questions[_index];

  @override
  void initState() {
    super.initState();
    _speaker = context.read<Speaker>();
    _questions = widget.buildQuestions();
    WidgetsBinding.instance.addPostFrameCallback((_) => _play());
  }

  @override
  void dispose() {
    _speaker.stop();
    super.dispose();
  }

  void _play({bool slow = false}) {
    if (mounted) _speaker.speak(_q.speak, slow: slow);
  }

  void _choose(String option) {
    if (_chosen != null) return;
    setState(() {
      _chosen = option;
      if (option == _q.answer) _correct++;
    });
  }

  Future<void> _next() async {
    if (_index < _questions.length - 1) {
      setState(() {
        _index++;
        _chosen = null;
      });
      _play();
      return;
    }
    final progress = context.read<ProgressController>();
    final before = progress.unlockedModes;
    final id = widget.lessonId;
    final total = _questions.length;
    final earned = id == null
        ? await progress.recordRound(correct: _correct, total: total)
        : await progress.recordGrammar(id, correct: _correct, total: total);
    final unlocked = GameMode.values
        .where((m) => progress.unlockedModes.contains(m) && !before.contains(m))
        .toList();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => ResultScreen(
          title: widget.title,
          colors: SoundsScreen.colors,
          correct: _correct,
          total: total,
          earnedXp: earned,
          newlyUnlocked: unlocked,
          onPlayAgain: () => Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(
              builder: (_) => SoundListenScreen(
                title: widget.title,
                buildQuestions: widget.buildQuestions,
                lessonId: widget.lessonId,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final answered = _chosen != null;
    final color = SoundsScreen.colors.first;
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            Text('Question ${_index + 1} of ${_questions.length}',
                style: TextStyle(color: AppTheme.muted(context))),
            const SizedBox(height: 14),
            const Text('Which one did you hear?',
                style: TextStyle(fontSize: 21, fontWeight: FontWeight.w700)),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    key: const Key('sound-play'),
                    style: FilledButton.styleFrom(backgroundColor: color),
                    onPressed: () => _play(),
                    icon: const Icon(Icons.volume_up_rounded),
                    label: const Text('Play again'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _play(slow: true),
                    icon: const Icon(Icons.slow_motion_video_rounded),
                    label: const Text('Slowly'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            for (final option in _q.options)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _SoundOption(
                  label: option,
                  color: !answered
                      ? null
                      : option == _q.answer
                          ? AppTheme.correct
                          : option == _chosen
                              ? AppTheme.wrong
                              : null,
                  onTap: () => _choose(option),
                ),
              ),
            if (answered) ...[
              const SizedBox(height: 6),
              Text(
                '${_chosen == _q.answer ? 'Correct!' : 'Not quite.'} ${_q.why}',
                key: const Key('sound-why'),
                style: const TextStyle(fontSize: 15),
              ),
              const SizedBox(height: 16),
              FilledButton(
                key: const Key('sound-next'),
                onPressed: _next,
                child: Text(_index < _questions.length - 1 ? 'Next' : 'Finish'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SoundOption extends StatelessWidget {
  const _SoundOption({
    required this.label,
    required this.color,
    required this.onTap,
  });

  final String label;
  final Color? color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final border = color ?? AppTheme.divider(context);
    return Material(
      color: color == null ? AppTheme.card(context) : border.withOpacity(0.14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: border, width: 1.5),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Text(label,
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
        ),
      ),
    );
  }
}

/// Say each word aloud; the phone checks it heard that word and not the
/// one it is often confused with.
class SoundSayScreen extends StatefulWidget {
  const SoundSayScreen({super.key, required this.lesson});

  final SoundLesson lesson;

  @override
  State<SoundSayScreen> createState() => _SoundSayScreenState();
}

class _SoundSayScreenState extends State<SoundSayScreen> {
  late final SpeechListener _listener;
  late final Speaker _speaker;
  late final List<SayItem> _items;

  bool? _available;
  int _index = 0;
  bool _listening = false;
  String _heard = '';
  bool _checked = false;
  bool _passed = false;
  int _passes = 0;

  SayItem get _item => _items[_index];

  @override
  void initState() {
    super.initState();
    _listener = context.read<SpeechListener>();
    _speaker = context.read<Speaker>();
    _items = widget.lesson.sayRound();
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
          _passed = SoundCheck.said(_item.word, _heard);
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
    if (_index < _items.length - 1) {
      setState(() {
        _index++;
        _heard = '';
        _checked = false;
        _passed = false;
      });
      return;
    }
    if (!mounted) return;
    final progress = context.read<ProgressController>();
    final before = progress.unlockedModes;
    final earned =
        await progress.recordRound(correct: _passes, total: _items.length);
    final unlocked = GameMode.values
        .where((m) => progress.unlockedModes.contains(m) && !before.contains(m))
        .toList();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => ResultScreen(
          title: widget.lesson.title,
          colors: SoundsScreen.colors,
          correct: _passes,
          total: _items.length,
          earnedXp: earned,
          newlyUnlocked: unlocked,
          onPlayAgain: () => Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(
              builder: (_) => SoundSayScreen(lesson: widget.lesson),
            ),
          ),
        ),
      ),
    );
  }

  String _feedbackText() {
    if (_heard.trim().isEmpty) {
      return "I didn't hear anything. Try again a little closer to the phone.";
    }
    if (_passed) return 'Well done! The phone heard "${_item.word}".';
    final partner = _item.partner;
    if (partner != null && SoundCheck.said(partner, _heard)) {
      return 'The phone heard "$partner", not "${_item.word}". '
          '${widget.lesson.tips.first}';
    }
    return 'The phone heard "$_heard". Listen to the word and try again.';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.lesson.title)),
      body: SafeArea(child: _body(context)),
    );
  }

  Widget _body(BuildContext context) {
    if (_available == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_available == false) return const NoMicMessage();
    final muted = AppTheme.muted(context);
    final color = SoundsScreen.colors.first;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: _index / _items.length,
            minHeight: 8,
            semanticsLabel: 'Progress',
          ),
        ),
        const SizedBox(height: 6),
        Text('${_index + 1} of ${_items.length}',
            style: TextStyle(color: muted, fontSize: 12.5)),
        const SizedBox(height: 24),
        Text('SAY THIS WORD',
            style: TextStyle(
                color: muted,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
                fontSize: 12)),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Text(_item.word,
                  key: const Key('sound-word'),
                  style: const TextStyle(
                      fontSize: 34, fontWeight: FontWeight.w800)),
            ),
            IconButton(
              tooltip: 'Listen to "${_item.word}"',
              onPressed: () => _speaker.speak(_item.word, slow: true),
              icon: const Icon(Icons.volume_up_rounded),
              color: color,
            ),
          ],
        ),
        if (_item.partner != null)
          Text('Not "${_item.partner}"',
              style: TextStyle(color: muted, fontSize: 15)),
        const SizedBox(height: 28),
        Center(
          child: MicButton(
            key: const Key('sound-mic'),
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
                    : 'Tap the microphone and say the word',
            style: TextStyle(color: muted),
          ),
        ),
        if (_checked) ...[
          const SizedBox(height: 14),
          FeedbackBox(
            passed: _passed,
            text: _feedbackText(),
            textKey: const Key('sound-feedback'),
          ),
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
                  key: const Key('sound-say-next'),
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
        const SizedBox(height: 16),
        Text(
          'The phone sometimes guesses the word you meant, so listen to '
          'yourself too.',
          textAlign: TextAlign.center,
          style: TextStyle(color: muted, fontSize: 12.5),
        ),
      ],
    );
  }
}
