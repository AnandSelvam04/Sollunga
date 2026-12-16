import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/game_mode.dart';
import '../models/question.dart';
import '../services/speaker.dart';
import '../state/progress_controller.dart';
import '../state/srs_controller.dart';
import '../widgets/game/bottom_bar.dart';
import '../widgets/game/choice_list.dart';
import '../widgets/game/learn_panel.dart';
import '../widgets/game/progress_row.dart';
import '../widgets/game/question_card.dart';
import '../widgets/game/sentence_builder.dart';
import '../widgets/game/typed_answer.dart';
import 'result_screen.dart';

/// Produces a fresh list of questions each time it is called, so replaying a
/// round re-reads the latest spaced-repetition schedule.
typedef RoundBuilder = List<Question> Function();

/// One round of a word game: a question at a time, with the right answer,
/// the meaning and an example shown after each one, then the results.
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
              GameProgressRow(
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
                        QuestionCard(
                          question: _question,
                          colors: colors,
                          onListen: _speak,
                        ),
                        if (_answered) ...[
                          const SizedBox(height: 14),
                          LearnPanel(entry: _question.entry, onListen: _speak),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (_isSentence)
                SentenceBuilder(
                  question: _question,
                  order: _sentenceOrder,
                  answered: _answered,
                  isCorrect: _answered && _question.isCorrect(_builtSentence),
                  onAdd: _addToken,
                  onRemoveAt: _removeTokenAt,
                )
              else if (_isTyped)
                TypedAnswer(
                  controller: _typed,
                  answered: _answered,
                  question: _question,
                  onSubmit: _submitTyped,
                )
              else
                ChoiceList(
                  question: _question,
                  selected: _selected,
                  answered: _answered,
                  onTap: _submitChoice,
                ),
              const SizedBox(height: 12),
              GameBottomBar(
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
