import 'package:sollunga/services/speaker.dart';

/// Records what the app asked to read aloud, without any audio.
class FakeSpeaker implements Speaker {
  final List<String> spoken = [];
  final List<bool> slow = [];

  @override
  Future<void> speak(String text, {bool slow = false}) async {
    spoken.add(text);
    this.slow.add(slow);
  }

  @override
  Future<void> stop() async {}
}
