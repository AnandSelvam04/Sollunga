import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Reads English words and sentences aloud.
///
/// The app talks to this interface rather than to a plugin directly, so tests
/// can swap in a fake and the game keeps working on devices with no
/// text-to-speech engine.
abstract class Speaker {
  /// Speaks [text]. Never throws: speech is a nice-to-have, not a crash.
  Future<void> speak(String text, {bool slow = false});

  Future<void> stop();
}

/// [Speaker] backed by the phone's own offline text-to-speech engine via
/// `flutter_tts`. No network or account is needed.
class DeviceSpeaker implements Speaker {
  DeviceSpeaker({FlutterTts? tts}) : _tts = tts;

  FlutterTts? _tts;
  bool _configured = false;

  static const double normalRate = 0.45;
  static const double slowRate = 0.25;

  Future<FlutterTts> _engine() async {
    final tts = _tts ??= FlutterTts();
    if (!_configured) {
      _configured = true;
      try {
        await tts.setLanguage('en-US');
        await tts.setPitch(1.0);
        await tts.awaitSpeakCompletion(false);
      } catch (e) {
        debugPrint('Text-to-speech setup failed: $e');
      }
    }
    return tts;
  }

  @override
  Future<void> speak(String text, {bool slow = false}) async {
    final clean = text.replaceAll('___', '').trim();
    if (clean.isEmpty) return;
    try {
      final tts = await _engine();
      await tts.stop();
      await tts.setSpeechRate(slow ? slowRate : normalRate);
      await tts.speak(clean);
    } catch (e) {
      debugPrint('Text-to-speech failed: $e');
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _tts?.stop();
    } catch (_) {
      // Nothing to stop.
    }
  }
}
