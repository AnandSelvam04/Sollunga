import 'package:sollunga/services/listener.dart';

/// Pretends to hear whatever [reply] returns, without a microphone.
class FakeListener implements SpeechListener {
  FakeListener({this.available = true});

  final bool available;
  String Function() reply = () => '';
  int starts = 0;

  @override
  Future<bool> init() async => available;

  @override
  Future<void> start({required HeardCallback onHeard}) async {
    starts++;
    final words = reply();
    onHeard(words, false);
    onHeard(words, true);
  }

  @override
  Future<void> stop() async {}
}
