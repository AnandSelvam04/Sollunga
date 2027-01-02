import 'package:sollunga/services/claude_app.dart';

/// Records what would be opened, without leaving the app.
class FakeClaudeApp implements ClaudeApp {
  FakeClaudeApp({this.installed = true, this.opensLinks = true});

  final bool installed;

  /// Whether the Play Store and the browser open.
  final bool opensLinks;

  final List<String> asked = [];

  @override
  Future<bool> open() async {
    asked.add('app');
    return installed;
  }

  @override
  Future<bool> openStore() async {
    asked.add('store');
    return opensLinks;
  }

  @override
  Future<bool> openWebsite() async {
    asked.add('website');
    return opensLinks;
  }
}
