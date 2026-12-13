import 'package:flutter_test/flutter_test.dart';
import 'package:sollunga/services/speaker.dart';

void main() {
  group('Read-aloud voice', () {
    Future<String> pick({
      Set<String> available = const {},
      List<String> installed = const [],
      bool availableThrows = false,
      bool installedThrows = false,
    }) =>
        DeviceSpeaker.pickLanguage(
          isAvailable: (l) async {
            if (availableThrows) throw Exception('not supported');
            return available.contains(l);
          },
          installed: () async {
            if (installedThrows) throw Exception('not supported');
            return installed;
          },
        );

    test('prefers Indian English', () async {
      expect(await pick(available: {'en-US', 'en-GB', 'en-IN'}), 'en-IN');
    });

    test('falls back to British, then US English', () async {
      expect(await pick(available: {'en-US', 'en-GB'}), 'en-GB');
      expect(await pick(available: {'en-US'}), 'en-US');
    });

    test('uses the installed list when the engine cannot be asked', () async {
      expect(
        await pick(availableThrows: true, installed: ['en_US', 'en_IN']),
        'en-IN',
      );
      expect(await pick(installed: ['EN-gb', 'ta-IN']), 'en-GB');
    });

    test('defaults to US English when nothing is known', () async {
      expect(await pick(availableThrows: true, installedThrows: true),
          'en-US');
      expect(await pick(), 'en-US');
    });
  });
}
