// Record yourself: hear a sentence, record it, and play it back.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:sollunga/screens/record_yourself_screen.dart';
import 'package:sollunga/services/speaker.dart';
import 'package:sollunga/services/voice_recorder.dart';

import 'fake_speaker.dart';

class FakeRecorder implements VoiceRecorder {
  FakeRecorder({this.allowed = true});

  final bool allowed;
  int starts = 0, stops = 0, plays = 0;

  @override
  Future<bool> start() async {
    starts++;
    return allowed;
  }

  @override
  Future<bool> stop() async {
    stops++;
    return allowed;
  }

  @override
  Future<void> play() async => plays++;
  @override
  Future<void> stopPlaying() async {}
  @override
  Future<void> dispose() async {}
}

Future<void> _host(
    WidgetTester tester, VoiceRecorder recorder, FakeSpeaker speaker) async {
  await tester.pumpWidget(MultiProvider(
    providers: [
      Provider<Speaker>.value(value: speaker),
      Provider<VoiceRecorder>.value(value: recorder),
    ],
    child: const MaterialApp(home: RecordYourselfScreen()),
  ));
  await tester.pumpAndSettle();
}

void main() {
  test('there are many sentences to practise, all in English', () {
    final all = RecordYourselfScreen.sentences();
    expect(all.length, greaterThanOrEqualTo(100));
    for (final s in all) {
      expect(s, isNot(contains('→')));
    }
  });

  testWidgets('hear, record, then play your own voice', (tester) async {
    final recorder = FakeRecorder();
    final speaker = FakeSpeaker();
    await _host(tester, recorder, speaker);
    final sentence =
        tester.widget<Text>(find.byKey(const Key('record-sentence'))).data!;
    await tester.tap(find.byKey(const Key('record-hear-model')));
    expect(speaker.spoken.last, sentence);

    await tester.tap(find.byKey(const Key('record-toggle')));
    await tester.pumpAndSettle();
    expect(find.text('Stop recording'), findsOneWidget);
    await tester.tap(find.byKey(const Key('record-toggle')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('record-play')));
    await tester.tap(find.byKey(const Key('record-play')));
    expect(recorder.starts, 1);
    expect(recorder.stops, 1);
    expect(recorder.plays, 1);
  });

  testWidgets('says so when the microphone is not allowed', (tester) async {
    await _host(tester, FakeRecorder(allowed: false), FakeSpeaker());
    await tester.tap(find.byKey(const Key('record-toggle')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('record-problem')), findsOneWidget);
  });
}
