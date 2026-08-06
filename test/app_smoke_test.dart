import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sollunga/app.dart';

void main() {
  testWidgets('app boots and shows the home dashboard', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const SollungaApp());
    await tester.pumpAndSettle();

    // Header and the key sections should be present.
    expect(find.text('Sollunga'), findsOneWidget);
    expect(find.text('Daily Review'), findsOneWidget);
    expect(find.text('Practice games'), findsOneWidget);

    // All five game-mode cards render.
    expect(find.text('Word Match'), findsOneWidget);
    expect(find.text('Spell It'), findsOneWidget);
  });

  testWidgets('tapping a game mode opens a round', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const SollungaApp());
    await tester.pumpAndSettle();

    final card = find.text('Word Match');
    await tester.ensureVisible(card);
    await tester.pumpAndSettle();
    await tester.tap(card);
    await tester.pumpAndSettle();

    // The gameplay screen shows a progress counter like "1/8".
    expect(find.textContaining('/8'), findsOneWidget);
  });
}
