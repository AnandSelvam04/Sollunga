import 'package:flutter/foundation.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// Called with what the learner has said so far. [isFinal] is true once the
/// phone has finished listening.
typedef HeardCallback = void Function(String words, bool isFinal);

/// Turns the learner's voice into text for speaking practice.
///
/// Like [Speaker], the app talks to this interface instead of a plugin so
/// tests can use a fake and phones without speech recognition still work.
abstract class SpeechListener {
  /// Prepares the microphone and asks for permission. Returns false when
  /// speech recognition can't be used on this device.
  Future<bool> init();

  /// Starts listening. [onHeard] is called as words come in, and with
  /// isFinal true when listening ends.
  Future<void> start({required HeardCallback onHeard});

  /// Stops listening; the last words heard are delivered as final.
  Future<void> stop();
}

/// [SpeechListener] backed by the phone's own speech recognition service via
/// `speech_to_text`.
class DeviceSpeechListener implements SpeechListener {
  DeviceSpeechListener({SpeechToText? speech}) : _speech = speech;

  SpeechToText? _speech;
  String? _localeId;
  bool? _ready;

  /// English locales tried in order; the first one the phone knows is used.
  static const List<String> preferredLocales = [
    'en_IN',
    'en_US',
    'en_GB',
  ];

  @override
  Future<bool> init() async {
    if (_ready != null) return _ready!;
    final speech = _speech ??= SpeechToText();
    try {
      _ready = await speech.initialize(
        onError: (e) => debugPrint('Speech recognition error: ${e.errorMsg}'),
      );
      if (_ready!) {
        final locales = await speech.locales();
        final ids = locales.map((l) => l.localeId.replaceAll('-', '_'));
        _localeId = preferredLocales.firstWhere(
          ids.contains,
          orElse: () => ids.firstWhere(
            (id) => id.startsWith('en'),
            orElse: () => 'en_US',
          ),
        );
      }
    } catch (e) {
      debugPrint('Speech recognition setup failed: $e');
      _ready = false;
    }
    return _ready!;
  }

  @override
  Future<void> start({required HeardCallback onHeard}) async {
    if (!await init()) {
      onHeard('', true);
      return;
    }
    try {
      await _speech!.listen(
        onResult: (SpeechRecognitionResult r) =>
            onHeard(r.recognizedWords, r.finalResult),
        listenOptions: SpeechListenOptions(
          localeId: _localeId,
          partialResults: true,
          cancelOnError: true,
          listenMode: ListenMode.dictation,
          listenFor: const Duration(seconds: 20),
          pauseFor: const Duration(seconds: 3),
        ),
      );
    } catch (e) {
      debugPrint('Speech recognition failed: $e');
      onHeard('', true);
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _speech?.stop();
    } catch (_) {
      // Not listening.
    }
  }
}
