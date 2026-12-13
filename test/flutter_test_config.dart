import 'dart:async';

import 'content_loader.dart';

/// Runs before every test file: the word bank and lessons live in JSON
/// assets that the app loads at startup, so tests load them first too.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  loadContentFromFiles();
  await testMain();
}
