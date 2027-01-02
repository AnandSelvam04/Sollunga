import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/claude_message.dart';
import '../../models/topic.dart';
import '../../screens/claude_screen.dart';
import '../../screens/conversations_screen.dart';
import '../../screens/fluency_screen.dart';
import '../../screens/grammar_screen.dart';
import '../../screens/level_screen.dart';
import '../../screens/linking_screen.dart';
import '../../screens/listen_screen.dart';
import '../../screens/mistakes_screen.dart';
import '../../screens/numbers_screen.dart';
import '../../screens/patterns_screen.dart';
import '../../screens/quick_reply_screen.dart';
import '../../screens/reading_screen.dart';
import '../../screens/record_yourself_screen.dart';
import '../../screens/sentences_screen.dart';
import '../../screens/sounds_screen.dart';
import '../../screens/speed_round_screen.dart';
import '../../screens/story_screen.dart';
import '../../screens/talk_screen.dart';
import '../../screens/verbs_screen.dart';
import '../../screens/work_screen.dart';
import '../../screens/writing_screen.dart';
import '../../state/plan_controller.dart';
import '../../theme/app_theme.dart';
import 'practice_card.dart';
import 'section_title.dart';
import 'wide_tile.dart';

/// The practice on the home page, in groups that each have one colour:
/// speaking, listening and reading, and lessons. Speak It uses words from
/// [topic] when one is picked.
class PracticeTiles extends StatelessWidget {
  const PracticeTiles({super.key, required this.topic, required this.onSpeak});

  final Topic? topic;

  /// Opens Speak It; the home page builds its word list.
  final VoidCallback onSpeak;

  /// The colour of each group.
  static const Color speakColor = Color(0xFFF97316);
  static const Color listenColor = Color(0xFF0EA5A4);
  static const Color lessonsColor = AppTheme.primary;

  /// The topic that is picked, or else the lesson on today's path.
  ClaudeTopic _claudeTopic(BuildContext context) {
    final topic = this.topic;
    if (topic != null) return ClaudeTopic.words(topic);
    final lesson = context.read<PlanController>().todayLesson;
    return lesson == null ? ClaudeTopic.anything : ClaudeTopic.lesson(lesson);
  }

  @override
  Widget build(BuildContext context) {
    final topic = this.topic;
    void open(Widget screen) => Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => screen));
    PracticeCard card(String key, IconData icon, String title, String subtitle,
            Color color, VoidCallback onTap) =>
        PracticeCard(
          key: Key(key),
          icon: icon,
          title: title,
          subtitle: subtitle,
          color: color,
          onTap: onTap,
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        WideTile(
          key: const Key('home-level'),
          icon: Icons.explore_rounded,
          title: 'Your level',
          subtitle: 'Find where to start, and test yourself at each level',
          colors: LevelScreen.colors,
          onTap: () => open(const LevelScreen()),
        ),
        const SizedBox(height: 12),
        WideTile(
          key: const Key('home-story-tile'),
          icon: Icons.auto_stories_rounded,
          title: 'Story: Ravi in Chennai',
          subtitle: 'A new chapter to listen to every day',
          colors: StoryScreen.colors,
          onTap: () => open(const StoryScreen()),
        ),
        const SizedBox(height: 12),
        WideTile(
          key: const Key('home-speed'),
          icon: Icons.timer_rounded,
          title: '60-second speed round',
          subtitle: 'Pick as many meanings as you can, and beat your best',
          colors: SpeedRoundScreen.colors,
          onTap: () => open(const SpeedRoundScreen()),
        ),
        const SizedBox(height: 24),
        const SectionTitle(title: 'Speak'),
        const SizedBox(height: 12),
        WideTile(
          key: const Key('home-conversations'),
          icon: Icons.forum_rounded,
          title: 'Conversations',
          subtitle: 'Answer in your own words, and the talk follows you',
          colors: ConversationsScreen.colors,
          onTap: () => open(const ConversationsScreen()),
        ),
        const SizedBox(height: 12),
        WideTile(
          key: const Key('home-claude'),
          icon: ClaudeScreen.icon,
          title: ClaudeScreen.label,
          subtitle: topic == null
              ? "Talk freely about today's lesson in the Claude app"
              : 'Talk freely about ${topic.title} in the Claude app',
          colors: ClaudeScreen.colors,
          onTap: () => ClaudeScreen.show(context, _claudeTopic(context)),
        ),
        const SizedBox(height: 12),
        CardGrid(children: [
          card(
              'home-record',
              Icons.graphic_eq_rounded,
              'Record yourself',
              'Say it, then hear your own voice',
              speakColor,
              () => open(const RecordYourselfScreen())),
          card(
              'home-fluency',
              Icons.auto_awesome_rounded,
              'Speak without struggle',
              'Tricks to make sentences easily',
              speakColor,
              () => open(const FluencyScreen())),
          card(
            'home-speak',
            Icons.mic_rounded,
            'Speak It',
            topic == null
                ? 'Say new words and use them in your own sentences'
                : 'Speak with words from ${topic.title}',
            speakColor,
            onSpeak,
          ),
          card(
              'home-quick',
              Icons.bolt_rounded,
              'Quick replies',
              'Answer out loud in a few seconds',
              speakColor,
              () => open(const QuickReplyScreen())),
          card(
              'home-talk',
              Icons.record_voice_over_rounded,
              'Talk for a minute',
              'Speak about a topic without stopping',
              speakColor,
              () => open(const TalkScreen())),
          card(
              'home-patterns',
              Icons.format_quote_rounded,
              'Sentence patterns',
              'Ready-made starts for your own sentences',
              speakColor,
              () => open(const PatternsScreen())),
        ]),
        const SizedBox(height: 24),
        const SectionTitle(title: 'Listen, read and write'),
        const SizedBox(height: 12),
        CardGrid(children: [
          card(
              'home-listen',
              Icons.headphones_rounded,
              'Listen',
              'Conversations: hear, answer and speak your part',
              listenColor,
              () => open(const ListenScreen())),
          card(
              'home-reading',
              Icons.chrome_reader_mode_rounded,
              'Reading',
              'Notices, messages and short stories',
              listenColor,
              () => open(const ReadingScreen())),
          card(
              'home-writing',
              Icons.edit_note_rounded,
              'Writing',
              'Messages and emails, with model answers',
              listenColor,
              () => open(const WritingScreen())),
          card(
              'home-work',
              Icons.work_rounded,
              'English at work',
              'Calls, meetings and presentations',
              listenColor,
              () => open(const WorkScreen())),
        ]),
        const SizedBox(height: 24),
        const SectionTitle(title: 'Lessons'),
        const SizedBox(height: 12),
        CardGrid(children: [
          card(
              'home-grammar',
              Icons.menu_book_rounded,
              'Grammar',
              'Short lessons with a practice round each',
              lessonsColor,
              () => open(const GrammarScreen())),
          card(
              'home-verbs',
              Icons.swap_horiz_rounded,
              'Verbs',
              'Is or was, has been, make or do',
              lessonsColor,
              () => open(const VerbsScreen())),
          card(
              'home-sentences',
              Icons.view_agenda_rounded,
              'Build a sentence',
              "I eat, I don't eat, do you eat?",
              lessonsColor,
              () => open(const SentencesScreen())),
          card(
              'home-linking',
              Icons.link_rounded,
              'Connecting words',
              'Because, although, however and more',
              lessonsColor,
              () => open(const LinkingScreen())),
          card(
              'home-mistakes',
              Icons.spellcheck_rounded,
              'Common mistakes',
              'Discuss about, return back: say it right',
              lessonsColor,
              () => open(const MistakesScreen())),
          card(
              'home-numbers',
              Icons.pin_rounded,
              'Numbers and time',
              'Prices, phone numbers and dates',
              lessonsColor,
              () => open(const NumbersScreen())),
          card(
              'home-sounds',
              Icons.graphic_eq_rounded,
              'Sounds',
              'V and W, TH, word stress and tone',
              lessonsColor,
              () => open(const SoundsScreen())),
        ]),
      ],
    );
  }
}
