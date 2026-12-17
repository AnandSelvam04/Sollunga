import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/grammar_lessons.dart';
import '../data/tamil.dart';
import '../models/game_mode.dart';
import '../models/grammar_lesson.dart';
import '../services/speaker.dart';
import '../state/lesson_mistakes.dart';
import '../state/progress_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/tap_to_hear.dart';
import '../widgets/tamil_hint.dart';
import 'result_screen.dart';

const List<Color> _grammarColors = [Color(0xFF3D8BFF), Color(0xFF6D5EF6)];

/// The list of grammar lessons, from beginner to advanced.
class GrammarScreen extends StatelessWidget {
  const GrammarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<ProgressController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Grammar')),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        itemCount: GrammarLessons.all.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, i) {
          final lesson = GrammarLessons.all[i];
          final best = progress.grammarBest(lesson.id);
          final total = lesson.questions.length;
          return Material(
            color: AppTheme.card(context),
            borderRadius: BorderRadius.circular(18),
            child: ListTile(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18)),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              leading: CircleAvatar(
                backgroundColor: _grammarColors.first.withOpacity(0.15),
                child: Text('${i + 1}',
                    style: TextStyle(
                        color: _grammarColors.first,
                        fontWeight: FontWeight.w800)),
              ),
              title: Text(lesson.title,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text('${lesson.levelLabel} · ${lesson.summary}'),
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
                  builder: (_) => GrammarLessonScreen(lesson: lesson),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// One lesson: the rule and examples first, then a practice round.
class GrammarLessonScreen extends StatefulWidget {
  const GrammarLessonScreen({
    super.key,
    required this.lesson,
    this.practiseNow = false,
  });

  final GrammarLesson lesson;

  /// Skip the rules and go straight to the questions, for mixed quizzes.
  final bool practiseNow;

  @override
  State<GrammarLessonScreen> createState() => _GrammarLessonScreenState();
}

class _GrammarLessonScreenState extends State<GrammarLessonScreen> {
  late bool _practising = widget.practiseNow;
  int _index = 0;
  String? _chosen;
  int _correct = 0;
  late List<GrammarQuestion> _questions;

  /// For a review of mistakes: which lesson each question came from.
  final Map<String, String> _from = {};

  @override
  void initState() {
    super.initState();
    _questions = List.of(widget.lesson.questions)..shuffle();
    if (_isMistakeReview) {
      final mistakes = context.read<LessonMistakes?>();
      for (final q in _questions) {
        final from = mistakes?.fromFor(q);
        if (from != null) _from[q.prompt] = from;
      }
    }
  }

  GrammarQuestion get _q => _questions[_index];

  bool get _isMistakeReview =>
      widget.lesson.id == LessonMistakes.reviewLessonId;

  void _choose(String option) {
    if (_chosen != null) return;
    final q = _q;
    final right = option == q.answer;
    setState(() {
      _chosen = option;
      if (right) _correct++;
    });
    // Missed questions come back in Daily Review.
    final mistakes = context.read<LessonMistakes?>();
    mistakes?.record(
      q,
      from: mistakes.fromFor(q) ?? widget.lesson.title,
      correct: right,
    );
  }

  Future<void> _next() async {
    if (_index < _questions.length - 1) {
      setState(() {
        _index++;
        _chosen = null;
      });
      return;
    }
    final progress = context.read<ProgressController>();
    final before = progress.unlockedModes;
    // A review of mistakes gives XP but has no best score of its own.
    final earned = _isMistakeReview
        ? await progress.recordRound(
            correct: _correct, total: _questions.length)
        : await progress.recordGrammar(
            widget.lesson.id,
            correct: _correct,
            total: _questions.length,
          );
    final unlocked = GameMode.values
        .where((m) => progress.unlockedModes.contains(m) && !before.contains(m))
        .toList();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => ResultScreen(
          title: widget.lesson.title,
          colors: _grammarColors,
          correct: _correct,
          total: _questions.length,
          earnedXp: earned,
          newlyUnlocked: unlocked,
          onPlayAgain: () => _playAgain(context),
        ),
      ),
    );
  }

  void _playAgain(BuildContext context) {
    var lesson = widget.lesson;
    if (_isMistakeReview) {
      final mistakes = context.read<LessonMistakes?>();
      if (mistakes == null || mistakes.dueCount == 0) {
        Navigator.of(context).pop();
        return;
      }
      lesson = mistakes.reviewLesson();
    }
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => GrammarLessonScreen(
            lesson: lesson, practiseNow: widget.practiseNow),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.lesson.title)),
      body: SafeArea(
        child: _practising ? _practice(context) : _learn(context),
      ),
    );
  }

  Widget _learn(BuildContext context) {
    final speaker = context.read<Speaker>();
    final lesson = widget.lesson;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        Text('${lesson.levelLabel} · ${lesson.summary}',
            style: TextStyle(color: AppTheme.muted(context))),
        const SizedBox(height: 16),
        for (final rule in lesson.rules)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.check_rounded,
                    size: 20, color: _grammarColors.first),
                const SizedBox(width: 10),
                Expanded(
                    child: Text(rule, style: const TextStyle(fontSize: 15.5))),
              ],
            ),
          ),
        TamilHint(Tamil.lesson(lesson.id), fontSize: 14.5),
        if (lesson.uses.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text('WHERE TO USE IT',
              key: const Key('lesson-uses'),
              style: TextStyle(
                  color: AppTheme.muted(context),
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                  fontSize: 12)),
          const SizedBox(height: 6),
          for (final use in lesson.uses)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.place_outlined,
                      size: 18, color: _grammarColors.first),
                  const SizedBox(width: 10),
                  Expanded(
                      child: Text(use, style: const TextStyle(fontSize: 15))),
                ],
              ),
            ),
        ],
        const SizedBox(height: 12),
        Text('EXAMPLES',
            style: TextStyle(
                color: AppTheme.muted(context),
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
                fontSize: 12)),
        Text('Tap any word to hear it.',
            style: TextStyle(color: AppTheme.muted(context), fontSize: 13)),
        const SizedBox(height: 6),
        for (final example in lesson.examples)
          Row(
            children: [
              Expanded(
                child: TapToHearText(example,
                    style: const TextStyle(
                        fontStyle: FontStyle.italic, fontSize: 15)),
              ),
              IconButton(
                tooltip: 'Listen to "$example"',
                onPressed: () => speaker.speak(example),
                icon: const Icon(Icons.volume_up_rounded),
                color: _grammarColors.first,
              ),
            ],
          ),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: () => setState(() => _practising = true),
          child: Text('Practise (${lesson.questions.length} questions)'),
        ),
      ],
    );
  }

  Widget _practice(BuildContext context) {
    final q = _q;
    final answered = _chosen != null;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        Text('Question ${_index + 1} of ${_questions.length}',
            style: TextStyle(color: AppTheme.muted(context))),
        if (_isMistakeReview)
          Text(
            'From: ${_from[q.prompt] ?? 'a lesson'}',
            key: const Key('mistake-from'),
            style: TextStyle(color: AppTheme.muted(context), fontSize: 13),
          ),
        const SizedBox(height: 14),
        // Once answered, the finished sentence can be heard word by word.
        answered
            ? TapToHearText(q.completed,
                key: const Key('grammar-completed'),
                style:
                    const TextStyle(fontSize: 21, fontWeight: FontWeight.w700))
            : Text(q.prompt,
                style:
                    const TextStyle(fontSize: 21, fontWeight: FontWeight.w700)),
        const SizedBox(height: 18),
        for (final option in q.options)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _OptionTile(
              label: option,
              state: !answered
                  ? _OptionState.idle
                  : option == q.answer
                      ? _OptionState.right
                      : option == _chosen
                          ? _OptionState.wrong
                          : _OptionState.idle,
              onTap: () => _choose(option),
            ),
          ),
        if (answered) ...[
          const SizedBox(height: 6),
          Text(
            '${_chosen == q.answer ? 'Correct!' : 'Not quite.'} ${q.why}',
            key: const Key('grammar-why'),
            style: const TextStyle(fontSize: 15),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _next,
            child: Text(_index < _questions.length - 1 ? 'Next' : 'Finish'),
          ),
        ],
      ],
    );
  }
}

enum _OptionState { idle, right, wrong }

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.label,
    required this.state,
    required this.onTap,
  });

  final String label;
  final _OptionState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = switch (state) {
      _OptionState.right => AppTheme.correct,
      _OptionState.wrong => AppTheme.wrong,
      _OptionState.idle => AppTheme.divider(context),
    };
    return Material(
      color: state == _OptionState.idle
          ? AppTheme.card(context)
          : color.withOpacity(0.14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: color, width: 1.5),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Text(label,
              style:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        ),
      ),
    );
  }
}
