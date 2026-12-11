import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'screens/home_screen.dart';
import 'services/speaker.dart';
import 'state/progress_controller.dart';
import 'state/srs_controller.dart';
import 'theme/app_theme.dart';

class SollungaApp extends StatelessWidget {
  const SollungaApp({super.key, this.speaker});

  /// Reads words aloud. Defaults to the device's text-to-speech engine; tests
  /// pass a fake.
  final Speaker? speaker;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ProgressController()),
        ChangeNotifierProvider(create: (_) => SrsController()),
        Provider<Speaker>(create: (_) => speaker ?? DeviceSpeaker()),
      ],
      child: MaterialApp(
        title: 'Sollunga',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: ThemeMode.system,
        home: const HomeScreen(),
      ),
    );
  }
}
