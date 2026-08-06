import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../data/question_generator.dart';
import '../models/game_mode.dart';
import '../models/question.dart';
import '../state/progress_controller.dart';
import '../theme/app_theme.dart';
import 'result_screen.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key, required this.mode});

  final GameMode mode;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final List<Question> _questions;
  final TextEditingController _typed = TextEditingController();

  int _index = 0;
  int _correct = 0;
  String? _selected; // chosen multiple-choice option
  bool _answered = false;

  @override
  void initState() {
    super.initState();
    final generator = QuestionGenerator();
    final maxDifficulty =
        context.read<ProgressController>().unlockedDifficulty;
    _questions = generator.buildRound(widget.mode, maxDifficulty: maxDifficulty);
    // Rebuild the bottom bar as the player types so "Check answer" enables.
    _typed.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  Question get _question => _questions[_index];
  bool get _isTyped =>
      widget.mode == GameMode.scramble || widget.mode == GameMode.spelling;

  void _submitChoice(String option) {
    if (_answered) return;
    final isRight = _question.isCorrect(option);
    HapticFeedback.selectionClick();
    setState(() {
      _selected = option;
      _answered = true;
      if (isRight) _correct++;
    });
  }

  void _submitTyped() {
    if (_answered) return;
    final value = _typed.text.trim();
    if (value.isEmpty) return;
    final isRight = _question.isCorrect(value);
    HapticFeedback.selectionClick();
    setState(() {
      _selected = value;
      _answered = true;
      if (isRight) _correct++;
    });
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
    // Round finished.
    final controller = context.read<ProgressController>();
    final earned = await controller.recordRound(
      mode: widget.mode,
      correct: _correct,
      total: _questions.length,
    );
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => ResultScreen(
          mode: widget.mode,
          correct: _correct,
          total: _questions.length,
          earnedXp: earned,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = widget.mode.gradient;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.mode.title),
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
                  child: _QuestionCard(question: _question, colors: colors),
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
            child: LinearProgressIndicator(
              value: total == 0 ? 0 : (index) / total,
              minHeight: 10,
              backgroundColor: color.withOpacity(0.12),
              valueColor: AlwaysStoppedAnimation<Color>(color),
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
  const _QuestionCard({required this.question, required this.colors});

  final Question question;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    final isScramble = question.mode == GameMode.scramble;
    final headline = switch (question.mode) {
      GameMode.scramble => question.scrambled.toUpperCase(),
      GameMode.fillBlank => question.prompt,
      GameMode.spelling => question.prompt,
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
          Text(
            _label(question.mode),
            style: TextStyle(
              color: Colors.white.withOpacity(0.85),
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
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
    Color border = Colors.black12;
    Color bg = Colors.white;
    Color fg = AppTheme.ink;
    IconData? trailing;

    switch (state) {
      case _OptionState.idle:
        break;
      case _OptionState.correct:
        border = AppTheme.correct;
        bg = AppTheme.correct.withOpacity(0.12);
        fg = const Color(0xFF1E7E45);
        trailing = Icons.check_circle_rounded;
      case _OptionState.wrong:
        border = AppTheme.wrong;
        bg = AppTheme.wrong.withOpacity(0.12);
        fg = const Color(0xFFB03A2E);
        trailing = Icons.cancel_rounded;
      case _OptionState.dimmed:
        fg = AppTheme.ink.withOpacity(0.4);
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: border, width: 1.5),
          ),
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
    Color borderColor = Colors.black12;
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
            fillColor: Colors.white,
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
    // Multiple-choice, not yet answered: no button (tap an option).
    return const SizedBox(height: 56);
  }
}
