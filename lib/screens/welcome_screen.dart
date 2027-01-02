import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/learning_goal.dart';
import '../data/level_test.dart';
import '../data/scenes.dart';
import '../services/progress_backup.dart';
import '../theme/app_theme.dart';
import '../widgets/app_loading.dart';
import 'backup_screen.dart';
import 'home_screen.dart';
import 'level_screen.dart';

/// What the app opens on: the welcome for someone new, or the home page.
///
/// People who already have progress, from an earlier version or a restored
/// backup, go straight to the home page and never see the welcome.
class WelcomeGate extends StatefulWidget {
  const WelcomeGate({super.key});

  /// True once the welcome is finished, false once it has started.
  static const String doneKey = 'welcome_done';

  /// Whether [prefs] belongs to someone who should see the welcome.
  static bool isNeeded(SharedPreferences prefs) {
    final done = prefs.getBool(doneKey);
    if (done != null) return !done;
    return !hasProgress(prefs);
  }

  static bool hasProgress(SharedPreferences prefs) =>
      prefs.getKeys().any(ProgressBackup.isProgressKey);

  @override
  State<WelcomeGate> createState() => _WelcomeGateState();
}

class _WelcomeGateState extends State<WelcomeGate> {
  SharedPreferences? _prefs;
  bool _needed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final needed = WelcomeGate.isNeeded(prefs);
    // Saved before anything else, so someone who closes the app halfway
    // comes back to the welcome, and someone with progress never sees it.
    await prefs.setBool(WelcomeGate.doneKey, !needed);
    if (!mounted) return;
    setState(() {
      _prefs = prefs;
      _needed = needed;
    });
  }

  Future<void> _done() async {
    await _prefs!.setBool(WelcomeGate.doneKey, true);
    if (mounted) setState(() => _needed = false);
  }

  @override
  Widget build(BuildContext context) {
    final prefs = _prefs;
    if (prefs == null) return const AppLoading();
    if (_needed) return WelcomeScreen(prefs: prefs, onDone: _done);
    return const HomeScreen();
  }
}

enum _Step { goal, check, ready }

/// The first thing someone new sees: they pick why they want to speak
/// English, take the level check, and start at the right place.
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key, required this.prefs, required this.onDone});

  final SharedPreferences prefs;
  final VoidCallback onDone;

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  late LearningGoal? _goal = SavedGoal.read(widget.prefs);
  late _Step _step = _goal == null
      ? _Step.goal
      : LevelTest.placed(widget.prefs) == null
          ? _Step.check
          : _Step.ready;

  Future<void> _pick(LearningGoal goal) async {
    await SavedGoal.save(widget.prefs, goal);
    if (!mounted) return;
    setState(() {
      _goal = goal;
      _step = LevelTest.placed(widget.prefs) == null
          ? _Step.check
          : _Step.ready;
    });
  }

  Future<void> _takeCheck() async {
    await Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => LevelTestScreen.check()));
    // Leaving the check halfway comes back here to try again.
    if (mounted && LevelTest.placed(widget.prefs) != null) {
      setState(() => _step = _Step.ready);
    }
  }

  Future<void> _startAtBeginner() async {
    await LevelTest.savePlaced(widget.prefs, 1);
    if (mounted) setState(() => _step = _Step.ready);
  }

  Future<void> _restore() async {
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const BackupScreen()));
    if (!mounted) return;
    // A goal or level picked here isn't a restored backup; XP is.
    if ((widget.prefs.getInt('xp') ?? 0) > 0) widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // Back from a later step goes to the goals, then leaves the app.
      canPop: _step == _Step.goal,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _step = _Step.goal);
      },
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: ListView(
                key: ValueKey(_step),
                padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
                children: switch (_step) {
                  _Step.goal => _goals(context),
                  _Step.check => _check(context),
                  _Step.ready => _ready(context),
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _title(String text, {Key? key}) => Text(text,
      key: key,
      style: const TextStyle(
          fontSize: 26, height: 1.25, fontWeight: FontWeight.w800));

  Widget _tamil(BuildContext context, String text) => Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Text(text,
            style: TextStyle(
                color: AppTheme.muted(context), fontSize: 15.5, height: 1.45)),
      );

  List<Widget> _goals(BuildContext context) {
    return [
      Align(
        alignment: Alignment.centerLeft,
        child: ExcludeSemantics(
          child: Container(
            height: 64,
            width: 64,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                  colors: [AppTheme.primary, AppTheme.accent]),
              borderRadius: BorderRadius.circular(AppTheme.radius),
            ),
            child: const Icon(Icons.auto_awesome_rounded,
                color: Colors.white, size: 32),
          ),
        ),
      ),
      const SizedBox(height: 20),
      _title('Welcome to Sollunga!', key: const Key('welcome-title')),
      _tamil(context, 'Sollunga-வுக்கு வரவேற்கிறோம்!'),
      const SizedBox(height: 20),
      const Text('What do you want English for?',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
      _tamil(context, 'உங்களுக்கு ஆங்கிலம் எதற்கு வேண்டும்?'),
      const SizedBox(height: 14),
      for (final goal in LearningGoal.values)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: GoalTile(
              goal: goal, selected: goal == _goal, onTap: () => _pick(goal)),
        ),
      const SizedBox(height: 6),
      TextButton(
        key: const Key('welcome-restore'),
        onPressed: _restore,
        child: const Text('I have a backup from another phone'),
      ),
    ];
  }

  List<Widget> _check(BuildContext context) {
    final count = LevelTest.checkPerLevel * LevelTest.names.length;
    return [
      const Icon(Icons.explore_rounded, size: 64, color: Color(0xFFF59E0B)),
      const SizedBox(height: 20),
      _title("Let's find where you should start",
          key: const Key('welcome-check')),
      _tamil(context, 'நீங்கள் எங்கிருந்து தொடங்க வேண்டும் என்று பார்க்கலாம்.'),
      const SizedBox(height: 16),
      Text(
        'Answer $count short questions. They get harder, so a few wrong '
        'answers are fine.',
        style: const TextStyle(fontSize: 16, height: 1.4),
      ),
      _tamil(
          context,
          '$count சிறிய கேள்விகள். போகப் போகக் கடினமாகும், எனவே சில '
          'தவறானாலும் பரவாயில்லை.'),
      const SizedBox(height: 28),
      FilledButton(
        key: const Key('welcome-take-check'),
        onPressed: _takeCheck,
        child: const Text('Take the level check'),
      ),
      const SizedBox(height: 10),
      OutlinedButton(
        key: const Key('welcome-beginner'),
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(56),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        ),
        onPressed: _startAtBeginner,
        child: const Text(
          "I'm new to English. Start from the beginning\n"
          'எனக்கு ஆங்கிலம் புதிது. முதலிலிருந்து தொடங்குகிறேன்',
          textAlign: TextAlign.center,
        ),
      ),
      const SizedBox(height: 10),
      TextButton(
        key: const Key('welcome-back'),
        onPressed: () => setState(() => _step = _Step.goal),
        child: const Text('Change my goal'),
      ),
    ];
  }

  List<Widget> _ready(BuildContext context) {
    final level = LevelTest.placed(widget.prefs) ?? 1;
    final goal = _goal ?? LearningGoal.daily;
    final scenes = Scenes.forGoal(goal);
    // One they can manage now, where the goal has one.
    final first = scenes.where((s) => s.level <= level).firstOrNull ??
        scenes.firstOrNull;
    Widget line(IconData icon, String text) => Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: AppTheme.primary),
              const SizedBox(width: 14),
              Expanded(
                child: Text(text,
                    style: const TextStyle(fontSize: 16, height: 1.4)),
              ),
            ],
          ),
        );
    return [
      const Icon(Icons.flag_rounded, size: 64, color: AppTheme.accent),
      const SizedBox(height: 20),
      _title("You're ready. Start with ${LevelTest.names[level]}",
          key: const Key('welcome-ready')),
      _tamil(context, 'நீங்கள் தயார். ஒவ்வொரு நாளும் சில நிமிடங்கள் போதும்.'),
      const SizedBox(height: 22),
      line(Icons.route_rounded,
          "Today's path gives you a few short steps each day, at your level."),
      if (first != null)
        line(
            Icons.forum_rounded,
            'For "${goal.title}", try the conversation '
            '"${first.title}". You answer in your own words.'),
      line(Icons.explore_rounded,
          'You can change your goal or level any time in Practice, under '
          'Your level.'),
      const SizedBox(height: 14),
      FilledButton(
        key: const Key('welcome-start'),
        onPressed: widget.onDone,
        child: const Text('Start learning'),
      ),
    ];
  }
}

/// One goal to pick, in English and Tamil.
class GoalTile extends StatelessWidget {
  const GoalTile({
    super.key,
    required this.goal,
    required this.selected,
    required this.onTap,
  });

  final LearningGoal goal;
  final bool selected;
  final VoidCallback onTap;

  static IconData iconFor(LearningGoal goal) => switch (goal) {
        LearningGoal.daily => Icons.storefront_rounded,
        LearningGoal.work => Icons.work_rounded,
        LearningGoal.interview => Icons.badge_rounded,
        LearningGoal.basics => Icons.stairs_rounded,
      };

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.card(context),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radius),
        side: BorderSide(
            color: selected ? AppTheme.primary : AppTheme.divider(context),
            width: selected ? 2 : 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        key: Key('goal-${goal.name}'),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: AppTheme.primary.withOpacity(0.14),
          child: Icon(iconFor(goal), color: AppTheme.primary),
        ),
        title: Text(goal.title,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
        subtitle: Text('${goal.tamil}\n${goal.example}'),
        isThreeLine: true,
        trailing: selected
            ? const Icon(Icons.check_circle_rounded, color: AppTheme.primary)
            : null,
        onTap: onTap,
      ),
    );
  }
}
