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

  /// Reads a conversation aloud, one line after another, giving each
  /// speaker a slightly different voice. [speakerOf] gives the index of the
  /// person saying each line. Calling [stop] ends it early.
  Future<void> speakConversation(
    List<String> lines, {
    List<int> speakerOf = const [],
    bool slow = false,
  });

  Future<void> stop();

  /// How fast to read, as a multiple of the normal speed (1.0). Slow
  /// reading is slowed by the same amount.
  double get speed;
  set speed(double value);
}

/// [Speaker] backed by the phone's own offline text-to-speech engine via
/// `flutter_tts`. No network or account is needed.
class DeviceSpeaker implements Speaker {
  DeviceSpeaker({FlutterTts? tts}) : _tts = tts;

  FlutterTts? _tts;
  bool _configured = false;

  @override
  double speed = 1.0;

  /// The engine's rate for normal or slow reading at the chosen [speed].
  double rateFor({required bool slow}) =>
      ((slow ? slowRate : normalRate) * speed).clamp(0.1, 1.0);

  /// Goes up on every [stop] or new [speak], so a conversation that is
  /// playing knows to stop.
  int _generation = 0;

  /// Voice pitches for the people in a conversation.
  static const List<double> voicePitches = [1.0, 1.35, 0.8];

  static const double normalRate = 0.45;
  static const double slowRate = 0.25;

  /// Voices tried in order. Indian English first, so words sound the way
  /// learners hear English around them, then British and US English for
  /// phones without an Indian English voice.
  static const List<String> preferredLanguages = ['en-IN', 'en-GB', 'en-US'];

  /// The language the engine was set to, once it has been set up.
  String? get language => _language;
  String? _language;

  /// Picks the first of [preferredLanguages] the engine can speak.
  ///
  /// [isAvailable] asks the engine about one language; [installed] lists
  /// every language it has. Either may fail or give nothing useful on some
  /// phones, so both are tried before falling back to US English.
  static Future<String> pickLanguage({
    required Future<bool> Function(String language) isAvailable,
    required Future<List<String>> Function() installed,
  }) async {
    for (final language in preferredLanguages) {
      try {
        if (await isAvailable(language)) return language;
      } catch (_) {
        // Ask the next way below.
      }
    }
    try {
      final known = {
        for (final l in await installed()) l.replaceAll('_', '-').toLowerCase()
      };
      for (final language in preferredLanguages) {
        if (known.contains(language.toLowerCase())) return language;
      }
    } catch (_) {
      // Use the default below.
    }
    return preferredLanguages.last;
  }

  Future<FlutterTts> _engine() async {
    final tts = _tts ??= FlutterTts();
    if (!_configured) {
      _configured = true;
      try {
        final language = await pickLanguage(
          isAvailable: (l) async => await tts.isLanguageAvailable(l) == true,
          installed: () async {
            final all = await tts.getLanguages;
            return all is List ? [for (final l in all) '$l'] : const [];
          },
        );
        await tts.setLanguage(language);
        _language = language;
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
    _generation++;
    try {
      final tts = await _engine();
      await tts.stop();
      await tts.setPitch(1.0);
      await tts.setSpeechRate(rateFor(slow: slow));
      await tts.speak(clean);
    } catch (e) {
      debugPrint('Text-to-speech failed: $e');
    }
  }

  @override
  Future<void> speakConversation(
    List<String> lines, {
    List<int> speakerOf = const [],
    bool slow = false,
  }) async {
    final generation = ++_generation;
    FlutterTts? tts;
    try {
      tts = await _engine();
      await tts.stop();
      await tts.setSpeechRate(rateFor(slow: slow));
      await tts.awaitSpeakCompletion(true);
      for (var i = 0; i < lines.length; i++) {
        if (generation != _generation) break;
        final who = i < speakerOf.length ? speakerOf[i] : i % 2;
        await tts.setPitch(voicePitches[who % voicePitches.length]);
        await tts.speak(lines[i]);
        await Future<void>.delayed(const Duration(milliseconds: 350));
      }
    } catch (e) {
      debugPrint('Text-to-speech failed: $e');
    } finally {
      try {
        await tts?.awaitSpeakCompletion(false);
        await tts?.setPitch(1.0);
      } catch (_) {
        // Leave the engine as it is.
      }
    }
  }

  @override
  Future<void> stop() async {
    _generation++;
    try {
      await _tts?.stop();
    } catch (_) {
      // Nothing to stop.
    }
  }
}
