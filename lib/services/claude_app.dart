import 'package:flutter/services.dart';

/// Opens the Claude app, which is separate from Sollunga. Nothing is sent
/// to it: the learner pastes the message themselves.
///
/// Screens talk to this interface rather than to the phone directly, so
/// tests can use a fake.
abstract class ClaudeApp {
  /// Opens the Claude app. Returns false when it isn't on the phone.
  Future<bool> open();

  /// Opens the Claude app's page in the Play Store. Returns false when the
  /// phone can't show it.
  Future<bool> openStore();

  /// Opens Claude in the phone's browser. Returns false when the phone
  /// can't show it.
  Future<bool> openWebsite();
}

/// [ClaudeApp] that asks Android to open it (see MainActivity.kt). On other
/// devices every method returns false.
class DeviceClaudeApp implements ClaudeApp {
  const DeviceClaudeApp();

  static const MethodChannel channel = MethodChannel('sollunga/claude');

  @override
  Future<bool> open() => _ask('openApp');

  @override
  Future<bool> openStore() => _ask('openStore');

  @override
  Future<bool> openWebsite() => _ask('openWebsite');

  static Future<bool> _ask(String method) async {
    try {
      return await channel.invokeMethod<bool>(method) ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }
}
