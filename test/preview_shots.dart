import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sollunga/app.dart';
import 'content_loader.dart';
import 'fake_listener.dart';
import 'fake_reminders.dart';
import 'fake_speaker.dart';

Future<void> _font(String family, List<String> files) async {
  final l = FontLoader(family);
  for (final f in files) {
    l.addFont(Future.value(ByteData.sublistView(File(f).readAsBytesSync())));
  }
  await l.load();
}

void main() {
  setUpAll(() async {
    loadContentFromFiles();
    final root = Platform.environment['FLUTTER_ROOT'] ??
        File(Platform.resolvedExecutable).parent.parent.parent.parent.path;
    final d = Directory(root).existsSync() ? '$root/bin/cache/artifacts/material_fonts' : '';
    String find(String name) => Directory(d).listSync(recursive: true).map((e) => e.path)
        .firstWhere((p) => p.toLowerCase().endsWith(name.toLowerCase()));
    final tamil = Directory('/usr/share/fonts').listSync(recursive: true)
        .map((e) => e.path).where((p) => p.contains('NotoSansTamil-')).toList();
    final reg = tamil.firstWhere((p) => p.endsWith('Regular.ttf'));
    await _font('Roboto', [find('Roboto-Regular.ttf'), find('Roboto-Bold.ttf'), reg]);
    await _font('Tamil', [reg]);
    await _font('MaterialIcons', [find('MaterialIcons-Regular.otf')]);
  });
  Future<FakeListener> open(WidgetTester t, Map<String, Object> prefs, {bool dark = false}) async {
    SharedPreferences.setMockInitialValues(prefs);
    t.view.physicalSize = const Size(780, 1600);
    t.view.devicePixelRatio = 2;
    if (dark) t.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearAllTestValues);
    final l = FakeListener();
    await t.pumpWidget(SollungaApp(speaker: FakeSpeaker(), listener: l, reminders: FakeReminders()));
    await t.pumpAndSettle();
    return l;
  }
  Future<void> tap(WidgetTester t, String k) async {
    if (find.byKey(Key(k)).evaluate().isEmpty) {
      await t.scrollUntilVisible(find.byKey(Key(k)), 200, scrollable: find.byType(Scrollable).last);
    }
    await t.ensureVisible(find.byKey(Key(k)));
    await t.pumpAndSettle();
    await t.tap(find.byKey(Key(k)));
    await t.pumpAndSettle();
  }
  Future<void> shot(String n) => expectLater(find.byType(SollungaApp), matchesGoldenFile('shots/$n.png'));
  testWidgets('welcome', (t) async {
    await open(t, {});
    await shot('1-goal');
    await tap(t, 'goal-work');
    await shot('2-check');
    await tap(t, 'welcome-beginner');
    await shot('3-ready');
  });
  for (final dark in [false, true]) {
    testWidgets('talk $dark', (t) async {
      final l = await open(t, {'welcome_done': true, 'learning_goal': 'daily', 'xp': 100}, dark: dark);
      final s = dark ? '-dark' : '';
      await tap(t, 'nav-practice');
      await shot('4-practice$s');
      await tap(t, 'home-conversations');
      await shot('5-list$s');
      await tap(t, 'scene-item-scene-tea-shop');
      await shot('6-intro$s');
      await tap(t, 'talk-begin');
      l.reply = () => 'I am want one coffee';
      await tap(t, 'talk-mic');
      await shot('7-talk$s');
      l.reply = () => 'my uncle is a policeman';
      await tap(t, 'talk-mic');
      await shot('8-missed$s');
      for (final w in ['strong', 'no thank you', 'I not go home I sit here', 'cash']) {
        l.reply = () => w;
        await tap(t, 'talk-mic');
      }
      await tap(t, 'talk-finish');
      await shot('9-result$s');
    });
  }
}
