import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'data/word_of_day.dart';
import 'screens/welcome_screen.dart';
import 'services/claude_app.dart';
import 'services/cloud_backup.dart';
import 'services/listener.dart';
import 'services/reminders.dart';
import 'services/speaker.dart';
import 'services/voice_recorder.dart';
import 'state/cloud_sync.dart';
import 'state/lesson_mistakes.dart';
import 'state/plan_controller.dart';
import 'state/progress_controller.dart';
import 'state/srs_controller.dart';
import 'state/voice_settings.dart';
import 'theme/app_theme.dart';

class SollungaApp extends StatelessWidget {
  const SollungaApp({
    super.key,
    this.speaker,
    this.listener,
    this.reminders,
    this.cloudBackup,
    this.recorder,
    this.claude,
  });

  /// Reads words aloud. Defaults to the device's text-to-speech engine; tests
  /// pass a fake.
  final Speaker? speaker;

  /// Hears the learner speak. Defaults to the device's speech recognition;
  /// tests pass a fake.
  final SpeechListener? listener;

  /// Sets the daily practice reminder. Defaults to the phone's
  /// notifications; tests pass a fake.
  final Reminders? reminders;

  /// Where progress is saved in the cloud. Defaults to the learner's Google
  /// Drive; tests pass a fake.
  final CloudBackup? cloudBackup;

  /// Records the learner's voice. Defaults to the phone's microphone; tests
  /// pass a fake.
  final VoiceRecorder? recorder;

  /// Opens the Claude app. Defaults to asking the phone; tests pass a fake.
  final ClaudeApp? claude;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ProgressController()),
        ChangeNotifierProvider(create: (_) => SrsController()),
        ChangeNotifierProvider(
          create: (_) => PlanController(
              reminders: reminders ??
                  DeviceReminders(bodyFor: WordOfDay.reminderBody)),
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
        Provider<VoiceRecorder>(
          create: (_) => recorder ?? DeviceVoiceRecorder(),
          dispose: (_, r) => r.dispose(),
        ),
        Provider<ClaudeApp>(create: (_) => claude ?? const DeviceClaudeApp()),
        ChangeNotifierProvider(
          lazy: false,
          create: (_) => CloudSync(backup: cloudBackup ?? GoogleDriveBackup()),
        ),
      ],
      child: _SaveOnLeave(
        child: MaterialApp(
          title: 'Sollunga',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: ThemeMode.system,
          home: const WelcomeGate(),
        ),
      ),
    );
  }
}

/// Saves progress to Google Drive when the learner leaves the app, if they
/// are signed in.
class _SaveOnLeave extends StatefulWidget {
  const _SaveOnLeave({required this.child});

  final Widget child;

  @override
  State<_SaveOnLeave> createState() => _SaveOnLeaveState();
}

class _SaveOnLeaveState extends State<_SaveOnLeave> {
  late final AppLifecycleListener _listener = AppLifecycleListener(
    onHide: () => context.read<CloudSync>().autoSave(),
  );

  @override
  void initState() {
    super.initState();
    _listener;
  }

  @override
  void dispose() {
    _listener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
