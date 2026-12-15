import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/speaker.dart';

/// How fast words and sentences are read aloud.
enum VoiceSpeed {
  slower('Slower', 0.75),
  normal('Normal', 1.0),
  faster('Faster', 1.3);

  const VoiceSpeed(this.label, this.factor);

  final String label;

  /// A multiple of the normal reading speed.
  final double factor;
}

/// The learner's reading-speed choice. It is saved, and applied to the
/// [Speaker] as soon as it is loaded or changed.
class VoiceSettings extends ChangeNotifier {
  VoiceSettings({required Speaker speaker, SharedPreferences? prefs})
      : _speaker = speaker,
        _prefs = prefs {
    _load();
  }

  static const key = 'voice_speed';

  final Speaker _speaker;
  SharedPreferences? _prefs;
  VoiceSpeed _speed = VoiceSpeed.normal;

  VoiceSpeed get speed => _speed;

  Future<void> setSpeed(VoiceSpeed speed) async {
    _prefs ??= await SharedPreferences.getInstance();
    _apply(speed);
    await _prefs!.setString(key, speed.name);
    notifyListeners();
  }

  /// Reads the saved choice again, for example after a backup was restored.
  Future<void> reload() => _load();

  Future<void> _load() async {
    _prefs ??= await SharedPreferences.getInstance();
    final saved = _prefs!.getString(key);
    _apply(VoiceSpeed.values
        .firstWhere((s) => s.name == saved, orElse: () => VoiceSpeed.normal));
    notifyListeners();
  }

  void _apply(VoiceSpeed speed) {
    _speed = speed;
    _speaker.speed = speed.factor;
  }
}
