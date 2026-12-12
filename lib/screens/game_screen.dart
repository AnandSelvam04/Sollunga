import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../data/tamil.dart';
import '../models/game_mode.dart';
import '../models/question.dart';
import '../models/word_entry.dart';
import '../services/speaker.dart';
import '../state/progress_controller.dart';
import '../state/srs_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/tamil_hint.dart';
import 'result_screen.dart';

/// Produces a fresh list of questions each time it is called, so replaying a
/// round re-reads the latest spaced-repetition schedule.
typedef RoundBuilder = List<Question> Function();

class GameScreen extends StatefulWidget {
  const GameScreen({
    super.key,
    required this.title,
    required this.colors,
    required this.buildQuestions,
    this.scoringMode,
  });

  final String title;
  final List<Color> colors;
  final RoundBuilder buildQuestions;

  /// Non-null for a single-mode game (tracks its best score); null for review.
  final GameMode? scoringMode;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late List<Question> _questions;
  final TextEditingController _typed = TextEditingController();

  int _index = 0;
  int _correct = 0;
  String? _selected;
  bool _answered = false;

  /// Indices into the current question's [tokens], in the order the player
  /// placed them (sentence-builder mode).
  final List<int> _sentenceOrder = [];

  late final Speaker _speaker;

  @override
  void initState() {
    super.initState();
    _speaker = context.read<Speaker>();
    _questions = widget.buildQuestions();
    _typed.addListener(() => setState(() {}));
    _autoSpeak();
  }

  @override
  void dispose() {
    _speaker.stop();
    _typed.dispose();
    super.dispose();
  }

  void _speak(String text, {bool slow = false}) =>
      _speaker.speak(text, slow: slow);

  /// "Spell It" is a dictation: the word is read aloud as soon as it appears.
  void _autoSpeak() {
    if (_questions.isEmpty) return;
    if (_question.mode == GameMode.spelling) _speak(_question.entry.word);
  }

  Question get _question => _questions[_index];
  bool get _isTyped =>
      _question.mode == GameMode.scramble ||
      _question.mode == GameMode.spelling;
  bool get _isSentence => _question.mode == GameMode.sentence;

  String get _builtSentence =>
      _sentenceOrder.map((i) => _question.tokens[i]).join(' ');

  void _record(bool isRight) {
    HapticFeedback.selectionClick();
    SystemSound.play(SystemSoundType.click);
    context.read<SrsController>().recordResult(
          _question.entry,
          correct: isRight,
        );
    setState(() {
      _answered = true;
      if (isRight) _correct++;
    });
  }

  void _submitChoice(String option) {
    if (_answered) return;
    _selected = option;
    _record(_question.isCorrect(option));
  }

  void _submitTyped() {
    if (_answered) return;
    final value = _typed.text.trim();
    if (value.isEmpty) return;
    _selected = value;
    _record(_question.isCorrect(value));
  }

  void _submitSentence() {
    if (_answered) return;
    if (_sentenceOrder.length != _question.tokens.length) return;
    _record(_question.isCorrect(_builtSentence));
  }

  void _addToken(int index) {
    if (_answered) return;
    setState(() => _sentenceOrder.add(index));
  }

  void _removeTokenAt(int position) {
    if (_answered) return;
    setState(() => _sentenceOrder.removeAt(position));
  }

  Future<void> _next() async {
    if (_index < _questions.length - 1) {
      setState(() {
        _index++;
        _selected = null;
        _answered = false;
        _typed.clear();
        _sentenceOrder.clear();
      });
      _autoSpeak();
      return;
    }
    final progress = context.read<ProgressController>();
    final unlockedBefore = progress.unlockedModes;
    final earned = await progress.recordRound(
      mode: widget.scoringMode,
      correct: _correct,
      total: _questions.length,
    );
    final newlyUnlocked = GameMode.values
        .where((m) =>
            progress.unlockedModes.contains(m) && !unlockedBefore.contains(m))
        .toList();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => ResultScreen(
          title: widget.title,
          colors: widget.colors,
          correct: _correct,
          total: _questions.length,
          earnedXp: earned,
          onPlayAgain: _restart,
          newlyUnlocked: newlyUnlocked,
        ),
      ),
    );
  }

  void _restart() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => GameScreen(
          title: widget.title,
          colors: widget.colors,
          buildQuestions: widget.buildQuestions,
          scoringMode: widget.scoringMode,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.title)),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(32),
            child: Text(
              'No words to practise here yet. Try another topic!',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    final colors = widget.colors;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: Column(
            children: [
              _ProgressRow(
                index: _index,
                total: _questions.length,
                correct: _correct,
                color: colors.first,
              ),
              const SizedBox(height: 20),
              Expanded(
                child: SingleChildScrollView(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    transitionBuilder: (child, animation) => FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0.15, 0),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
                    ),
                    child: Column(
                      key: ValueKey(_index),
                      children: [
                        _QuestionCard(
                          question: _question,
                          colors: colors,
                          onListen: _speak,
                        ),
                        if (_answered) ...[
                          const SizedBox(height: 14),
                          _LearnPanel(entry: _question.entry, onListen: _speak),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (_isSentence)
                _SentenceBuilder(
                  question: _question,
                  order: _sentenceOrder,
                  answered: _answered,
                  isCorrect: _answered && _question.isCorrect(_builtSentence),
                  onAdd: _addToken,
                  onRemoveAt: _removeTokenAt,
                )
              else if (_isTyped)
                _TypedAnswer(
                  controller: _typed,
                  answered: _answered,
                  question: _question,
                  onSubmit: _submitTyped,
                )
              else
                _ChoiceList(
                  question: _question,
                  selected: _selected,
                  answered: _answered,
                  onTap: _submitChoice,
                ),
              const SizedBox(height: 12),
              _BottomBar(
                answered: _answered,
                isLast: _index == _questions.length - 1,
                showCheck: (_isTyped || _isSentence) && !_answered,
                canCheck: _isSentence
                    ? _sentenceOrder.length == _question.tokens.length
                    : _typed.text.trim().isNotEmpty,
                onCheck: _isSentence ? _submitSentence : _submitTyped,
                onNext: _next,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProgressRow extends StatelessWidget {
  const _ProgressRow({
    required this.index,
    required this.total,
    required this.correct,
    required this.color,
  });

  final int index;
  final int total;
  final int correct;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: total == 0 ? 0 : index / total),
              duration: const Duration(milliseconds: 350),
              builder: (context, value, _) => LinearProgressIndicator(
                value: value,
                minHeight: 10,
                backgroundColor: color.withOpacity(0.15),
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          '${index + 1}/$total',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        const SizedBox(width: 12),
        Row(
          children: [
            const Icon(Icons.check_circle_rounded,
                color: AppTheme.correct, size: 18),
            const SizedBox(width: 4),
            Text('$correct',
                style: const TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
      ],
    );
  }
}

typedef ListenCallback = void Function(String text, {bool slow});

class _QuestionCard extends StatelessWidget {
  const _QuestionCard({
    required this.question,
    required this.colors,
    required this.onListen,
  });

  final Question question;
  final List<Color> colors;
  final ListenCallback onListen;

  /// Modes where hearing the word helps without giving the answer away.
  /// (Scramble and fill-in would be solved by listening, so they stay quiet
  /// until the learner has answered.)
  bool get _canListen => switch (question.mode) {
        GameMode.meaning ||
        GameMode.synonym ||
        GameMode.sentence ||
        GameMode.spelling =>
          true,
        GameMode.scramble || GameMode.fillBlank => false,
      };

  @override
  Widget build(BuildContext context) {
    final isScramble = question.mode == GameMode.scramble;
    final headline = switch (question.mode) {
      GameMode.scramble => question.scrambled.toUpperCase(),
      // Never show the target sentence itself — cue with the word instead.
      GameMode.sentence => question.entry.word,
      _ => question.prompt,
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          colors: colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: colors.last.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(question.mode.icon,
                  color: Colors.white.withOpacity(0.9), size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _label(question.mode),
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.85),
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              if (_canListen && question.mode != GameMode.spelling)
                IconButton(
                  tooltip: 'Listen to "${question.entry.word}"',
                  visualDensity: VisualDensity.compact,
                  onPressed: () => onListen(question.entry.word),
                  icon:
                      const Icon(Icons.volume_up_rounded, color: Colors.white),
                ),
            ],
          ),
          const SizedBox(height: 14),
          if (question.mode == GameMode.spelling) ...[
            Row(
              children: [
                _ListenButton(
                  label: 'Listen',
                  icon: Icons.volume_up_rounded,
                  onPressed: () => onListen(question.entry.word),
                ),
                const SizedBox(width: 10),
                _ListenButton(
                  label: 'Slowly',
                  icon: Icons.slow_motion_video_rounded,
                  onPressed: () => onListen(question.entry.word, slow: true),
                ),
              ],
            ),
            const SizedBox(height: 14),
          ],
          Text(
            headline,
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: question.mode == GameMode.fillBlank ? 22 : 30,
              height: 1.25,
              letterSpacing: isScramble ? 4 : 0,
            ),
          ),
          if (question.hint.isNotEmpty) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.lightbulb_outline_rounded,
                      color: Colors.white, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      question.hint,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _label(GameMode mode) {
    switch (mode) {
      case GameMode.meaning:
        return 'WHAT DOES THIS MEAN?';
      case GameMode.synonym:
        return 'PICK A SYNONYM';
      case GameMode.scramble:
        return 'UNSCRAMBLE THE WORD';
      case GameMode.fillBlank:
        return 'FILL IN THE BLANK';
      case GameMode.spelling:
        return 'LISTEN AND SPELL';
      case GameMode.sentence:
        return 'BUILD A SENTENCE';
    }
  }
}

class _ChoiceList extends StatelessWidget {
  const _ChoiceList({
    required this.question,
    required this.selected,
    required this.answered,
    required this.onTap,
  });

  final Question question;
  final String? selected;
  final bool answered;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final option in question.options)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _OptionButton(
              text: option,
              state: _stateFor(option),
              onTap: answered ? null : () => onTap(option),
            ),
          ),
      ],
    );
  }

  _OptionState _stateFor(String option) {
    if (!answered) return _OptionState.idle;
    if (question.isCorrect(option)) return _OptionState.correct;
    if (option == selected) return _OptionState.wrong;
    return _OptionState.dimmed;
  }
}

enum _OptionState { idle, correct, wrong, dimmed }

class _OptionButton extends StatelessWidget {
  const _OptionButton({
    required this.text,
    required this.state,
    required this.onTap,
  });

  final String text;
  final _OptionState state;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final onSurface = Theme.of(context).colorScheme.onSurface;
    Color border = AppTheme.divider(context);
    Color bg = AppTheme.card(context);
    Color fg = onSurface;
    IconData? trailing;

    switch (state) {
      case _OptionState.idle:
        break;
      case _OptionState.correct:
        border = AppTheme.correct;
        bg = AppTheme.correct.withOpacity(0.15);
        fg = AppTheme.correct;
        trailing = Icons.check_circle_rounded;
      case _OptionState.wrong:
        border = AppTheme.wrong;
        bg = AppTheme.wrong.withOpacity(0.15);
        fg = AppTheme.wrong;
        trailing = Icons.cancel_rounded;
      case _OptionState.dimmed:
        fg = onSurface.withOpacity(0.4);
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border, width: 1.5),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    text,
                    style: TextStyle(
                      color: fg,
                      fontSize: 15.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (trailing != null) Icon(trailing, color: border),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TypedAnswer extends StatelessWidget {
  const _TypedAnswer({
    required this.controller,
    required this.answered,
    required this.question,
    required this.onSubmit,
  });

  final TextEditingController controller;
  final bool answered;
  final Question question;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final isRight = answered && question.isCorrect(controller.text);
    Color borderColor = AppTheme.divider(context);
    if (answered) {
      borderColor = isRight ? AppTheme.correct : AppTheme.wrong;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: controller,
          enabled: !answered,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => onSubmit(),
          autocorrect: false,
          enableSuggestions: false,
          textCapitalization: TextCapitalization.none,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.5,
          ),
          decoration: InputDecoration(
            hintText: 'Type your answer',
            filled: true,
            fillColor: AppTheme.card(context),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: borderColor, width: 1.5),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: AppTheme.primary, width: 2),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: borderColor, width: 2),
            ),
          ),
        ),
        if (answered && !isRight) ...[
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.info_outline_rounded,
                  color: AppTheme.wrong, size: 18),
              const SizedBox(width: 6),
              Text(
                'Correct answer: ${question.answer}',
                style: const TextStyle(
                  color: AppTheme.wrong,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.answered,
    required this.isLast,
    required this.showCheck,
    required this.canCheck,
    required this.onCheck,
    required this.onNext,
  });

  final bool answered;
  final bool isLast;
  final bool showCheck;
  final bool canCheck;
  final VoidCallback onCheck;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    if (answered) {
      return FilledButton.icon(
        onPressed: onNext,
        icon: Icon(
            isLast ? Icons.emoji_events_rounded : Icons.arrow_forward_rounded),
        label: Text(isLast ? 'See results' : 'Next question'),
      );
    }
    if (showCheck) {
      return FilledButton.icon(
        onPressed: canCheck ? onCheck : null,
        icon: const Icon(Icons.check_rounded),
        label: const Text('Check answer'),
      );
    }
    // Multiple-choice, not yet answered: tap an option.
    return const SizedBox(height: 56);
  }
}

/// The tap-to-arrange input for the sentence-builder mode. The player taps
/// words from the bank to build a sentence in the answer tray, and taps words
/// in the tray to send them back.
class _SentenceBuilder extends StatelessWidget {
  const _SentenceBuilder({
    required this.question,
    required this.order,
    required this.answered,
    required this.isCorrect,
    required this.onAdd,
    required this.onRemoveAt,
  });

  final Question question;
  final List<int> order;
  final bool answered;
  final bool isCorrect;
  final ValueChanged<int> onAdd;
  final ValueChanged<int> onRemoveAt;

  @override
  Widget build(BuildContext context) {
    final tokens = question.tokens;
    final used = order.toSet();

    Color trayBorder = AppTheme.divider(context);
    if (answered) trayBorder = isCorrect ? AppTheme.correct : AppTheme.wrong;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Answer tray.
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 72),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppTheme.card(context),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: trayBorder, width: 1.5),
          ),
          child: order.isEmpty
              ? Text(
                  'Tap the words below to build a sentence',
                  style: TextStyle(color: AppTheme.muted(context)),
                )
              : Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (var pos = 0; pos < order.length; pos++)
                      _WordChip(
                        label: tokens[order[pos]],
                        filled: true,
                        onTap: answered ? null : () => onRemoveAt(pos),
                      ),
                  ],
                ),
        ),
        if (answered && !isCorrect) ...[
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.info_outline_rounded,
                  color: AppTheme.wrong, size: 18),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Correct: ${question.answer}',
                  style: const TextStyle(
                    color: AppTheme.wrong,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 14),
        // Word bank.
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (var i = 0; i < tokens.length; i++)
              if (!used.contains(i))
                _WordChip(
                  label: tokens[i],
                  filled: false,
                  onTap: answered ? null : () => onAdd(i),
                ),
          ],
        ),
      ],
    );
  }
}

class _WordChip extends StatelessWidget {
  const _WordChip({
    required this.label,
    required this.filled,
    required this.onTap,
  });

  final String label;
  final bool filled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: filled ? AppTheme.primary : scheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Text(
            label,
            style: TextStyle(
              color: filled ? Colors.white : scheme.onSurface,
              fontWeight: FontWeight.w600,
              fontSize: 15.5,
            ),
          ),
        ),
      ),
    );
  }
}

class _ListenButton extends StatelessWidget {
  const _ListenButton({
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton.tonalIcon(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        // The app theme makes filled buttons full width; these sit in a row.
        minimumSize: const Size(0, 44),
        backgroundColor: Colors.white.withOpacity(0.22),
        foregroundColor: Colors.white,
      ),
      icon: Icon(icon),
      label: Text(label),
    );
  }
}

/// Shown after every answer, right or wrong: the word, what it means and the
/// full example sentence, each one tap away from being read aloud. This is
/// the "learning moment" — a quiz alone only tests, this teaches.
class _LearnPanel extends StatelessWidget {
  const _LearnPanel({required this.entry, required this.onListen});

  final WordEntry entry;
  final ListenCallback onListen;

  @override
  Widget build(BuildContext context) {
    final muted = AppTheme.muted(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 12, 8, 14),
      decoration: BoxDecoration(
        color: AppTheme.card(context),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.divider(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: entry.word,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 18,
                        ),
                      ),
                      TextSpan(
                        text: '  ${entry.kind.label} · ${entry.levelLabel}',
                        style: TextStyle(color: muted, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Listen to "${entry.word}"',
                onPressed: () => onListen(entry.word),
                icon: const Icon(Icons.volume_up_rounded),
                color: AppTheme.primary,
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: Text(entry.meaning, style: const TextStyle(fontSize: 14.5)),
          ),
          TamilHint(Tamil.word(entry.word)),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(
                    entry.completedExample,
                    style: TextStyle(
                      color: muted,
                      fontStyle: FontStyle.italic,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Listen to the example sentence',
                onPressed: () => onListen(entry.completedExample),
                icon: const Icon(Icons.record_voice_over_rounded),
                color: AppTheme.primary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
