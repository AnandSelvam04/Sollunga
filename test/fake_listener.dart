import 'package:sollunga/services/listener.dart';

/// Pretends to hear whatever [reply] returns, without a microphone.
///
/// With [finishes] false it acts like someone who stays silent: nothing is
/// heard until [stop] is called.
class FakeListener implements SpeechListener {
  FakeListener({this.available = true, this.finishes = true});

  final bool available;
  final bool finishes;
  String Function() reply = () => '';
  int starts = 0;
  HeardCallback? _pending;

  @override
  Future<bool> init() async => available;

  @override
  Future<void> start({required HeardCallback onHeard}) async {
    starts++;
    if (!finishes) {
      _pending = onHeard;
      return;
    }
    final words = reply();
    onHeard(words, false);
    onHeard(words, true);
  }

  @override
  Future<void> stop() async {
    final pending = _pending;
    _pending = null;
    pending?.call('', true);
  }
}
