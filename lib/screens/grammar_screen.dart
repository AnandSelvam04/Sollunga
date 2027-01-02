import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/claude_message.dart';
import '../data/grammar_lessons.dart';
import '../data/tamil.dart';
import '../models/game_mode.dart';
import '../models/grammar_lesson.dart';
import '../services/speaker.dart';
import '../state/lesson_mistakes.dart';
import '../state/progress_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/lesson_book.dart';
import '../widgets/tap_to_hear.dart';
import '../widgets/tamil_hint.dart';
import 'claude_screen.dart';
import 'result_screen.dart';

const List<Color> _grammarColors = [Color(0xFF3D8BFF), Color(0xFF6D5EF6)];

/// The list of grammar lessons, from beginner to advanced.
class GrammarScreen extends StatelessWidget {
  const GrammarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<ProgressController>();
    final lessons = GrammarLessons.all;
    final done = lessons
        .where(
            (l) => lessonDone(progress.grammarBest(l.id), l.questions.length))
        .length;
    return Scaffold(
      appBar: AppBar(title: const Text('Grammar')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          LessonProgressHeader(
              done: done, total: lessons.length, color: _grammarColors.first),
          const SizedBox(height: 12),
          for (var i = 0; i < lessons.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: LessonTile(
                lesson: lessons[i],
                number: i + 1,
                best: progress.grammarBest(lessons[i].id),
                color: _grammarColors.first,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => GrammarLessonScreen(lesson: lessons[i]),
                  ),
                ),
              ),
            ),
        ],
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

  /// For a writing lesson: what the learner wrote, and whether the model
  /// answer is showing.
  final TextEditingController _writing = TextEditingController();
  bool _showModel = false;

  @override
  void dispose() {
    _writing.dispose();
    super.dispose();
  }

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
    // Reading questions need their text, so they don't go to the review.
    if (widget.lesson.isReading) return;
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
      // The practice button stays at the bottom while the learner reads.
      bottomNavigationBar: _practising
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: FilledButton(
                  key: const Key('lesson-practise'),
                  onPressed: () => setState(() => _practising = true),
                  child: Text(
                      'Practise (${widget.lesson.questions.length} questions)'),
                ),
              ),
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
        if (lesson.isReading) ..._passage(context, lesson, speaker),
        _Panel(
          title: lesson.isReading || lesson.isWriting ? 'TIPS' : 'THE RULE',
          children: [
            for (final rule in lesson.rules)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Icon(Icons.check_circle_rounded,
                          size: 18, color: _grammarColors.first),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                        child: Text(rule,
                            style:
                                const TextStyle(fontSize: 15.5, height: 1.4))),
                  ],
                ),
              ),
          ],
        ),
        TamilHint(Tamil.lesson(lesson.id), fontSize: 14.5),
        if (lesson.uses.isNotEmpty) ...[
          const SizedBox(height: 14),
          _Panel(
            title: 'WHERE TO USE IT',
            titleKey: const Key('lesson-uses'),
            children: [
              for (final use in lesson.uses)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Icon(Icons.place_rounded,
                            size: 18, color: AppTheme.accent),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                          child: Text(use,
                              style:
                                  const TextStyle(fontSize: 15, height: 1.4))),
                    ],
                  ),
                ),
            ],
          ),
        ],
        const SizedBox(height: 18),
        Text('EXAMPLES',
            style: TextStyle(
                color: AppTheme.muted(context),
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
                fontSize: 12)),
        Text('Tap any word to hear it.',
            style: TextStyle(color: AppTheme.muted(context), fontSize: 13)),
        const SizedBox(height: 8),
        for (final example in lesson.examples)
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.fromLTRB(14, 6, 4, 6),
            decoration: BoxDecoration(
              color: _grammarColors.first.withOpacity(0.07),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TapToHearText(example,
                      style: const TextStyle(
                          fontSize: 17, fontWeight: FontWeight.w500)),
                ),
                IconButton(
                  tooltip: 'Listen to "$example"',
                  onPressed: () => speaker.speak(example),
                  icon: const Icon(Icons.volume_up_rounded),
                  color: _grammarColors.first,
                ),
              ],
            ),
          ),
        if (lesson.isWriting) ..._writingTask(context, lesson, speaker),
        const SizedBox(height: 16),
        ClaudeButton(topic: ClaudeTopic.lesson(lesson)),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _heading(BuildContext context, String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text,
            style: TextStyle(
                color: AppTheme.muted(context),
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
                fontSize: 12)),
      );

  /// The text of a reading lesson, with a button that reads it aloud.
  List<Widget> _passage(
      BuildContext context, GrammarLesson lesson, Speaker speaker) {
    return [
      Row(
        children: [
          Expanded(child: _heading(context, 'READ')),
          TextButton.icon(
            key: const Key('reading-listen'),
            onPressed: () => speaker.speak(lesson.passage.join(' ')),
            icon: const Icon(Icons.volume_up_rounded),
            label: const Text('Listen'),
          ),
        ],
      ),
      Container(
        key: const Key('reading-passage'),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.card(context),
          borderRadius: BorderRadius.circular(AppTheme.radius),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final p in lesson.passage)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: TapToHearText(p,
                    style: const TextStyle(fontSize: 16, height: 1.45)),
              ),
          ],
        ),
      ),
      const SizedBox(height: 18),
    ];
  }

  /// The writing task: a box to write in, then the model answer and a
  /// checklist made from the tips, to compare.
  List<Widget> _writingTask(
      BuildContext context, GrammarLesson lesson, Speaker speaker) {
    return [
      const SizedBox(height: 16),
      _heading(context, 'YOUR TURN'),
      Text(lesson.task!, style: const TextStyle(fontSize: 15.5)),
      const SizedBox(height: 10),
      TextField(
        key: const Key('writing-box'),
        controller: _writing,
        minLines: 4,
        maxLines: 10,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(
          hintText: 'Write your answer here',
          border: OutlineInputBorder(),
        ),
      ),
      const SizedBox(height: 10),
      if (!_showModel)
        OutlinedButton(
          key: const Key('writing-show-model'),
          onPressed: () => setState(() => _showModel = true),
          child: const Text('Compare with a model answer'),
        )
      else ...[
        Row(
          children: [
            Expanded(child: _heading(context, 'MODEL ANSWER')),
            IconButton(
              tooltip: 'Listen to the model answer',
              onPressed: () => speaker.speak(lesson.model ?? ''),
              icon: const Icon(Icons.volume_up_rounded),
              color: _grammarColors.first,
            ),
          ],
        ),
        Container(
          key: const Key('writing-model'),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _grammarColors.first.withOpacity(0.08),
            borderRadius: BorderRadius.circular(AppTheme.radius),
          ),
          child: Text(lesson.model ?? '',
              style: const TextStyle(fontSize: 15, height: 1.45)),
        ),
        const SizedBox(height: 10),
        Text(
            'Check yours: did you follow each tip above? Change anything '
            'you missed, then practise.',
            style: TextStyle(color: AppTheme.muted(context))),
      ],
    ];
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
        if (widget.lesson.isReading)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: ExpansionTile(
              key: const Key('reading-again'),
              tilePadding: EdgeInsets.zero,
              title: const Text('Read the text again'),
              children: [
                for (final p in widget.lesson.passage)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(p, style: const TextStyle(height: 1.4)),
                    ),
                  ),
              ],
            ),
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

/// A soft card with a small heading, used for a lesson's rules and where
/// to use them.
class _Panel extends StatelessWidget {
  const _Panel({required this.title, required this.children, this.titleKey});

  final String title;
  final Key? titleKey;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
      decoration: BoxDecoration(
        color: AppTheme.card(context),
        borderRadius: BorderRadius.circular(AppTheme.radius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              key: titleKey,
              style: TextStyle(
                  color: AppTheme.muted(context),
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                  fontSize: 12)),
          const SizedBox(height: 10),
          ...children,
        ],
      ),
    );
  }
}
