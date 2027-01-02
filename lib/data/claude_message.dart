import 'package:shared_preferences/shared_preferences.dart';

import '../models/grammar_lesson.dart';
import '../models/scene.dart';
import '../models/topic.dart';
import 'learning_goal.dart';
import 'level_test.dart';

/// What the learner wants to practise with Claude: a lesson, a conversation,
/// a word topic, or anything.
class ClaudeTopic {
  const ClaudeTopic._(this.title, this.about, this.task);

  /// Shown to the learner.
  final String title;

  /// The lines of the message that say what is being practised.
  final List<String> about;

  /// The line that says what kind of conversation to have.
  final String task;

  factory ClaudeTopic.lesson(GrammarLesson lesson) => ClaudeTopic._(
        lesson.title,
        [
          "Today's lesson: ${lesson.title} (${lesson.summary})",
          // A reading lesson's examples are about its own text.
          if (!lesson.isReading && lesson.examples.isNotEmpty)
            'Examples from the lesson: '
                '${lesson.examples.take(2).map((e) => '"$e"').join(' ')}',
          if (lesson.isWriting) 'The writing task: ${lesson.task}',
        ],
        lesson.isReading
            ? 'Write a new short text of this kind for me to read, then talk '
                'with me about it.'
            : lesson.isWriting
                ? 'Ask me to write something short of this kind, then talk '
                    'with me about it.'
                : 'Have a real conversation with me about everyday life that '
                    'makes me use this lesson in my answers.',
      );

  factory ClaudeTopic.scene(Scene scene) => ClaudeTopic._(
        scene.title,
        [
          "Today's role play: ${scene.title}",
          'My part: ${scene.place.text}',
          'Your part: ${scene.partner}',
        ],
        'Play your part like a real person, and let my answers decide what '
        'happens next.',
      );

  factory ClaudeTopic.words(Topic topic) => ClaudeTopic._(
        topic.title,
        ["Today's topic: ${topic.title} (words and phrases)"],
        'Have a real conversation with me that makes me use useful words and '
        'phrases from this topic.',
      );

  /// For when there is no lesson or topic to go on.
  static const ClaudeTopic anything = ClaudeTopic._(
    'Everyday English',
    ["Today's topic: everyday life"],
    'Have a real conversation with me about everyday life.',
  );
}

/// Writes the message the learner pastes into Claude. It holds only what
/// they are learning: never a name, a score or anything they have said.
class ClaudeMessage {
  const ClaudeMessage._();

  /// The message about [topic], with the level and goal saved on the phone.
  static String fromPrefs(ClaudeTopic topic, SharedPreferences prefs) => build(
        topic,
        level: LevelTest.isKnown(prefs) ? LevelTest.startLevel(prefs) : null,
        goal: SavedGoal.read(prefs),
      );

  /// The message about [topic]. [level] is null before the learner has taken
  /// a level check or test, and [goal] before they have picked one.
  static String build(ClaudeTopic topic, {int? level, LearningGoal? goal}) => [
        'Please be my friendly English speaking partner. My first language is '
            'Tamil.',
        '',
        level == null
            ? "My English level: I haven't checked it yet, so start easy and "
                'adjust to me.'
            : 'My English level: ${LevelTest.names[level]}',
        if (goal != null) 'My goal: ${goal.title}',
        ...topic.about,
        '',
        'How to practise with me:',
        '- ${topic.task}',
        '- Say one short thing at a time, then wait for my answer.',
        '- Use words and sentences that suit my level.',
        '- When I make a mistake, show me the right sentence and explain it '
            'in one short line of simple Tamil. Then carry on.',
        '- If I get stuck or write in Tamil, show me how to say it in '
            'English.',
        '- After about 10 answers, tell me what I did well and the 3 most '
            'useful things to practise, with Tamil help.',
        '',
        'Please start now with your first line.',
      ].join('\n');
}
