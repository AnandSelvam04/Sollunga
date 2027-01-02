// Conversations that change with what the learner says. The conversations
// themselves are in assets/data/scenes.json.
import '../models/scene.dart';
import 'learning_goal.dart';

/// Every conversation that changes with the answers, easiest first.
class Scenes {
  const Scenes._();

  static List<Scene> _all = const [];

  static List<Scene> get all => _all;

  /// Replaces the list with the items in [json], from
  /// `assets/data/scenes.json`.
  static void load(List<dynamic> json) {
    _all = List.unmodifiable([
      for (final x in json) Scene.fromJson(x as Map<String, dynamic>),
    ]);
  }

  static Scene? byId(String id) {
    for (final s in all) {
      if (s.id == id) return s;
    }
    return null;
  }

  /// The conversations that help with [goal]: the ones made for it, then
  /// the others, easiest first in each. Empty when no goal has been picked.
  static List<Scene> forGoal(LearningGoal? goal) {
    if (goal == null) return const [];
    final helps = all.where((s) => s.goals.contains(goal.name));
    bool madeFor(Scene s) => s.goals.first == goal.name;
    return [
      ...helps.where(madeFor),
      ...helps.where((s) => !madeFor(s)),
    ];
  }
}
