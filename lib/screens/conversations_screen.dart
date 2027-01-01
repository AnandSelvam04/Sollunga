import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/learning_goal.dart';
import '../data/scenes.dart';
import '../models/scene.dart';
import '../state/progress_controller.dart';
import '../theme/app_theme.dart';
import 'conversation_screen.dart';

/// The list of conversations that change with what the learner says. The
/// ones for the learner's goal come first.
class ConversationsScreen extends StatefulWidget {
  const ConversationsScreen({super.key});

  static const List<Color> colors = [Color(0xFFF97316), Color(0xFFEC4899)];

  static IconData iconFor(Scene scene) => switch (scene.icon) {
        'cafe' => Icons.local_cafe_rounded,
        'people' => Icons.waving_hand_rounded,
        'shirt' => Icons.checkroom_rounded,
        'health' => Icons.medical_services_rounded,
        'calendar' => Icons.event_rounded,
        'train' => Icons.train_rounded,
        'phone' => Icons.support_agent_rounded,
        'work' => Icons.work_rounded,
        'interview' => Icons.badge_rounded,
        'meeting' => Icons.video_call_rounded,
        _ => Icons.forum_rounded,
      };

  @override
  State<ConversationsScreen> createState() => _ConversationsScreenState();
}

class _ConversationsScreenState extends State<ConversationsScreen> {
  LearningGoal? _goal;

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((prefs) {
      if (mounted) setState(() => _goal = SavedGoal.read(prefs));
    });
  }

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<ProgressController>();
    final muted = AppTheme.muted(context);
    final goal = _goal;
    final first = Scenes.forGoal(goal);
    final rest = Scenes.all.where((s) => !first.contains(s)).toList();
    Widget heading(String text) => Padding(
          padding: const EdgeInsets.only(top: 14, bottom: 8),
          child: Text(text.toUpperCase(),
              style: TextStyle(
                  color: muted,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                  fontSize: 12)),
        );
    return Scaffold(
      appBar: AppBar(title: const Text('Conversations')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          Text(
            'Answer out loud in your own words. What you say decides what '
            'happens next, so try each one in different ways.',
            style: TextStyle(color: muted, fontSize: 15),
          ),
          if (first.isNotEmpty) heading('For your goal: ${goal!.title}'),
          for (final s in first) _tile(context, s, progress),
          if (rest.isNotEmpty)
            heading(first.isEmpty ? 'Pick one' : 'More conversations'),
          for (final s in rest) _tile(context, s, progress),
        ],
      ),
    );
  }

  Widget _tile(BuildContext context, Scene scene, ProgressController progress) {
    final color = ConversationsScreen.colors.first;
    final done = progress.grammarBest(scene.id) > 0;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: AppTheme.card(context),
        borderRadius: BorderRadius.circular(AppTheme.radius),
        child: ListTile(
          key: Key('scene-item-${scene.id}'),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppTheme.radius)),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          leading: CircleAvatar(
            backgroundColor: color.withOpacity(0.15),
            child: Icon(ConversationsScreen.iconFor(scene), color: color),
          ),
          title: Text(scene.title,
              style: const TextStyle(fontWeight: FontWeight.w700)),
          subtitle: Text('${scene.levelLabel} · ${scene.place.text}'),
          trailing: done
              ? const Icon(Icons.check_circle_rounded,
                  color: AppTheme.correct, semanticLabel: 'Done')
              : const Icon(Icons.chevron_right_rounded),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
                builder: (_) => ConversationScreen(scene: scene)),
          ),
        ),
      ),
    );
  }
}
