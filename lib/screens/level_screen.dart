import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/learning_goal.dart';
import '../data/level_test.dart';
import '../state/lesson_mistakes.dart';
import '../state/progress_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/mic_button.dart';
import 'welcome_screen.dart';

/// Your level: a level check that suggests where to start, and a test at
/// the end of each level.
class LevelScreen extends StatefulWidget {
  const LevelScreen({super.key});

  static const List<Color> colors = [Color(0xFFF59E0B), Color(0xFFEF4444)];

  @override
  State<LevelScreen> createState() => _LevelScreenState();
}

class _LevelScreenState extends State<LevelScreen> {
  SharedPreferences? _prefs;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) setState(() => _prefs = prefs);
  }

  Future<void> _open(Widget screen) async {
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => screen));
    await _load();
  }

  /// Lets the learner pick or change their goal. It counts from the next
  /// day's path, and puts its conversations first straight away.
  Future<void> _pickGoal(BuildContext context, SharedPreferences prefs) async {
    final goal = await showModalBottomSheet<LearningGoal>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          children: [
            const Text('What do you want English for?',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            for (final g in LearningGoal.values)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: GoalTile(
                  goal: g,
                  selected: g == SavedGoal.read(prefs),
                  onTap: () => Navigator.of(sheet).pop(g),
                ),
              ),
          ],
        ),
      ),
    );
    if (goal == null) return;
    await SavedGoal.save(prefs, goal);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final prefs = _prefs;
    return Scaffold(
      appBar: AppBar(title: const Text('Your level')),
      body: prefs == null
          ? const Center(child: CircularProgressIndicator())
          : _body(context, prefs),
    );
  }

  Widget _body(BuildContext context, SharedPreferences prefs) {
    final muted = AppTheme.muted(context);
    final placed = LevelTest.placed(prefs);
    final highest = LevelTest.highestPassed(prefs);
    final checkCount = LevelTest.checkPerLevel * LevelTest.names.length;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        Text(
          highest == 0
              ? 'No level test passed yet'
              : 'You passed ${LevelTest.names[highest]}',
          key: const Key('level-highest'),
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        Text(
          placed == null
              ? 'Take the level check to find out where to start.'
              : 'The level check suggests starting with '
                  '${LevelTest.names[placed]} lessons.',
          key: const Key('level-placed'),
          style: TextStyle(color: muted, fontSize: 15),
        ),
        const SizedBox(height: 18),
        FilledButton.icon(
          key: const Key('level-check'),
          onPressed: () => _open(LevelTestScreen.check()),
          icon: const Icon(Icons.explore_rounded),
          label: Text(placed == null
              ? 'Take the level check ($checkCount questions)'
              : 'Take the level check again'),
        ),
        const SizedBox(height: 12),
        Material(
          color: AppTheme.card(context),
          borderRadius: BorderRadius.circular(AppTheme.radius),
          child: ListTile(
            key: const Key('level-goal'),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppTheme.radius)),
            leading: const Icon(Icons.flag_circle_rounded,
                color: AppTheme.primary),
            title: const Text('My goal',
                style: TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text(SavedGoal.read(prefs)?.title ??
                'Pick why you want to speak English'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => _pickGoal(context, prefs),
          ),
        ),
        const SizedBox(height: 24),
        Text('END-OF-LEVEL TESTS',
            style: TextStyle(
                color: muted,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
                fontSize: 12)),
        const SizedBox(height: 4),
        Text(
          'When you have finished a level\'s lessons, take its test. '
          'Get ${LevelTest.testPassMark} of ${LevelTest.testSize} right to pass.',
          style: TextStyle(color: muted),
        ),
        const SizedBox(height: 10),
        for (final entry in LevelTest.names.entries)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Material(
              color: AppTheme.card(context),
              borderRadius: BorderRadius.circular(AppTheme.radius),
              child: ListTile(
                key: Key('level-test-${entry.key}'),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radius)),
                leading: Icon(
                  LevelTest.hasPassed(prefs, entry.key)
                      ? Icons.verified_rounded
                      : Icons.flag_rounded,
                  color: LevelTest.hasPassed(prefs, entry.key)
                      ? AppTheme.correct
                      : LevelScreen.colors.first,
                ),
                title: Text('${entry.value} test',
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text(LevelTest.hasPassed(prefs, entry.key)
                    ? 'Passed'
                    : '${LevelTest.testSize} questions from '
                        '${entry.value.toLowerCase()} lessons'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => _open(LevelTestScreen.level(entry.key)),
              ),
            ),
          ),
      ],
    );
  }
}

/// Runs the level check or one end-of-level test, then shows the result.
class LevelTestScreen extends StatefulWidget {
  const LevelTestScreen({super.key, required this.questions, this.level});

  /// The level check: questions from every level.
  factory LevelTestScreen.check({List<LevelQuestion>? questions}) =>
      LevelTestScreen(questions: questions ?? LevelTest.check());

  /// The end-of-level test for [level].
  factory LevelTestScreen.level(int level, {List<LevelQuestion>? questions}) =>
      LevelTestScreen(
          questions: questions ?? LevelTest.levelTest(level), level: level);

  final List<LevelQuestion> questions;

  /// The level being tested, or null for the level check.
  final int? level;

  @override
  State<LevelTestScreen> createState() => _LevelTestScreenState();
}

class _LevelTestScreenState extends State<LevelTestScreen> {
  int _index = 0;
  String? _chosen;
  final Map<int, int> _correctByLevel = {};
  bool _finished = false;
  int? _placed;

  LevelQuestion get _q => widget.questions[_index];
  int get _correct => _correctByLevel.values.fold(0, (a, b) => a + b);
  bool get _isCheck => widget.level == null;

  void _choose(String option) {
    if (_chosen != null) return;
    final right = option == _q.question.answer;
    setState(() {
      _chosen = option;
      if (right) {
        _correctByLevel[_q.level] = (_correctByLevel[_q.level] ?? 0) + 1;
      }
    });
    // Missed questions come back in Daily Review, like lesson mistakes.
    final mistakes = context.read<LessonMistakes?>();
    mistakes?.record(
      _q.question,
      from: mistakes.fromFor(_q.question) ?? _q.lesson.title,
      correct: right,
    );
  }

  Future<void> _next() async {
    if (_index < widget.questions.length - 1) {
      setState(() {
        _index++;
        _chosen = null;
      });
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    if (_isCheck) {
      _placed = LevelTest.placement(_correctByLevel);
      await LevelTest.savePlaced(prefs, _placed!);
    } else if (LevelTest.passed(_correct)) {
      await LevelTest.savePassed(prefs, widget.level!);
    }
    if (!mounted) return;
    await context
        .read<ProgressController>()
        .recordRound(correct: _correct, total: widget.questions.length);
    if (mounted) setState(() => _finished = true);
  }

  @override
  Widget build(BuildContext context) {
    final title =
        _isCheck ? 'Level check' : '${LevelTest.names[widget.level]} test';
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
          child: widget.questions.isEmpty
              ? const Center(child: Text('No questions here yet.'))
              : _finished
                  ? _result(context)
                  : _question(context)),
    );
  }

  Widget _question(BuildContext context) {
    final muted = AppTheme.muted(context);
    final q = _q.question;
    final answered = _chosen != null;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: _index / widget.questions.length,
            minHeight: 8,
            semanticsLabel: 'Progress',
          ),
        ),
        const SizedBox(height: 6),
        Text(
            'Question ${_index + 1} of ${widget.questions.length} · '
            '${LevelTest.names[_q.level]}',
            style: TextStyle(color: muted, fontSize: 12.5)),
        const SizedBox(height: 16),
        Text(q.prompt,
            key: const Key('level-prompt'),
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600)),
        const SizedBox(height: 16),
        for (var i = 0; i < q.options.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: OutlinedButton(
              key: Key('level-option-$i'),
              style: OutlinedButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                alignment: Alignment.centerLeft,
                backgroundColor: !answered
                    ? null
                    : q.options[i] == q.answer
                        ? AppTheme.correct.withOpacity(0.15)
                        : q.options[i] == _chosen
                            ? AppTheme.wrong.withOpacity(0.15)
                            : null,
              ),
              onPressed: answered ? null : () => _choose(q.options[i]),
              child: Text(q.options[i], style: const TextStyle(fontSize: 16)),
            ),
          ),
        if (answered) ...[
          const SizedBox(height: 6),
          FeedbackBox(
            passed: _chosen == q.answer,
            text:
                '${_chosen == q.answer ? 'Right.' : 'The answer is "${q.answer}".'} '
                '${q.why} (From: ${_q.lesson.title})',
          ),
          const SizedBox(height: 14),
          FilledButton(
            key: const Key('level-next'),
            onPressed: _next,
            child: Text(_index == widget.questions.length - 1
                ? 'See my result'
                : 'Next'),
          ),
        ],
      ],
    );
  }

  Widget _result(BuildContext context) {
    final muted = AppTheme.muted(context);
    final total = widget.questions.length;
    final String headline;
    final String detail;
    if (_isCheck) {
      final placed = _placed ?? 1;
      headline = 'Start with ${LevelTest.names[placed]}';
      detail = placed == 3 &&
              (_correctByLevel[3] ?? 0) >= LevelTest.checkPassMark
          ? 'You know most of the course already. Try the Advanced lessons '
              'and the end-of-level tests.'
          : 'Begin with the ${LevelTest.names[placed]!.toLowerCase()} lessons '
              'in Grammar, Verbs and Connecting words.';
    } else if (LevelTest.passed(_correct)) {
      headline = 'You passed ${LevelTest.names[widget.level]}!';
      detail = widget.level! < 3
          ? 'Move on to the ${LevelTest.names[widget.level! + 1]!.toLowerCase()} '
              'lessons next.'
          : 'You have finished the whole course. Well done!';
    } else {
      headline = 'Not passed yet';
      detail = 'You need ${LevelTest.testPassMark} of $total. Go over the '
          'lessons named in the answers you missed, then try again. '
          'The questions you missed will come back in Daily Review.';
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
      children: [
        Text(headline,
            key: const Key('level-result'),
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        Text('$_correct of $total right',
            key: const Key('level-score'),
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Text(detail, style: TextStyle(color: muted, fontSize: 15.5)),
        if (_isCheck) ...[
          const SizedBox(height: 16),
          for (final entry in LevelTest.names.entries)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                  '${entry.value}: ${_correctByLevel[entry.key] ?? 0} of '
                  '${widget.questions.where((q) => q.level == entry.key).length}'),
            ),
        ],
        const SizedBox(height: 24),
        FilledButton(
          key: const Key('level-done'),
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Done'),
        ),
      ],
    );
  }
}
