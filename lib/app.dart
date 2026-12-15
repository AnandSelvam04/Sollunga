import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'screens/home_screen.dart';
import 'services/listener.dart';
import 'services/reminders.dart';
import 'services/speaker.dart';
import 'state/lesson_mistakes.dart';
import 'state/plan_controller.dart';
import 'state/progress_controller.dart';
import 'state/srs_controller.dart';
import 'state/voice_settings.dart';
import 'theme/app_theme.dart';

class SollungaApp extends StatelessWidget {
  const SollungaApp({super.key, this.speaker, this.listener, this.reminders});

  /// Reads words aloud. Defaults to the device's text-to-speech engine; tests
  /// pass a fake.
  final Speaker? speaker;

  /// Hears the learner speak. Defaults to the device's speech recognition;
  /// tests pass a fake.
  final SpeechListener? listener;

  /// Sets the daily practice reminder. Defaults to the phone's
  /// notifications; tests pass a fake.
  final Reminders? reminders;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ProgressController()),
        ChangeNotifierProvider(create: (_) => SrsController()),
        ChangeNotifierProvider(
          create: (_) =>
              PlanController(reminders: reminders ?? DeviceReminders()),
        ),
        ChangeNotifierProvider(create: (_) => LessonMistakes()),
        Provider<Speaker>(create: (_) => speaker ?? DeviceSpeaker()),
        // After the speaker, which it sets the reading speed on.
        ChangeNotifierProvider(
          lazy: false,
          create: (context) => VoiceSettings(speaker: context.read<Speaker>()),
        ),
        Provider<SpeechListener>(
          create: (_) => listener ?? DeviceSpeechListener(),
        ),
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
