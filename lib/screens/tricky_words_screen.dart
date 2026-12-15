import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/question_generator.dart';
import '../data/tamil.dart';
import '../services/speaker.dart';
import '../state/progress_controller.dart';
import '../state/srs_controller.dart';
import '../theme/app_theme.dart';
import 'game_screen.dart';

/// The words the learner misses most, to hear again and practise on their
/// own.
class TrickyWordsScreen extends StatelessWidget {
  const TrickyWordsScreen({super.key});

  static const List<Color> colors = [Color(0xFFE11D48), Color(0xFF7C3AED)];

  @override
  Widget build(BuildContext context) {
    final srs = context.watch<SrsController>();
    final speaker = context.read<Speaker>();
    final words = srs.trickyWords();
    return Scaffold(
      appBar: AppBar(title: const Text('Tricky words')),
      body: SafeArea(
        child: words.isEmpty
            ? Center(
                key: const Key('tricky-empty'),
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Text(
                    'No tricky words yet. Words you get wrong in games and '
                    'Daily Review show up here, so you can practise them.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppTheme.muted(context)),
                  ),
                ),
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                children: [
                  Text(
                    'The words you miss most. A word leaves this list once '
                    'you get it right three times in a row.',
                    style: TextStyle(color: AppTheme.muted(context)),
                  ),
                  const SizedBox(height: 14),
                  FilledButton.icon(
                    key: const Key('tricky-practise'),
                    onPressed: () => _practise(context),
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: Text(
                        'Practise ${words.length < QuestionGenerator.questionsPerRound ? 'these ${words.length}' : 'the top ${QuestionGenerator.questionsPerRound}'}'),
                  ),
                  const SizedBox(height: 14),
                  for (final w in words)
                    Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        key: Key('tricky-${w.id}'),
                        title: Text(w.word,
                            style:
                                const TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: Text([
                          w.meaning,
                          if (Tamil.word(w.word) != null) Tamil.word(w.word)!,
                          'Missed ${srs.memoryFor(w.id).wrong} '
                              '${srs.memoryFor(w.id).wrong == 1 ? 'time' : 'times'}',
                        ].join('\n')),
                        isThreeLine: true,
                        trailing: IconButton(
                          tooltip: 'Hear "${w.word}"',
                          icon: const Icon(Icons.volume_up_rounded),
                          color: AppTheme.readable(context, colors.first),
                          onPressed: () => speaker.speak(w.word),
                        ),
                      ),
                    ),
                ],
              ),
      ),
    );
  }

  void _practise(BuildContext context) {
    final srs = context.read<SrsController>();
    final progress = context.read<ProgressController>();
    final generator = QuestionGenerator();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GameScreen(
          title: 'Tricky words',
          colors: colors,
          buildQuestions: () => generator.buildMixedRound(
            pool: srs.trickyWords(),
            allowedModes: progress.unlockedModes,
          ),
        ),
      ),
    );
  }
}
