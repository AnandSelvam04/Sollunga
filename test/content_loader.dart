import 'dart:io';

import 'package:sollunga/data/content.dart';

/// Installs the app's content straight from the JSON files in
/// `assets/data/`, the same files the app reads at startup.
///
/// `flutter test` runs from the project folder, so the paths resolve.
void loadContentFromFiles() {
  if (Content.isLoaded) return;
  Content.install({
    for (final name in Content.files)
      name: File(Content.path(name)).readAsStringSync(),
  });
}
