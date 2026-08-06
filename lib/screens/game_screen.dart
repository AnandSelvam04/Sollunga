import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/game_mode.dart';
import '../models/question.dart';
import '../state/progress_controller.dart';
import '../state/srs_controller.dart';
import '../theme/app_theme.dart';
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

  @override
  void initState() {
    super.initState();
    _questions = widget.buildQuestions();
    _typed.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  Question get _question => _questions[_index];
  bool get _isTyped =>
      _question.mode == GameMode.scramble ||
      _question.mode == GameMode.spelling;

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

  Future<void> _next() async {
    if (_index < _questions.length - 1) {
      setState(() {
        _index++;
        _selected = null;
        _answered = false;
        _typed.clear();
      });
      return;
    }
    final earned = await context.read<ProgressController>().recordRound(
          mode: widget.scoringMode,
          correct: _correct,
          total: _questions.length,
        );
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
                    child: _QuestionCard(
                      key: ValueKey(_index),
                      question: _question,
                      colors: colors,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (_isTyped)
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
                isTyped: _isTyped,
                onSubmit: _submitTyped,
                onNext: _next,
                canSubmit: _typed.text.trim().isNotEmpty,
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

class _QuestionCard extends StatelessWidget {
  const _QuestionCard({
    super.key,
    required this.question,
    required this.colors,
  });

  final Question question;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    final isScramble = question.mode == GameMode.scramble;
    final headline = switch (question.mode) {
      GameMode.scramble => question.scrambled.toUpperCase(),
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
              Text(
                _label(question.mode),
                style: TextStyle(
                  color: Colors.white.withOpacity(0.85),
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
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
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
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
        return 'SPELL THE WORD';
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
            padding:
                const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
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
              borderSide:
                  const BorderSide(color: AppTheme.primary, width: 2),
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
    required this.isTyped,
    required this.onSubmit,
    required this.onNext,
    required this.canSubmit,
  });

  final bool answered;
  final bool isLast;
  final bool isTyped;
  final VoidCallback onSubmit;
  final VoidCallback onNext;
  final bool canSubmit;

  @override
  Widget build(BuildContext context) {
    if (isTyped && !answered) {
      return FilledButton.icon(
        onPressed: canSubmit ? onSubmit : null,
        icon: const Icon(Icons.check_rounded),
        label: const Text('Check answer'),
      );
    }
    if (answered) {
      return FilledButton.icon(
        onPressed: onNext,
        icon: Icon(isLast
            ? Icons.emoji_events_rounded
            : Icons.arrow_forward_rounded),
        label: Text(isLast ? 'See results' : 'Next question'),
      );
    }
    return const SizedBox(height: 56);
  }
}
