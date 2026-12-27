import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

/// Records the learner's own voice and plays it back, so they can hear how
/// they sound next to the model.
///
/// The app talks to this interface rather than to the plugins directly, so
/// tests can use a fake and phones without a microphone still work.
abstract class VoiceRecorder {
  /// Starts recording. Returns false when the phone can't record, for
  /// example when the microphone permission is refused.
  Future<bool> start();

  /// Stops recording. Returns true when there is a recording to play.
  Future<bool> stop();

  /// Plays the last recording.
  Future<void> play();

  /// Stops playing.
  Future<void> stopPlaying();

  Future<void> dispose();
}

/// [VoiceRecorder] that can't record, for places with no microphone.
class NoVoiceRecorder implements VoiceRecorder {
  const NoVoiceRecorder();

  @override
  Future<bool> start() async => false;
  @override
  Future<bool> stop() async => false;
  @override
  Future<void> play() async {}
  @override
  Future<void> stopPlaying() async {}
  @override
  Future<void> dispose() async {}
}

/// [VoiceRecorder] backed by the phone's microphone. The recording is kept
/// in the app's temporary folder and replaced each time; it never leaves
/// the phone.
class DeviceVoiceRecorder implements VoiceRecorder {
  AudioRecorder? _recorder;
  AudioPlayer? _player;
  String? _path;
  bool _hasRecording = false;

  @override
  Future<bool> start() async {
    try {
      final recorder = _recorder ??= AudioRecorder();
      if (!await recorder.hasPermission()) return false;
      await _player?.stop();
      final dir = await getTemporaryDirectory();
      _path = '${dir.path}${Platform.pathSeparator}sollunga_my_voice.m4a';
      await recorder.start(const RecordConfig(), path: _path!);
      _hasRecording = false;
      return true;
    } catch (e) {
      debugPrint('Could not start recording: $e');
      return false;
    }
  }

  @override
  Future<bool> stop() async {
    try {
      final path = await _recorder?.stop();
      _hasRecording = path != null;
      if (path != null) _path = path;
    } catch (e) {
      debugPrint('Could not stop recording: $e');
      _hasRecording = false;
    }
    return _hasRecording;
  }

  @override
  Future<void> play() async {
    final path = _path;
    if (!_hasRecording || path == null) return;
    try {
      final player = _player ??= AudioPlayer();
      await player.stop();
      await player.play(DeviceFileSource(path));
    } catch (e) {
      debugPrint('Could not play the recording: $e');
    }
  }

  @override
  Future<void> stopPlaying() async {
    try {
      await _player?.stop();
    } catch (_) {
      // Nothing playing.
    }
  }

  @override
  Future<void> dispose() async {
    try {
      await _recorder?.dispose();
      await _player?.dispose();
    } catch (_) {
      // Already gone.
    }
  }
}
