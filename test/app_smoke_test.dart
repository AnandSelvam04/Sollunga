import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sollunga/app.dart';
import 'package:sollunga/data/speech_check.dart';

import 'fake_listener.dart';
import 'fake_reminders.dart';
import 'fake_speaker.dart';

Future<FakeSpeaker> _boot(WidgetTester tester,
    {Map<String, Object> prefs = const {}, FakeListener? listener}) async {
  // Someone who has finished the welcome, so the app opens on the home page.
  SharedPreferences.setMockInitialValues({'welcome_done': true, ...prefs});
  // A tall screen so the whole home page is built without scrolling.
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final speaker = FakeSpeaker();
  await tester.pumpWidget(SollungaApp(
      speaker: speaker,
      listener: listener ?? FakeListener(),
      reminders: FakeReminders()));
  await tester.pumpAndSettle();
  return speaker;
}

/// Switches to one of the home page's tabs: Today, Practice or Progress.
Future<void> _openTab(WidgetTester tester, String tab) async {
  await tester.tap(find.byKey(Key('nav-$tab')));
  await tester.pumpAndSettle();
}

Future<void> _tapText(WidgetTester tester, String text) async {
  final target = find.text(text);
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('app boots and shows the home dashboard', (tester) async {
    await _boot(tester);

    // Header and the key sections should be present.
    expect(find.text('Sollunga'), findsOneWidget);
    expect(find.text('Daily Review'), findsOneWidget);
    expect(find.text('Daily goal'), findsOneWidget);
    expect(find.text('Day streak'), findsOneWidget);

    // The games are on the Practice tab.
    await _openTab(tester, 'practice');
    expect(find.text('Practice games'), findsOneWidget);

    // Game-mode cards render.
    expect(find.text('Word Match'), findsOneWidget);
    expect(find.text('Spell It'), findsOneWidget);
  });

  testWidgets('tapping a game mode opens a round', (tester) async {
    await _boot(tester);
    await _openTab(tester, 'practice');
    await _tapText(tester, 'Word Match');

    // The gameplay screen shows a progress counter like "1/8".
    expect(find.textContaining('/8'), findsOneWidget);
  });

  testWidgets('locked modes explain how to unlock them', (tester) async {
    await _boot(tester);
    await _openTab(tester, 'practice');

    expect(find.text('Unlocks at level 4'), findsOneWidget); // Spell It
    await _tapText(tester, 'Spell It');

    // Still on the home screen, with a hint instead of a round.
    expect(find.textContaining('/8'), findsNothing);
    expect(find.textContaining('unlocks at level 4'), findsOneWidget);
  });

  testWidgets('enough XP unlocks every mode', (tester) async {
    await _boot(tester, prefs: {'xp': 450}); // level 4
    await _openTab(tester, 'practice');
    expect(find.textContaining('Unlocks at level'), findsNothing);
  });

  testWidgets('answering shows the meaning and example, read aloud on tap',
      (tester) async {
    final speaker = await _boot(tester);
    await _openTab(tester, 'practice');
    await _tapText(tester, 'Word Match');

    // Listen to the word before answering.
    await tester.tap(find.byIcon(Icons.volume_up_rounded).first);
    await tester.pump();
    expect(speaker.spoken, isNotEmpty);

    // Answer with the first option.
    final firstOption = find.byType(InkWell).at(1);
    await tester.tap(firstOption);
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.record_voice_over_rounded), findsOneWidget);
    // The word's Tamil meaning is shown too.
    expect(find.byKey(const Key('tamil-hint')), findsOneWidget);
    await tester.tap(find.byIcon(Icons.record_voice_over_rounded));
    await tester.pump();
    // The example sentence is spoken with its blank filled in.
    expect(speaker.spoken.last.contains('___'), isFalse);
    expect(speaker.spoken.last.split(' ').length, greaterThan(2));
  });

  testWidgets('Spell It reads the word aloud as soon as it appears',
      (tester) async {
    final speaker = await _boot(tester, prefs: {'xp': 450});
    await _openTab(tester, 'practice');
    await _tapText(tester, 'Spell It');

    expect(find.text('LISTEN AND SPELL'), findsOneWidget);
    expect(speaker.spoken, hasLength(1));

    await tester.tap(find.text('Slowly'));
    await tester.pump();
    expect(speaker.slow.last, isTrue);
    expect(speaker.spoken.last, speaker.spoken.first);
  });

  testWidgets('Speak It scores reading aloud and checks your own sentence',
      (tester) async {
    final listener = FakeListener();
    await _boot(tester, listener: listener);
    await _openTab(tester, 'practice');
    await tester.ensureVisible(find.byKey(const Key('home-speak')));
    await tester.tap(find.byKey(const Key('home-speak')));
    await tester.pumpAndSettle();

    // Step 1: read the example sentence aloud, exactly.
    final target =
        tester.widget<Text>(find.byKey(const Key('speak-target'))).data!;
    listener.reply = () => target;
    await tester.tap(find.byKey(const Key('speak-mic')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Great reading'), findsOneWidget);

    // Step 2: a sentence of your own that uses the word.
    await tester.tap(find.byKey(const Key('speak-next')));
    await tester.pumpAndSettle();
    final word = tester.widget<Text>(find.byKey(const Key('speak-word'))).data!;
    expect(find.text('NOW SAY YOUR OWN SENTENCE'), findsOneWidget);
    listener.reply = () => 'today at home I said $word to my friend';
    await tester.tap(find.byKey(const Key('speak-mic')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Well done'), findsOneWidget);

    // Saying something without the word doesn't count.
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    // A sentence without the word, nor one that sounds like it (nice, nine).
    final without = ['the weather is nice', 'we sat quietly in the garden']
        .firstWhere((s) => !SpeechCheck.usesItem(word, s));
    listener.reply = () => without;
    await tester.tap(find.byKey(const Key('speak-mic')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Try a full sentence'), findsOneWidget);
  });

  testWidgets('Speak It explains when the phone cannot listen', (tester) async {
    await _boot(tester, listener: FakeListener(available: false));
    await _openTab(tester, 'practice');
    await tester.ensureVisible(find.byKey(const Key('home-speak')));
    await tester.tap(find.byKey(const Key('home-speak')));
    await tester.pumpAndSettle();
    expect(find.textContaining('needs the microphone'), findsOneWidget);
  });

  testWidgets('a grammar lesson teaches, then practises with feedback',
      (tester) async {
    await _boot(tester);
    await _openTab(tester, 'practice');
    await tester.ensureVisible(find.byKey(const Key('home-grammar')));
    await tester.tap(find.byKey(const Key('home-grammar')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Present simple'));
    await tester.pumpAndSettle();
    expect(find.text('EXAMPLES'), findsOneWidget);

    await tester.tap(find.byKey(const Key('lesson-practise')));
    await tester.pumpAndSettle();
    expect(find.text('Question 1 of 6'), findsOneWidget);
    // Tap the first option; either way an explanation appears.
    final option =
        find.descendant(of: find.byType(InkWell), matching: find.byType(Text));
    await tester.tap(option.first);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('grammar-why')), findsOneWidget);
  });

  testWidgets('listening plays a conversation, asks questions, checks typing',
      (tester) async {
    final speaker = await _boot(tester);
    await _openTab(tester, 'practice');
    await tester.ensureVisible(find.byKey(const Key('home-listen')));
    await tester.tap(find.byKey(const Key('home-listen')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('listen-item-tea-shop')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('listen-play')));
    await tester.pump();
    expect(speaker.conversations.single.first,
        'Good morning! What would you like?');

    expect(find.textContaining('Not too sweet'), findsNothing);
    await tester.tap(find.byKey(const Key('listen-show')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Not too sweet', findRichText: true),
        findsOneWidget);

    await tester.tap(find.byKey(const Key('listen-start')));
    await tester.pumpAndSettle();
    for (final answer in ['Tea', 'Not too sweet', 'Thirty rupees']) {
      await _tapText(tester, answer);
      expect(find.text('Correct!'), findsOneWidget);
      await tester.tap(find.byKey(const Key('listen-next')));
      await tester.pumpAndSettle();
    }

    // First line to type is read aloud straight away.
    expect(speaker.spoken.last, 'One cup of tea, please. Not too sweet.');
    await tester.enterText(find.byKey(const Key('listen-input')),
        'one cup of tea please not too sweet');
    await tester.tap(find.byKey(const Key('listen-check')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Well done'), findsOneWidget);
    await tester.tap(find.byKey(const Key('listen-type-next')));
    await tester.pumpAndSettle();

    await tester.enterText(
        find.byKey(const Key('listen-input')), 'That is 13 rupees');
    await tester.tap(find.byKey(const Key('listen-check')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Good try'), findsOneWidget);
    expect(find.byKey(const Key('listen-answer')), findsOneWidget);
    await tester.tap(find.byKey(const Key('listen-type-next')));
    await tester.pumpAndSettle();

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getInt('listen_best_tea-shop'), 4);
  });

  testWidgets('a sentence pattern teaches, then checks your own sentences',
      (tester) async {
    final listener = FakeListener();
    final speaker = await _boot(tester, listener: listener);
    await _openTab(tester, 'practice');
    await tester.ensureVisible(find.byKey(const Key('home-patterns')));
    await tester.tap(find.byKey(const Key('home-patterns')));
    await tester.pumpAndSettle();

    final item = find.byKey(const Key('pattern-item-planning-to'));
    await tester.ensureVisible(item);
    await tester.tap(item);
    await tester.pumpAndSettle();
    expect(find.text('EXAMPLES'), findsOneWidget);
    await tester.tap(find.byKey(const Key('pattern-example-0')));
    await tester.pump();
    expect(speaker.spoken.last, contains('planning to'));

    await tester.tap(find.byKey(const Key('pattern-start')));
    await tester.pumpAndSettle();

    // Without the pattern it doesn't count.
    listener.reply = () => 'I will go to the beach on Sunday';
    await tester.tap(find.byKey(const Key('pattern-mic')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Try a full sentence'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    listener.reply = () => "I'm planning to go to the beach on Sunday";
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byKey(const Key('pattern-mic')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Well done'), findsOneWidget);
      await tester.ensureVisible(find.byKey(const Key('pattern-next')));
      await tester.tap(find.byKey(const Key('pattern-next')));
      await tester.pumpAndSettle();
    }
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getInt('pattern_best_planning-to'), 3);
  });

  testWidgets('quick replies play a line and time your answer', (tester) async {
    final listener = FakeListener();
    final speaker = await _boot(tester, listener: listener);
    await _openTab(tester, 'practice');
    await tester.ensureVisible(find.byKey(const Key('home-quick')));
    await tester.tap(find.byKey(const Key('home-quick')));
    await tester.pumpAndSettle();

    // A one-word answer is quick but not full.
    listener.reply = () => 'Yes';
    await tester.tap(find.byKey(const Key('quick-play')));
    await tester.pumpAndSettle();
    expect(speaker.conversations, hasLength(1));
    expect(find.byKey(const Key('quick-say')), findsOneWidget);
    expect(find.textContaining('full answer'), findsOneWidget);
    expect(find.byKey(const Key('quick-answer-0')), findsOneWidget);

    await tester.tap(find.byKey(const Key('quick-retry')));
    await tester.pumpAndSettle();
    listener.reply = () => 'Yes I am free after seven';
    for (var i = 0; i < 6; i++) {
      await tester.tap(find.byKey(const Key('quick-play')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Well done'), findsOneWidget);
      await tester.ensureVisible(find.byKey(const Key('quick-next')));
      await tester.tap(find.byKey(const Key('quick-next')));
      await tester.pumpAndSettle();
    }
    expect(find.textContaining('6'), findsWidgets);
  });

  testWidgets('quick replies say when time runs out', (tester) async {
    final listener = FakeListener(finishes: false);
    await _boot(tester, listener: listener);
    await _openTab(tester, 'practice');
    await tester.ensureVisible(find.byKey(const Key('home-quick')));
    await tester.tap(find.byKey(const Key('home-quick')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('quick-play')));
    await tester.pump();
    await tester.pump();
    expect(find.textContaining('Answer now'), findsOneWidget);
    await tester.pump(const Duration(seconds: 9));
    await tester.pumpAndSettle();
    expect(find.textContaining("Time's up"), findsOneWidget);
  });

  testWidgets('verb lessons open, with a chart and a mixed quiz',
      (tester) async {
    final speaker = await _boot(tester);
    await _openTab(tester, 'practice');
    await tester.ensureVisible(find.byKey(const Key('home-verbs')));
    await tester.tap(find.byKey(const Key('home-verbs')));
    await tester.pumpAndSettle();
    expect(find.text('Am, is, are, was, were'), findsOneWidget);

    await tester.tap(find.byKey(const Key('verbs-chart')));
    await tester.pumpAndSettle();
    expect(
        find.text('Present perfect continuous'.toUpperCase()), findsOneWidget);
    await tester.tap(find.byTooltip('Listen').first);
    await tester.pump();
    expect(speaker.spoken.last, 'She is a nurse.');
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('verbs-quiz')));
    await tester.pumpAndSettle();
    expect(find.text('Question 1 of 10'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    final item = find.byKey(const Key('lesson-item-verb-has-been-have-been'));
    await tester.ensureVisible(item);
    await tester.tap(item);
    await tester.pumpAndSettle();
    expect(find.text('EXAMPLES'), findsOneWidget);
    await tester.tap(find.byKey(const Key('lesson-practise')));
    await tester.pumpAndSettle();
    expect(find.text('Question 1 of 6'), findsOneWidget);
  });

  testWidgets('common mistakes open a lesson and a mixed quiz', (tester) async {
    await _boot(tester);
    await _openTab(tester, 'practice');
    await tester.ensureVisible(find.byKey(const Key('home-mistakes')));
    await tester.tap(find.byKey(const Key('home-mistakes')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('mistakes-quiz')));
    await tester.pumpAndSettle();
    expect(find.text('Question 1 of 10'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    final item = find.byKey(const Key('lesson-item-mistake-extra-words'));
    await tester.ensureVisible(item);
    await tester.tap(item);
    await tester.pumpAndSettle();
    expect(find.textContaining('discuss about'), findsWidgets);
    await tester.tap(find.byKey(const Key('lesson-practise')));
    await tester.pumpAndSettle();
    // Answer every question with its right option and finish the round.
    for (var i = 0; i < 6; i++) {
      final question = tester
          .widgetList<Text>(find.byType(Text))
          .map((t) => t.data ?? '')
          .firstWhere((t) => t.startsWith('Question '));
      expect(question, 'Question ${i + 1} of 6');
      await tester.tap(find
          .descendant(of: find.byType(InkWell), matching: find.byType(Text))
          .first);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('grammar-why')), findsOneWidget);
      await tester.tap(find.text(i < 5 ? 'Next' : 'Finish'));
      await tester.pumpAndSettle();
    }
    expect(find.text('Common mistakes'), findsNothing);
    expect(find.text('Question 6 of 6'), findsNothing);
  });

  testWidgets('connecting words open a lesson and a quiz', (tester) async {
    await _boot(tester);
    await _openTab(tester, 'practice');
    await tester.ensureVisible(find.byKey(const Key('home-linking')));
    await tester.tap(find.byKey(const Key('home-linking')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('linking-quiz')));
    await tester.pumpAndSettle();
    expect(find.text('Question 1 of 10'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    final item = find.byKey(const Key('lesson-item-link-although-though'));
    await tester.ensureVisible(item);
    await tester.tap(item);
    await tester.pumpAndSettle();
    expect(find.text('EXAMPLES'), findsOneWidget);
  });

  testWidgets('sounds: hear the difference, pick the word, say it',
      (tester) async {
    final listener = FakeListener();
    final speaker = await _boot(tester, listener: listener);
    await _openTab(tester, 'practice');
    await tester.ensureVisible(find.byKey(const Key('home-sounds')));
    await tester.tap(find.byKey(const Key('home-sounds')));
    await tester.pumpAndSettle();

    final item = find.byKey(const Key('sound-item-sound-th-t'));
    await tester.ensureVisible(item);
    await tester.tap(item);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('tamil-hint')), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('sound-listen')));
    await tester.tap(find.byKey(const Key('sound-listen')));
    await tester.pumpAndSettle();
    expect(find.text('Which one did you hear?'), findsOneWidget);
    expect(speaker.spoken, isNotEmpty);
    // Pick the word the phone said.
    await tester.tap(find.text(speaker.spoken.last).last);
    await tester.pumpAndSettle();
    expect(find.textContaining('Correct!'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('sound-say')));
    await tester.tap(find.byKey(const Key('sound-say')));
    await tester.pumpAndSettle();
    final word = tester.widget<Text>(find.byKey(const Key('sound-word'))).data!;
    listener.reply = () => word;
    await tester.tap(find.byKey(const Key('sound-mic')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Well done'), findsOneWidget);
  });

  testWidgets('patterns and lessons show their Tamil meaning', (tester) async {
    await _boot(tester);
    await _openTab(tester, 'practice');
    await tester.ensureVisible(find.byKey(const Key('home-patterns')));
    await tester.tap(find.byKey(const Key('home-patterns')));
    await tester.pumpAndSettle();
    final item = find.byKey(const Key('pattern-item-planning-to'));
    await tester.ensureVisible(item);
    await tester.tap(item);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('tamil-hint')), findsOneWidget);
    expect(find.textContaining('திட்டமிட்டுள்ளேன்'), findsOneWidget);
  });

  testWidgets("today's plan shows progress and the reminder", (tester) async {
    await _boot(tester);
    expect(find.text("Today's path"), findsOneWidget);
    expect(find.text('Up next: Review words'), findsOneWidget);
    expect(find.text('0/4'), findsOneWidget);

    await tester.tap(find.byKey(const Key('home-plan')));
    await tester.pumpAndSettle();
    expect(find.text('0 of 4 done'), findsOneWidget);
    expect(find.byKey(const Key('plan-step-lesson')), findsOneWidget);
    expect(find.byKey(const Key('plan-step-practice')), findsOneWidget);
    expect(
        find.text('About 8 minutes. Do them in this order.'), findsOneWidget);
    expect(find.byKey(const Key('plan-up-next')), findsOneWidget);

    // Open the sound, come back, and it counts as done.
    await tester.tap(find.byKey(const Key('plan-step-sound')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('sound-listen')), findsWidgets);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('1 of 4 done'), findsOneWidget);

    // Turn the daily reminder on.
    await tester.ensureVisible(find.byKey(const Key('reminder-switch')));
    await tester.tap(find.byKey(const Key('reminder-switch')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Reminder set for'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('1/4'), findsOneWidget);
  });
}
