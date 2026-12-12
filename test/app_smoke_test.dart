import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sollunga/app.dart';

import 'fake_listener.dart';
import 'fake_speaker.dart';

Future<FakeSpeaker> _boot(WidgetTester tester,
    {Map<String, Object> prefs = const {}, FakeListener? listener}) async {
  SharedPreferences.setMockInitialValues(prefs);
  // A tall screen so the whole home page is built without scrolling.
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final speaker = FakeSpeaker();
  await tester.pumpWidget(
      SollungaApp(speaker: speaker, listener: listener ?? FakeListener()));
  await tester.pumpAndSettle();
  return speaker;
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
    expect(find.text('Practice games'), findsOneWidget);

    // Game-mode cards render.
    expect(find.text('Word Match'), findsOneWidget);
    expect(find.text('Spell It'), findsOneWidget);
  });

  testWidgets('tapping a game mode opens a round', (tester) async {
    await _boot(tester);
    await _tapText(tester, 'Word Match');

    // The gameplay screen shows a progress counter like "1/8".
    expect(find.textContaining('/8'), findsOneWidget);
  });

  testWidgets('locked modes explain how to unlock them', (tester) async {
    await _boot(tester);

    expect(find.text('Unlocks at level 4'), findsOneWidget); // Spell It
    await _tapText(tester, 'Spell It');

    // Still on the home screen, with a hint instead of a round.
    expect(find.textContaining('/8'), findsNothing);
    expect(find.textContaining('unlocks at level 4'), findsOneWidget);
  });

  testWidgets('enough XP unlocks every mode', (tester) async {
    await _boot(tester, prefs: {'xp': 450}); // level 4
    expect(find.textContaining('Unlocks at level'), findsNothing);
  });

  testWidgets('answering shows the meaning and example, read aloud on tap',
      (tester) async {
    final speaker = await _boot(tester);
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
    await tester.tap(find.byIcon(Icons.record_voice_over_rounded));
    await tester.pump();
    // The example sentence is spoken with its blank filled in.
    expect(speaker.spoken.last.contains('___'), isFalse);
    expect(speaker.spoken.last.split(' ').length, greaterThan(2));
  });

  testWidgets('Spell It reads the word aloud as soon as it appears',
      (tester) async {
    final speaker = await _boot(tester, prefs: {'xp': 450});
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
    listener.reply = () => 'the weather is nice';
    await tester.tap(find.byKey(const Key('speak-mic')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Try a full sentence'), findsOneWidget);
  });

  testWidgets('Speak It explains when the phone cannot listen', (tester) async {
    await _boot(tester, listener: FakeListener(available: false));
    await tester.ensureVisible(find.byKey(const Key('home-speak')));
    await tester.tap(find.byKey(const Key('home-speak')));
    await tester.pumpAndSettle();
    expect(find.textContaining('needs the microphone'), findsOneWidget);
  });

  testWidgets('a grammar lesson teaches, then practises with feedback',
      (tester) async {
    await _boot(tester);
    await tester.ensureVisible(find.byKey(const Key('home-grammar')));
    await tester.tap(find.byKey(const Key('home-grammar')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Present simple'));
    await tester.pumpAndSettle();
    expect(find.text('EXAMPLES'), findsOneWidget);

    await tester.tap(find.textContaining('Practise'));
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
}
