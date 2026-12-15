import 'package:sollunga/services/speaker.dart';

/// Records what the app asked to read aloud, without any audio.
class FakeSpeaker implements Speaker {
  final List<String> spoken = [];
  final List<bool> slow = [];

  @override
  double speed = 1.0;

  @override
  Future<void> speak(String text, {bool slow = false}) async {
    spoken.add(text);
    this.slow.add(slow);
  }

  /// Each conversation that was played, as its list of lines.
  final List<List<String>> conversations = [];

  @override
  Future<void> speakConversation(
    List<String> lines, {
    List<int> speakerOf = const [],
    bool slow = false,
  }) async {
    conversations.add(lines);
  }

  @override
  Future<void> stop() async {}
}
