import 'package:flutter/material.dart';

import '../../models/topic.dart';
import '../../screens/grammar_screen.dart';
import '../../screens/level_screen.dart';
import '../../screens/linking_screen.dart';
import '../../screens/listen_screen.dart';
import '../../screens/mistakes_screen.dart';
import '../../screens/numbers_screen.dart';
import '../../screens/patterns_screen.dart';
import '../../screens/quick_reply_screen.dart';
import '../../screens/reading_screen.dart';
import '../../screens/sentences_screen.dart';
import '../../screens/sounds_screen.dart';
import '../../screens/speak_screen.dart';
import '../../screens/talk_screen.dart';
import '../../screens/verbs_screen.dart';
import '../../screens/work_screen.dart';
import '../../screens/writing_screen.dart';
import 'wide_tile.dart';

/// The "Speak, listen and learn" tiles on the home page, each opening one
/// kind of practice. Speak It uses words from [topic] when one is picked.
class PracticeTiles extends StatelessWidget {
  const PracticeTiles({super.key, required this.topic, required this.onSpeak});

  final Topic? topic;

  /// Opens Speak It; the home page builds its word list.
  final VoidCallback onSpeak;

  @override
  Widget build(BuildContext context) {
    final topic = this.topic;
    return Column(
      children: [
        WideTile(
          key: const Key('home-level'),
          icon: Icons.explore_rounded,
          title: 'Your level',
          subtitle: 'Find where to start, and test yourself at each level',
          colors: LevelScreen.colors,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const LevelScreen()),
          ),
        ),
        const SizedBox(height: 12),
        WideTile(
          key: const Key('home-speak'),
          icon: Icons.mic_rounded,
          title: 'Speak It',
          subtitle: topic == null
              ? 'Say new words out loud and use them in your own sentences'
              : 'Speak with words from ${topic.title}',
          colors: SpeakScreen.colors,
          onTap: onSpeak,
        ),
        const SizedBox(height: 12),
        WideTile(
          key: const Key('home-patterns'),
          icon: Icons.format_quote_rounded,
          title: 'Sentence patterns',
          subtitle: 'Ready-made sentence starts to build your own sentences',
          colors: PatternsScreen.colors,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const PatternsScreen()),
          ),
        ),
        const SizedBox(height: 12),
        WideTile(
          key: const Key('home-quick'),
          icon: Icons.bolt_rounded,
          title: 'Quick replies',
          subtitle: 'Answer out loud in a few seconds, without translating',
          colors: QuickReplyScreen.colors,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const QuickReplyScreen()),
          ),
        ),
        const SizedBox(height: 12),
        WideTile(
          key: const Key('home-talk'),
          icon: Icons.record_voice_over_rounded,
          title: 'Talk for a minute',
          subtitle: 'Speak about a topic for one minute without stopping',
          colors: TalkScreen.colors,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const TalkScreen()),
          ),
        ),
        const SizedBox(height: 12),
        WideTile(
          key: const Key('home-listen'),
          icon: Icons.headphones_rounded,
          title: 'Listen',
          subtitle:
              'Everyday conversations: hear, answer, type and speak your part',
          colors: ListenScreen.colors,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const ListenScreen()),
          ),
        ),
        const SizedBox(height: 12),
        WideTile(
          key: const Key('home-sentences'),
          icon: Icons.view_week_rounded,
          title: 'Build a sentence',
          subtitle: "I eat, I don't eat, do you eat? Present, past and future",
          colors: SentencesScreen.colors,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const SentencesScreen()),
          ),
        ),
        const SizedBox(height: 12),
        WideTile(
          key: const Key('home-reading'),
          icon: Icons.chrome_reader_mode_rounded,
          title: 'Reading',
          subtitle: 'Notices, messages and short stories with questions',
          colors: ReadingScreen.colors,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const ReadingScreen()),
          ),
        ),
        const SizedBox(height: 12),
        WideTile(
          key: const Key('home-writing'),
          icon: Icons.edit_note_rounded,
          title: 'Writing',
          subtitle:
              'Messages, leave letters and complaints, with model answers',
          colors: WritingScreen.colors,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const WritingScreen()),
          ),
        ),
        const SizedBox(height: 12),
        WideTile(
          key: const Key('home-work'),
          icon: Icons.work_rounded,
          title: 'English at work',
          subtitle: 'Phone calls, video calls, meetings and presentations',
          colors: WorkScreen.colors,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const WorkScreen()),
          ),
        ),
        const SizedBox(height: 12),
        WideTile(
          key: const Key('home-grammar'),
          icon: Icons.menu_book_rounded,
          title: 'Grammar',
          subtitle: 'Short lessons with a practice round each',
          colors: const [Color(0xFF3D8BFF), Color(0xFF6D5EF6)],
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const GrammarScreen()),
          ),
        ),
        const SizedBox(height: 12),
        WideTile(
          key: const Key('home-verbs'),
          icon: Icons.swap_horiz_rounded,
          title: 'Verbs',
          subtitle: 'Is or was, have or had, has been, make or do',
          colors: VerbsScreen.colors,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const VerbsScreen()),
          ),
        ),
        const SizedBox(height: 12),
        WideTile(
          key: const Key('home-mistakes'),
          icon: Icons.spellcheck_rounded,
          title: 'Common mistakes',
          subtitle: 'Discuss about, return back, I am having: say it right',
          colors: MistakesScreen.colors,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const MistakesScreen()),
          ),
        ),
        const SizedBox(height: 12),
        WideTile(
          key: const Key('home-linking'),
          icon: Icons.link_rounded,
          title: 'Connecting words',
          subtitle: 'Because, although, unless, however and more',
          colors: LinkingScreen.colors,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const LinkingScreen()),
          ),
        ),
        const SizedBox(height: 12),
        WideTile(
          key: const Key('home-numbers'),
          icon: Icons.pin_rounded,
          title: 'Numbers, time and money',
          subtitle: 'Prices, phone numbers, dates and quarter past four',
          colors: NumbersScreen.colors,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const NumbersScreen()),
          ),
        ),
        const SizedBox(height: 12),
        WideTile(
          key: const Key('home-sounds'),
          icon: Icons.graphic_eq_rounded,
          title: 'Sounds',
          subtitle: 'V and W, Z, TH, F and word stress',
          colors: SoundsScreen.colors,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const SoundsScreen()),
          ),
        ),
      ],
    );
  }
}
