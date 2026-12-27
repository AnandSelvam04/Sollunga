// Speak without struggle: tricks for forming sentences easily.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sollunga/data/fluency_lessons.dart';
import 'package:sollunga/data/tamil.dart';
import 'package:sollunga/screens/fluency_screen.dart';
import 'package:sollunga/services/speaker.dart';
import 'package:sollunga/state/progress_controller.dart';

import 'fake_speaker.dart';

void main() {
  test('the fluency lessons are well formed, with Tamil help', () {
    expect(FluencyLessons.all.length, 10);
    for (final l in FluencyLessons.all) {
      expect(l.rules.length, greaterThanOrEqualTo(3), reason: l.id);
      expect(l.uses.length, greaterThanOrEqualTo(3), reason: l.id);
      expect(l.questions.length, 6, reason: l.id);
      expect(Tamil.lesson(l.id), isNotNull, reason: l.id);
      for (final q in l.questions) {
        expect(q.options, contains(q.answer), reason: q.prompt);
        expect(
            q.prompt.contains('___') ||
                q.prompt.endsWith('?') ||
                q.prompt.endsWith(':'),
            isTrue,
            reason: q.prompt);
      }
    }
    final levels = FluencyLessons.all.map((l) => l.level).toList();
    expect(levels, List.of(levels)..sort());
  });

  testWidgets('every fluency lesson is shown, in groups', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ProgressController()),
        Provider<Speaker>.value(value: FakeSpeaker()),
      ],
      child: const MaterialApp(home: FluencyScreen()),
    ));
    await tester.pumpAndSettle();
    final shown = [
      for (final s in FluencyScreen.sections()) ...s.lessons.map((l) => l.id),
    ];
    expect(shown.toSet(), FluencyLessons.all.map((l) => l.id).toSet());
    expect(find.text('Speak without struggle'), findsOneWidget);
    expect(find.text('0 of 10 done'), findsOneWidget);
  });
}
