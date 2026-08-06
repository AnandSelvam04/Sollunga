import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/game_mode.dart';
import '../state/progress_controller.dart';
import '../theme/app_theme.dart';
import 'game_screen.dart';

class ResultScreen extends StatefulWidget {
  const ResultScreen({
    super.key,
    required this.mode,
    required this.correct,
    required this.total,
    required this.earnedXp,
  });

  final GameMode mode;
  final int correct;
  final int total;
  final int earnedXp;

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  late final ConfettiController _confetti;

  bool get _perfect => widget.correct == widget.total && widget.total > 0;

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(seconds: 2));
    if (widget.correct >= (widget.total / 2).ceil()) {
      _confetti.play();
    }
  }

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<ProgressController>();
    final pct = widget.total == 0 ? 0.0 : widget.correct / widget.total;
    final colors = widget.mode.gradient;

    return Scaffold(
      body: Stack(
        alignment: Alignment.topCenter,
        children: [
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Spacer(),
                  _Medal(pct: pct, colors: colors),
                  const SizedBox(height: 24),
                  Text(
                    _title(pct),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.displaySmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _subtitle(pct),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppTheme.ink.withOpacity(0.6),
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 28),
                  Row(
                    children: [
                      Expanded(
                        child: _ResultStat(
                          icon: Icons.check_circle_rounded,
                          value: '${widget.correct}/${widget.total}',
                          label: 'Correct',
                          color: AppTheme.correct,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _ResultStat(
                          icon: Icons.bolt_rounded,
                          value: '+${widget.earnedXp}',
                          label: 'XP earned',
                          color: AppTheme.accent,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _ResultStat(
                          icon: Icons.military_tech_rounded,
                          value: 'Lv ${progress.level}',
                          label: 'Level',
                          color: AppTheme.primary,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  FilledButton.icon(
                    onPressed: () {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute<void>(
                          builder: (_) => GameScreen(mode: widget.mode),
                        ),
                      );
                    },
                    icon: const Icon(Icons.replay_rounded),
                    label: const Text('Play again'),
                  ),
                  const SizedBox(height: 12),
                  TextButton.icon(
                    onPressed: () =>
                        Navigator.of(context).popUntil((r) => r.isFirst),
                    icon: const Icon(Icons.home_rounded),
                    label: const Text('Back to home'),
                  ),
                ],
              ),
            ),
          ),
          ConfettiWidget(
            confettiController: _confetti,
            blastDirectionality: BlastDirectionality.explosive,
            emissionFrequency: 0.05,
            numberOfParticles: 20,
            maxBlastForce: 20,
            minBlastForce: 8,
            gravity: 0.25,
            colors: const [
              AppTheme.primary,
              AppTheme.accent,
              Color(0xFFFF8A3D),
              Color(0xFFEF5DA8),
            ],
          ),
        ],
      ),
    );
  }

  String _title(double pct) {
    if (_perfect) return 'Perfect! 🎉';
    if (pct >= 0.7) return 'Great job! 👏';
    if (pct >= 0.4) return 'Nice try! 💪';
    return 'Keep practising! 🌱';
  }

  String _subtitle(double pct) {
    if (_perfect) return 'Flawless round — your streak keeps climbing.';
    if (pct >= 0.7) return 'You are getting the hang of this.';
    if (pct >= 0.4) return 'A little more practice and you will nail it.';
    return 'Every expert was once a beginner. Try again!';
  }
}

class _Medal extends StatelessWidget {
  const _Medal({required this.pct, required this.colors});

  final double pct;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        height: 140,
        width: 140,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            colors: colors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: colors.last.withOpacity(0.45),
              blurRadius: 30,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              height: 116,
              width: 116,
              child: CircularProgressIndicator(
                value: pct,
                strokeWidth: 8,
                backgroundColor: Colors.white.withOpacity(0.25),
                valueColor:
                    const AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            ),
            Icon(
              pct >= 0.7
                  ? Icons.emoji_events_rounded
                  : Icons.school_rounded,
              color: Colors.white,
              size: 52,
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultStat extends StatelessWidget {
  const _ResultStat({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Icon(icon, color: color),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 17,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              color: AppTheme.ink.withOpacity(0.6),
            ),
          ),
        ],
      ),
    );
  }
}
