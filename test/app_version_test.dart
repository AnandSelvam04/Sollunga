import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sollunga/app_version.dart';

void main() {
  test('the version shown in the app matches pubspec.yaml', () {
    final line = File('pubspec.yaml')
        .readAsLinesSync()
        .firstWhere((l) => l.startsWith('version:'));
    final version = line.substring('version:'.length).trim();
    expect(version, '${AppVersion.name}+${AppVersion.build}',
        reason: 'Update lib/app_version.dart when you bump pubspec.yaml.');
  });
}
