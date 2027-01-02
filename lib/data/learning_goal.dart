import 'package:shared_preferences/shared_preferences.dart';

/// Why the learner wants to speak English. It decides which conversations
/// come first, and adds lessons for work to the daily path.
enum LearningGoal { daily, work, interview, basics }

extension LearningGoalInfo on LearningGoal {
  String get title => switch (this) {
        LearningGoal.daily => 'Talk in daily life',
        LearningGoal.work => 'Speak at work',
        LearningGoal.interview => 'Get a job',
        LearningGoal.basics => 'Start from the basics',
      };

  String get tamil => switch (this) {
        LearningGoal.daily => 'அன்றாட வாழ்க்கையில் பேச',
        LearningGoal.work => 'வேலையிடத்தில் பேச',
        LearningGoal.interview => 'வேலை கிடைக்க, நேர்காணலில் பேச',
        LearningGoal.basics => 'அடிப்படையிலிருந்து தொடங்க',
      };

  String get example => switch (this) {
        LearningGoal.daily => 'Shops, neighbours, the doctor, travel',
        LearningGoal.work => 'Meetings, calls, your manager, clients',
        LearningGoal.interview => 'Interviews and talking about yourself',
        LearningGoal.basics => 'Simple words and short sentences',
      };

  /// Whether the lessons on English at work join the daily path.
  bool get addsWorkLessons =>
      this == LearningGoal.work || this == LearningGoal.interview;
}

/// Where the goal is saved. It is part of a progress backup.
class SavedGoal {
  const SavedGoal._();

  static const String key = 'learning_goal';

  /// The goal the learner picked, or null before they pick one.
  static LearningGoal? read(SharedPreferences prefs) {
    final name = prefs.getString(key);
    for (final goal in LearningGoal.values) {
      if (goal.name == name) return goal;
    }
    return null;
  }

  static Future<void> save(SharedPreferences prefs, LearningGoal goal) =>
      prefs.setString(key, goal.name);
}
