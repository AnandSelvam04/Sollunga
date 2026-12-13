import 'package:flutter/material.dart';

import 'app.dart';
import 'data/content.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // The word bank and lessons ship as JSON files inside the app. They are
  // read once here, while the splash screen is still showing.
  await Content.load();
  runApp(const SollungaApp());
}
